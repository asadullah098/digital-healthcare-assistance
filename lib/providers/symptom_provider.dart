import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/symptom_analysis_model.dart';
import '../services/grok_api_service.dart';
import 'hospital_provider.dart'; // Uses shared grokServiceProvider

// ─── Symptom Analysis State ──────────────────────────────────────────────────
class SymptomAnalysisState {
  final List<String> selectedSymptoms;
  final String? customSymptom;
  final String? location;
  final SymptomAnalysisResult? result;
  final bool isAnalyzing;
  final String? errorMessage;

  const SymptomAnalysisState({
    this.selectedSymptoms = const [],
    this.customSymptom,
    this.location,
    this.result,
    this.isAnalyzing = false,
    this.errorMessage,
  });

  SymptomAnalysisState copyWith({
    List<String>? selectedSymptoms,
    String? customSymptom,
    String? location,
    SymptomAnalysisResult? result,
    bool? isAnalyzing,
    String? errorMessage,
  }) {
    return SymptomAnalysisState(
      selectedSymptoms: selectedSymptoms ?? this.selectedSymptoms,
      customSymptom: customSymptom ?? this.customSymptom,
      location: location ?? this.location,
      result: result ?? this.result,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      errorMessage: errorMessage,
    );
  }
}

// ─── Symptom Analysis Notifier ───────────────────────────────────────────────
class SymptomAnalysisNotifier extends Notifier<SymptomAnalysisState> {
  @override
  SymptomAnalysisState build() {
    return const SymptomAnalysisState();
  }

  GrokApiService get _grokService => ref.read(grokServiceProvider);

  /// Toggles a symptom in/out of the selected list.
  void toggleSymptom(String symptom) {
    final current = List<String>.from(state.selectedSymptoms);
    if (current.contains(symptom)) {
      current.remove(symptom);
    } else {
      current.add(symptom);
    }
    state = state.copyWith(selectedSymptoms: current, errorMessage: null);
  }

  /// Adds a custom symptom typed by the user.
  void addCustomSymptom(String symptom) {
    if (symptom.trim().isEmpty) return;
    final current = List<String>.from(state.selectedSymptoms);
    final trimmed = symptom.trim();
    if (!current.contains(trimmed)) {
      current.add(trimmed);
    }
    state = state.copyWith(
      selectedSymptoms: current,
      customSymptom: null,
      errorMessage: null,
    );
  }

  /// Removes a symptom from the selected list.
  void removeSymptom(String symptom) {
    final current = List<String>.from(state.selectedSymptoms);
    current.remove(symptom);
    state = state.copyWith(selectedSymptoms: current);
  }

  /// Sets the patient's location for hospital recommendations.
  void setLocation(String location) {
    state = state.copyWith(location: location);
  }

  /// Sends the selected symptoms to the Grok API for analysis.
  Future<void> analyzeSymptoms() async {
    if (state.selectedSymptoms.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Please select at least one symptom.',
      );
      return;
    }

    state = state.copyWith(isAnalyzing: true, errorMessage: null);

    try {
      final result = await _grokService.analyzeSymptoms(
        symptoms: state.selectedSymptoms,
        location: state.location,
      );
      state = state.copyWith(result: result, isAnalyzing: false);
    } on GrokApiException catch (e) {
      state = state.copyWith(isAnalyzing: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(
        isAnalyzing: false,
        errorMessage:
            'Analysis failed. Please check your connection and try again.',
      );
    }
  }

  /// Resets the analysis state for a new session.
  void reset() {
    state = const SymptomAnalysisState();
  }
}

// ─── Provider ────────────────────────────────────────────────────────────────
final symptomAnalysisProvider =
    NotifierProvider<SymptomAnalysisNotifier, SymptomAnalysisState>(
  SymptomAnalysisNotifier.new,
);
