/// Data model representing a hospital entity.
class HospitalModel {
  final String id;
  final String name;
  final String address;
  final String city;
  final String state;
  final double latitude;
  final double longitude;
  final String phoneNumber;
  final String? email;
  final String? imageUrl;
  final List<String> specializations;
  final List<String> facilities;
  final int totalBeds;
  final int availableBeds;
  final double rating;
  final List<DoctorModel> doctors;

  const HospitalModel({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.state,
    required this.latitude,
    required this.longitude,
    required this.phoneNumber,
    this.email,
    this.imageUrl,
    required this.specializations,
    required this.facilities,
    required this.totalBeds,
    required this.availableBeds,
    required this.rating,
    this.doctors = const [],
  });

  /// Whether beds are currently available for booking.
  bool get hasAvailableBeds => availableBeds > 0;

  /// Bed occupancy percentage (0.0 to 1.0).
  double get occupancyRate =>
      totalBeds > 0 ? (totalBeds - availableBeds) / totalBeds : 0.0;

  factory HospitalModel.fromJson(Map<String, dynamic> json) {
    return HospitalModel(
      id: json['id']?.toString() ?? 'hosp_${json['name']?.hashCode ?? 0}',
      name: json['name']?.toString() ?? 'Unknown Hospital',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      phoneNumber: json['phoneNumber']?.toString() ?? json['phone']?.toString() ?? '',
      email: json['email']?.toString(),
      imageUrl: json['imageUrl']?.toString(),
      specializations: List<String>.from(json['specializations'] ?? []),
      facilities: List<String>.from(json['facilities'] ?? []),
      totalBeds: (json['totalBeds'] as num?)?.toInt() ?? 0,
      availableBeds: (json['availableBeds'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      doctors: (json['doctors'] as List<dynamic>?)
              ?.map((d) => DoctorModel.fromJson(d as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'city': city,
      'state': state,
      'latitude': latitude,
      'longitude': longitude,
      'phoneNumber': phoneNumber,
      'email': email,
      'imageUrl': imageUrl,
      'specializations': specializations,
      'facilities': facilities,
      'totalBeds': totalBeds,
      'availableBeds': availableBeds,
      'rating': rating,
      'doctors': doctors.map((d) => d.toJson()).toList(),
    };
  }

  HospitalModel copyWith({
    String? id,
    String? name,
    String? address,
    String? city,
    String? state,
    double? latitude,
    double? longitude,
    String? phoneNumber,
    String? email,
    String? imageUrl,
    List<String>? specializations,
    List<String>? facilities,
    int? totalBeds,
    int? availableBeds,
    double? rating,
    List<DoctorModel>? doctors,
  }) {
    return HospitalModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      imageUrl: imageUrl ?? this.imageUrl,
      specializations: specializations ?? this.specializations,
      facilities: facilities ?? this.facilities,
      totalBeds: totalBeds ?? this.totalBeds,
      availableBeds: availableBeds ?? this.availableBeds,
      rating: rating ?? this.rating,
      doctors: doctors ?? this.doctors,
    );
  }
}

/// Data model representing a doctor at a hospital.
class DoctorModel {
  final String id;
  final String name;
  final String specialization;
  final String qualification;
  final int experienceYears;
  final String? imageUrl;
  final double rating;
  final bool isAvailable;
  final String? hospitalId;

  const DoctorModel({
    required this.id,
    required this.name,
    required this.specialization,
    required this.qualification,
    required this.experienceYears,
    this.imageUrl,
    required this.rating,
    this.isAvailable = true,
    this.hospitalId,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['id']?.toString() ?? 'doc_${json['name']?.hashCode ?? 0}',
      name: json['name']?.toString() ?? 'Unknown Doctor',
      specialization: json['specialization']?.toString() ?? '',
      qualification: json['qualification']?.toString() ?? '',
      experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 0,
      imageUrl: json['imageUrl']?.toString(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      isAvailable: json['isAvailable'] as bool? ?? true,
      hospitalId: json['hospitalId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'specialization': specialization,
      'qualification': qualification,
      'experienceYears': experienceYears,
      'imageUrl': imageUrl,
      'rating': rating,
      'isAvailable': isAvailable,
      'hospitalId': hospitalId,
    };
  }
}
