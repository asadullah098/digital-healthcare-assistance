import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/symptom_analysis_model.dart';
import '../models/hospital_model.dart';

/// AI API Service for symptom analysis and hospital search.
///
/// Uses **Groq** as the AI backend (free tier):
///   • 30 requests/minute, 14,400 requests/day
///   • Llama 3.3 70B — excellent at structured JSON output
///   • Get your FREE key at: https://console.groq.com/keys
///
/// Built-in resilience:
///   • In-memory response cache (5-minute TTL)
///   • Request throttling (minimum gap between calls)
///   • Automatic retry with exponential backoff on 429 errors
class GrokApiService {
  final String apiKey;
  final String model;
  final String baseUrl;
  final http.Client _client;

  // ── Rate-limit helpers ────────────────────────────────────────────────────
  static const int _maxRetries = 2;
  static const Duration _initialBackoff = Duration(seconds: 3);
  static const Duration _throttleGap = Duration(seconds: 2);
  static const Duration _cacheTtl = Duration(minutes: 5);

  DateTime? _lastCallTime;
  final Map<String, _CacheEntry> _cache = {};

  GrokApiService({
    required this.apiKey,
    this.baseUrl = 'https://api.groq.com/openai/v1',
    this.model = 'llama-3.3-70b-versatile',
    http.Client? client,
  }) : _client = client ?? http.Client();

  // ═══════════════════════════════════════════════════════════════════════════
  // 1. SYMPTOM ANALYSIS
  // ═══════════════════════════════════════════════════════════════════════════

  Future<SymptomAnalysisResult> analyzeSymptoms({
    required List<String> symptoms,
    String? location,
  }) async {
    if (symptoms.isEmpty) {
      throw GrokApiException('At least one symptom must be provided.');
    }

    final symptomText = symptoms.join(', ');
    final locationContext =
        location != null ? ' The patient is located in $location.' : '';

    final systemPrompt = '''
You are an expert medical AI assistant integrated into a Digital Healthcare System.
Analyze patient symptoms and provide structured medical guidance.

CRITICAL RULES:
- Respond ONLY with valid JSON. No markdown, no explanation, no code fences — just pure JSON.
- For hospitals: Use REAL, EXISTING hospitals with actual names, addresses, and phone numbers.
  If patient location is given, recommend hospitals in or near that city.
  If no location is given, recommend well-known hospitals in major Indian cities.
- For doctors: Use realistic names and specializations matching the hospitals.
- Be medically accurate in your disease prediction.
''';

    final userPrompt = '''
Patient symptoms: $symptomText.$locationContext

Respond ONLY with this JSON format (no markdown, no code fences):
{
  "predictedDisease": "Name of the most likely condition",
  "description": "Brief medical description (2-3 sentences)",
  "confidenceScore": 0.85,
  "severity": "mild|moderate|severe|critical",
  "recommendedSpecializations": ["Specialization1", "Specialization2"],
  "recommendedHospitals": [
    {
      "name": "Real Hospital Name",
      "address": "Real Full Address with City",
      "specialization": "Relevant Department",
      "rating": 4.5,
      "distance": "Approximate distance",
      "phoneNumber": "Real phone number"
    }
  ],
  "suggestedDoctors": [
    {
      "name": "Dr. Full Name",
      "specialization": "Specialty",
      "hospital": "Hospital Name (from recommendedHospitals)",
      "experienceYears": 15,
      "rating": 4.8
    }
  ],
  "immediateActions": ["Action 1", "Action 2", "Action 3"],
  "disclaimer": "This is an AI-assisted prediction and should not replace professional medical advice."
}

Provide:
1. Most likely disease/condition with confidence score.
2. At least 3 REAL hospitals that treat this condition${location != null ? ' in or near $location' : ' in India'}.
3. At least 3 doctors with relevant specializations at those hospitals.
4. 3-5 immediate actions the patient should take.

Use only REAL hospital names. Respond ONLY with valid JSON.
''';

    try {
      final content = await _callGroq(systemPrompt, userPrompt);
      final cleanContent = _stripCodeFences(content);
      final analysisJson = jsonDecode(cleanContent) as Map<String, dynamic>;
      return SymptomAnalysisResult.fromJson(analysisJson);
    } on GrokApiException {
      rethrow;
    } on FormatException catch (e) {
      throw GrokApiException('Failed to parse AI response: ${e.message}');
    } catch (e) {
      throw GrokApiException('Analysis error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // 2. HOSPITAL SEARCH BY LOCATION
  // ═══════════════════════════════════════════════════════════════════════════

  Future<List<HospitalModel>> searchHospitalsByLocation(String location) async {
    if (location.trim().isEmpty) {
      throw GrokApiException('Location must be provided.');
    }

    final systemPrompt = '''
You are a healthcare directory assistant. Provide accurate, real hospital information.
Return ONLY real, existing hospitals with actual names, addresses, and phone numbers.
Respond ONLY with valid JSON. No markdown, no code fences.
''';

    final userPrompt = '''
List the top 3 most reputable hospitals in $location, India.

Respond ONLY with this JSON format (no markdown, no code fences):
{
  "hospitals": [
    {
      "id": "unique_id",
      "name": "Real Hospital Name",
      "address": "Real Street Address",
      "city": "City",
      "state": "State",
      "latitude": 12.9716,
      "longitude": 77.5946,
      "phoneNumber": "+91-XX-XXXX-XXXX",
      "email": "contact@hospital.com",
      "specializations": ["Cardiology", "Neurology"],
      "facilities": ["ICU", "Emergency", "Pharmacy"],
      "totalBeds": 500,
      "availableBeds": 45,
      "rating": 4.5,
      "doctors": [
        {
          "id": "doc_id",
          "name": "Dr. Full Name",
          "specialization": "Cardiology",
          "qualification": "MD, DM",
          "experienceYears": 15,
          "rating": 4.8,
          "isAvailable": true,
          "hospitalId": "same_parent_id"
        }
      ]
    }
  ]
}

Include real names, addresses, phone numbers, specializations, facilities,
and 2 notable doctors per hospital. Only REAL hospitals.
''';

    return _callForHospitals(systemPrompt, userPrompt);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // 3. HOSPITAL SEARCH BY DISEASE
  // ═══════════════════════════════════════════════════════════════════════════

  Future<List<HospitalModel>> searchHospitalsByDisease(
    String disease, {
    String? location,
  }) async {
    if (disease.trim().isEmpty) {
      throw GrokApiException('Disease/specialization must be provided.');
    }

    final locationClause =
        location != null ? ' in or near $location, India' : ' in India';

    final systemPrompt = '''
You are a healthcare directory assistant. Provide real hospital information
for patients seeking treatment for a specific condition.
Return ONLY real hospitals. Respond ONLY with valid JSON. No markdown.
''';

    final userPrompt = '''
Find top 3 REAL hospitals$locationClause for treating: $disease.

Respond ONLY with this JSON format (no markdown, no code fences):
{
  "hospitals": [
    {
      "id": "unique_id",
      "name": "Real Hospital Name",
      "address": "Real Address",
      "city": "City",
      "state": "State",
      "latitude": 0.0,
      "longitude": 0.0,
      "phoneNumber": "Phone",
      "email": "email@hospital.com",
      "specializations": ["Spec1"],
      "facilities": ["Facility1"],
      "totalBeds": 500,
      "availableBeds": 40,
      "rating": 4.5,
      "doctors": [
        {
          "id": "doc_id",
          "name": "Dr. Name",
          "specialization": "Specialty",
          "qualification": "Degree",
          "experienceYears": 15,
          "rating": 4.8,
          "isAvailable": true,
          "hospitalId": "parent_id"
        }
      ]
    }
  ]
}

Include 2 specialized doctors per hospital. Only REAL hospitals.
''';

    return _callForHospitals(systemPrompt, userPrompt);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // PRIVATE HELPERS
  // ═══════════════════════════════════════════════════════════════════════════

  Future<List<HospitalModel>> _callForHospitals(
    String systemPrompt,
    String userPrompt,
  ) async {
    try {
      final content = await _callGroq(systemPrompt, userPrompt);
      final cleanContent = _stripCodeFences(content);
      final json = jsonDecode(cleanContent) as Map<String, dynamic>;
      final hospitalsJson = json['hospitals'] as List<dynamic>? ?? [];
      return hospitalsJson
          .map((h) => HospitalModel.fromJson(h as Map<String, dynamic>))
          .toList();
    } on GrokApiException {
      rethrow;
    } on FormatException catch (e) {
      throw GrokApiException('Failed to parse hospital data: ${e.message}');
    } catch (e) {
      throw GrokApiException('Error fetching hospitals: $e');
    }
  }

  String _cacheKey(String prompt) => prompt.trim().hashCode.toString();

  String? _getCached(String key) {
    final entry = _cache[key];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.timestamp) > _cacheTtl) {
      _cache.remove(key);
      return null;
    }
    return entry.data;
  }

  Future<void> _throttle() async {
    if (_lastCallTime != null) {
      final elapsed = DateTime.now().difference(_lastCallTime!);
      if (elapsed < _throttleGap) {
        await Future.delayed(_throttleGap - elapsed);
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GROQ API CALL (OpenAI-compatible, FREE TIER)
  // ═══════════════════════════════════════════════════════════════════════════

  /// Calls Groq's free API with Llama 3.3 70B.
  ///
  /// Free tier: 30 req/min, 14,400 req/day, 131,072 tokens.
  /// Get your free key at: https://console.groq.com/keys
  Future<String> _callGroq(String systemPrompt, String userPrompt) async {
    // Check cache first.
    final key = _cacheKey(userPrompt);
    final cached = _getCached(key);
    if (cached != null) return cached;

    await _throttle();

    Duration backoff = _initialBackoff;

    for (int attempt = 0; attempt <= _maxRetries; attempt++) {
      final uri = Uri.parse('$baseUrl/chat/completions');
      _lastCallTime = DateTime.now();

      try {
        final requestBody = jsonEncode({
          'model': model,
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': userPrompt},
          ],
          'temperature': 0.3,
          'max_tokens': 8192,
          'response_format': {'type': 'json_object'},
        });

        print('[GROQ DEBUG] Attempt ${attempt + 1}/${_maxRetries + 1}');
        print('[GROQ DEBUG] URL: ${uri.toString()}');
        print('[GROQ DEBUG] Model: $model');

        final response = await _client
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $apiKey',
              },
              body: requestBody,
            )
            .timeout(const Duration(seconds: 30));

        print('[GROQ DEBUG] Status: ${response.statusCode}');
        print('[GROQ DEBUG] Response: ${response.body.length > 500 ? response.body.substring(0, 500) : response.body}');

        if (response.statusCode == 200) {
          final result = _extractOpenAIText(response.body);
          _cache[key] = _CacheEntry(data: result, timestamp: DateTime.now());
          return result;
        } else if (response.statusCode == 429) {
          print('[GROQ DEBUG] Rate limited! Body: ${response.body}');
          if (attempt < _maxRetries) {
            final waitSecs = backoff.inSeconds;
            print('[GROQ DEBUG] Retrying in ${waitSecs}s...');
            await Future.delayed(backoff);
            backoff *= 2;
            continue;
          }
          throw GrokApiException(
            'AI rate limit reached (429). Please wait 1-2 minutes and try again. '
            'Details: ${response.body}',
            statusCode: 429,
          );
        } else if (response.statusCode == 401) {
          throw GrokApiException(
            'Invalid API key (401). Get a free key at console.groq.com/keys',
            statusCode: 401,
          );
        } else {
          throw GrokApiException(
            'Groq error ${response.statusCode}: ${response.body}',
            statusCode: response.statusCode,
          );
        }
      } on GrokApiException {
        rethrow;
      } catch (e) {
        print('[GROQ DEBUG] Exception: $e');
        if (attempt == _maxRetries) {
          throw GrokApiException(
            'Connection error: $e. Check your internet connection.',
          );
        }
        await Future.delayed(backoff);
        backoff *= 2;
      }
    }

    throw GrokApiException('AI request failed after retries.');
  }

  String _extractOpenAIText(String responseBody) {
    final body = jsonDecode(responseBody) as Map<String, dynamic>;
    final choices = body['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw GrokApiException('No response from AI provider.');
    }
    final message = choices[0]['message'] as Map<String, dynamic>;
    return message['content'] as String;
  }

  // ── Utilities ──────────────────────────────────────────────────────────

  String _stripCodeFences(String content) {
    String cleaned = content.trim();
    if (cleaned.startsWith('```json')) {
      cleaned = cleaned.substring(7);
    } else if (cleaned.startsWith('```')) {
      cleaned = cleaned.substring(3);
    }
    if (cleaned.endsWith('```')) {
      cleaned = cleaned.substring(0, cleaned.length - 3);
    }
    return cleaned.trim();
  }

  Future<bool> validateApiKey() async {
    try {
      final uri = Uri.parse('$baseUrl/models');
      final response = await _client.get(
        uri,
        headers: {'Authorization': 'Bearer $apiKey'},
      ).timeout(const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  void clearCache() => _cache.clear();

  void dispose() {
    _cache.clear();
    _client.close();
  }
}

/// In-memory cache entry with a timestamp for TTL expiration.
class _CacheEntry {
  final String data;
  final DateTime timestamp;
  const _CacheEntry({required this.data, required this.timestamp});
}

/// Custom exception for AI API errors.
class GrokApiException implements Exception {
  final String message;
  final int? statusCode;

  const GrokApiException(this.message, {this.statusCode});

  @override
  String toString() => 'GrokApiException($statusCode): $message';
}
