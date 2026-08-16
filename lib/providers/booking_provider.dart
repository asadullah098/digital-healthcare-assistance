import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/appointment_model.dart';
import '../models/bed_booking_model.dart';

// ─── Booking State ───────────────────────────────────────────────────────────
/// Centralized state for all appointments and bed bookings in the system.
class BookingState {
  final List<AppointmentModel> appointments;
  final List<BedBookingModel> bedBookings;

  const BookingState({
    this.appointments = const [],
    this.bedBookings = const [],
  });

  BookingState copyWith({
    List<AppointmentModel>? appointments,
    List<BedBookingModel>? bedBookings,
  }) {
    return BookingState(
      appointments: appointments ?? this.appointments,
      bedBookings: bedBookings ?? this.bedBookings,
    );
  }

  // ── Appointment Queries ──

  /// All appointments for a specific patient.
  List<AppointmentModel> appointmentsForPatient(String patientId) {
    return appointments.where((a) => a.patientId == patientId).toList()
      ..sort((a, b) => b.appointmentDate.compareTo(a.appointmentDate));
  }

  /// All appointments for a specific hospital.
  List<AppointmentModel> appointmentsForHospital(String hospitalId) {
    return appointments.where((a) => a.hospitalId == hospitalId).toList()
      ..sort((a, b) => b.appointmentDate.compareTo(a.appointmentDate));
  }

  /// Count of today's appointments.
  int get todayAppointmentCount {
    final now = DateTime.now();
    return appointments.where((a) {
      return a.appointmentDate.year == now.year &&
          a.appointmentDate.month == now.month &&
          a.appointmentDate.day == now.day &&
          a.status != AppointmentStatus.cancelled;
    }).length;
  }

  // ── Bed Booking Queries ──

  /// All bed bookings for a specific patient.
  List<BedBookingModel> bedBookingsForPatient(String patientId) {
    return bedBookings.where((b) => b.patientId == patientId).toList()
      ..sort((a, b) => b.bookedAt.compareTo(a.bookedAt));
  }

  /// All bed bookings for a specific hospital.
  List<BedBookingModel> bedBookingsForHospital(String hospitalId) {
    return bedBookings.where((b) => b.hospitalId == hospitalId).toList()
      ..sort((a, b) => b.bookedAt.compareTo(a.bookedAt));
  }

  /// Number of **active** (occupied) beds for a hospital.
  int occupiedBedsForHospital(String hospitalId) {
    return bedBookings
        .where((b) =>
            b.hospitalId == hospitalId &&
            b.status == BedBookingStatus.active)
        .length;
  }

  /// Number of **active** bed bookings for a specific bed type at a hospital.
  int occupiedBedsOfType(String hospitalId, BedType bedType) {
    return bedBookings
        .where((b) =>
            b.hospitalId == hospitalId &&
            b.bedType == bedType &&
            b.status == BedBookingStatus.active)
        .length;
  }

  /// All active bed bookings across the system.
  List<BedBookingModel> get allActiveBedBookings {
    return bedBookings
        .where((b) => b.status == BedBookingStatus.active)
        .toList()
      ..sort((a, b) => b.bookedAt.compareTo(a.bookedAt));
  }

  /// Total active bed count.
  int get totalOccupiedBeds {
    return bedBookings
        .where((b) => b.status == BedBookingStatus.active)
        .length;
  }
}

// ─── Booking Notifier ────────────────────────────────────────────────────────
/// Manages all appointment and bed booking state transitions.
class BookingNotifier extends Notifier<BookingState> {
  @override
  BookingState build() => const BookingState();

  // ────────────── APPOINTMENTS ──────────────

  /// Book a new appointment.
  void bookAppointment({
    required String patientId,
    required String patientName,
    required String hospitalId,
    required String hospitalName,
    required String doctorId,
    required String doctorName,
    required String specialization,
    required DateTime appointmentDate,
    required String timeSlot,
    String? symptoms,
    String? predictedDisease,
  }) {
    final appointment = AppointmentModel(
      id: 'apt_${DateTime.now().millisecondsSinceEpoch}',
      patientId: patientId,
      patientName: patientName,
      hospitalId: hospitalId,
      hospitalName: hospitalName,
      doctorId: doctorId,
      doctorName: doctorName,
      specialization: specialization,
      appointmentDate: appointmentDate,
      timeSlot: timeSlot,
      status: AppointmentStatus.pending,
      symptoms: symptoms,
      predictedDisease: predictedDisease,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(
      appointments: [...state.appointments, appointment],
    );
  }

  /// Cancel a pending appointment.
  void cancelAppointment(String appointmentId) {
    final updated = state.appointments.map((a) {
      if (a.id == appointmentId && a.status == AppointmentStatus.pending) {
        return AppointmentModel(
          id: a.id,
          patientId: a.patientId,
          patientName: a.patientName,
          hospitalId: a.hospitalId,
          hospitalName: a.hospitalName,
          doctorId: a.doctorId,
          doctorName: a.doctorName,
          specialization: a.specialization,
          appointmentDate: a.appointmentDate,
          timeSlot: a.timeSlot,
          status: AppointmentStatus.cancelled,
          symptoms: a.symptoms,
          predictedDisease: a.predictedDisease,
          notes: a.notes,
          createdAt: a.createdAt,
        );
      }
      return a;
    }).toList();
    state = state.copyWith(appointments: updated);
  }

  // ────────────── BED BOOKINGS ──────────────

  /// Book a hospital bed.
  void bookBed({
    required String patientId,
    required String patientName,
    required String hospitalId,
    required String hospitalName,
    required BedType bedType,
  }) {
    final booking = BedBookingModel(
      id: 'bed_${DateTime.now().millisecondsSinceEpoch}',
      patientId: patientId,
      patientName: patientName,
      hospitalId: hospitalId,
      hospitalName: hospitalName,
      bedType: bedType,
      status: BedBookingStatus.active,
      bookedAt: DateTime.now(),
    );
    state = state.copyWith(
      bedBookings: [...state.bedBookings, booking],
    );
  }

  /// Release (discharge) a bed booking.
  void releaseBed(String bookingId) {
    final updated = state.bedBookings.map((b) {
      if (b.id == bookingId && b.status == BedBookingStatus.active) {
        return b.copyWith(
          status: BedBookingStatus.released,
          releasedAt: DateTime.now(),
        );
      }
      return b;
    }).toList();
    state = state.copyWith(bedBookings: updated);
  }

  /// Cancel a bed booking.
  void cancelBedBooking(String bookingId) {
    final updated = state.bedBookings.map((b) {
      if (b.id == bookingId && b.status == BedBookingStatus.active) {
        return b.copyWith(
          status: BedBookingStatus.cancelled,
          releasedAt: DateTime.now(),
        );
      }
      return b;
    }).toList();
    state = state.copyWith(bedBookings: updated);
  }
}

// ─── Provider ────────────────────────────────────────────────────────────────
/// The primary booking state provider used throughout the app.
final bookingProvider = NotifierProvider<BookingNotifier, BookingState>(
  BookingNotifier.new,
);
