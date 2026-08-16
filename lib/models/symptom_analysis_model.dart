// Models for Grok AI symptom analysis results.

/// Result model returned by the Grok AI symptom analysis.
///
/// Contains the predicted disease, confidence level, recommended hospitals,
/// and suggested doctors based on the user's symptoms.
class SymptomAnalysisResult {
  final String predictedDisease;
  final String description;
  final double confidenceScore;
  final String severity;
  final List<String> recommendedSpecializations;
  final List<HospitalRecommendation> recommendedHospitals;
  final List<DoctorRecommendation> suggestedDoctors;
  final List<String> immediateActions;
  final String disclaimer;

  const SymptomAnalysisResult({
    required this.predictedDisease,
    required this.description,
    required this.confidenceScore,
    required this.severity,
    required this.recommendedSpecializations,
    required this.recommendedHospitals,
    required this.suggestedDoctors,
    required this.immediateActions,
    this.disclaimer =
        'This is an AI-assisted prediction and should not replace professional medical advice. '
        'Please consult a licensed healthcare provider for accurate diagnosis.',
  });

  factory SymptomAnalysisResult.fromJson(Map<String, dynamic> json) {
    return SymptomAnalysisResult(
      predictedDisease: json['predictedDisease'] as String? ?? 'Unknown',
      description: json['description'] as String? ?? '',
      confidenceScore: (json['confidenceScore'] as num?)?.toDouble() ?? 0.0,
      severity: json['severity'] as String? ?? 'Unknown',
      recommendedSpecializations:
          List<String>.from(json['recommendedSpecializations'] ?? []),
      recommendedHospitals: (json['recommendedHospitals'] as List<dynamic>?)
              ?.map((h) =>
                  HospitalRecommendation.fromJson(h as Map<String, dynamic>))
              .toList() ??
          [],
      suggestedDoctors: (json['suggestedDoctors'] as List<dynamic>?)
              ?.map((d) =>
                  DoctorRecommendation.fromJson(d as Map<String, dynamic>))
              .toList() ??
          [],
      immediateActions: List<String>.from(json['immediateActions'] ?? []),
      disclaimer: json['disclaimer'] as String? ??
          'This is an AI-assisted prediction. Please consult a healthcare provider.',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'predictedDisease': predictedDisease,
      'description': description,
      'confidenceScore': confidenceScore,
      'severity': severity,
      'recommendedSpecializations': recommendedSpecializations,
      'recommendedHospitals': recommendedHospitals.map((h) => h.toJson()).toList(),
      'suggestedDoctors': suggestedDoctors.map((d) => d.toJson()).toList(),
      'immediateActions': immediateActions,
      'disclaimer': disclaimer,
    };
  }
}

/// A hospital recommended by the AI for the predicted condition.
class HospitalRecommendation {
  final String name;
  final String address;
  final String specialization;
  final double rating;
  final String? distance;
  final String? phoneNumber;

  const HospitalRecommendation({
    required this.name,
    required this.address,
    required this.specialization,
    required this.rating,
    this.distance,
    this.phoneNumber,
  });

  factory HospitalRecommendation.fromJson(Map<String, dynamic> json) {
    return HospitalRecommendation(
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      specialization: json['specialization'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      distance: json['distance'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'address': address,
        'specialization': specialization,
        'rating': rating,
        'distance': distance,
        'phoneNumber': phoneNumber,
      };
}

/// A doctor suggested by the AI for the predicted condition.
class DoctorRecommendation {
  final String name;
  final String specialization;
  final String hospital;
  final int experienceYears;
  final double rating;

  const DoctorRecommendation({
    required this.name,
    required this.specialization,
    required this.hospital,
    required this.experienceYears,
    required this.rating,
  });

  factory DoctorRecommendation.fromJson(Map<String, dynamic> json) {
    return DoctorRecommendation(
      name: json['name'] as String? ?? '',
      specialization: json['specialization'] as String? ?? '',
      hospital: json['hospital'] as String? ?? '',
      experienceYears: json['experienceYears'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'specialization': specialization,
        'hospital': hospital,
        'experienceYears': experienceYears,
        'rating': rating,
      };
}
