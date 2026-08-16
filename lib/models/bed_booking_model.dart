/// Enum representing the status of a bed booking.
enum BedBookingStatus { active, released, cancelled }

/// Enum representing the type of hospital bed.
enum BedType { generalWard, semiPrivate, privateRoom, icu }

/// Extension to provide display-friendly names and pricing for [BedType].
extension BedTypeExtension on BedType {
  String get displayName {
    switch (this) {
      case BedType.generalWard:
        return 'General Ward';
      case BedType.semiPrivate:
        return 'Semi-Private';
      case BedType.privateRoom:
        return 'Private Room';
      case BedType.icu:
        return 'ICU';
    }
  }

  String get description {
    switch (this) {
      case BedType.generalWard:
        return 'Shared ward with basic amenities';
      case BedType.semiPrivate:
        return '2-bed room with attached bathroom';
      case BedType.privateRoom:
        return 'Single occupancy with full amenities';
      case BedType.icu:
        return 'Intensive care with 24/7 monitoring';
    }
  }

  String get price {
    switch (this) {
      case BedType.generalWard:
        return '₹1,500/day';
      case BedType.semiPrivate:
        return '₹3,500/day';
      case BedType.privateRoom:
        return '₹6,000/day';
      case BedType.icu:
        return '₹12,000/day';
    }
  }
}

/// Extension for display-friendly [BedBookingStatus] names.
extension BedBookingStatusExtension on BedBookingStatus {
  String get displayName {
    switch (this) {
      case BedBookingStatus.active:
        return 'Active';
      case BedBookingStatus.released:
        return 'Released';
      case BedBookingStatus.cancelled:
        return 'Cancelled';
    }
  }
}

/// Data model representing a hospital bed booking.
class BedBookingModel {
  final String id;
  final String patientId;
  final String patientName;
  final String hospitalId;
  final String hospitalName;
  final BedType bedType;
  final BedBookingStatus status;
  final DateTime bookedAt;
  final DateTime? releasedAt;

  const BedBookingModel({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.hospitalId,
    required this.hospitalName,
    required this.bedType,
    this.status = BedBookingStatus.active,
    required this.bookedAt,
    this.releasedAt,
  });

  BedBookingModel copyWith({
    String? id,
    String? patientId,
    String? patientName,
    String? hospitalId,
    String? hospitalName,
    BedType? bedType,
    BedBookingStatus? status,
    DateTime? bookedAt,
    DateTime? releasedAt,
  }) {
    return BedBookingModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      hospitalId: hospitalId ?? this.hospitalId,
      hospitalName: hospitalName ?? this.hospitalName,
      bedType: bedType ?? this.bedType,
      status: status ?? this.status,
      bookedAt: bookedAt ?? this.bookedAt,
      releasedAt: releasedAt ?? this.releasedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'patientName': patientName,
      'hospitalId': hospitalId,
      'hospitalName': hospitalName,
      'bedType': bedType.name,
      'status': status.name,
      'bookedAt': bookedAt.toIso8601String(),
      'releasedAt': releasedAt?.toIso8601String(),
    };
  }

  factory BedBookingModel.fromJson(Map<String, dynamic> json) {
    return BedBookingModel(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      patientName: json['patientName'] as String,
      hospitalId: json['hospitalId'] as String,
      hospitalName: json['hospitalName'] as String,
      bedType: BedType.values.firstWhere(
        (t) => t.name == json['bedType'],
        orElse: () => BedType.generalWard,
      ),
      status: BedBookingStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => BedBookingStatus.active,
      ),
      bookedAt: DateTime.parse(json['bookedAt'] as String),
      releasedAt: json['releasedAt'] != null
          ? DateTime.parse(json['releasedAt'] as String)
          : null,
    );
  }
}
