import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/appointment_model.dart';
import '../../models/bed_booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../utils/app_theme.dart';

/// Full screen showing all patient bookings in two tabs:
/// - Appointments (with cancel option for pending)
/// - Bed Bookings (with release option for active)
class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final bookingState = ref.watch(bookingProvider);
    final patientId = user?.id ?? '';

    final appointments = bookingState.appointmentsForPatient(patientId);
    final bedBookings = bookingState.bedBookingsForPatient(patientId);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Bookings'),
          bottom: TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white.withValues(alpha: 0.6),
            tabs: [
              Tab(
                icon: const Icon(Icons.calendar_today, size: 20),
                text: 'Appointments (${appointments.length})',
              ),
              Tab(
                icon: const Icon(Icons.bed, size: 20),
                text: 'Bed Bookings (${bedBookings.length})',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _AppointmentsTab(appointments: appointments, ref: ref),
            _BedBookingsTab(bedBookings: bedBookings, ref: ref),
          ],
        ),
      ),
    );
  }
}

// ─── Appointments Tab ────────────────────────────────────────────────────────

class _AppointmentsTab extends StatelessWidget {
  final List<AppointmentModel> appointments;
  final WidgetRef ref;

  const _AppointmentsTab({required this.appointments, required this.ref});

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return _buildEmptyState(
        icon: Icons.calendar_today,
        title: 'No Appointments Yet',
        subtitle: 'Your booked appointments will appear here.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        final appt = appointments[index];
        return _AppointmentCard(appointment: appt, ref: ref);
      },
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final WidgetRef ref;

  const _AppointmentCard({required this.appointment, required this.ref});

  Color _statusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return AppTheme.warningColor;
      case AppointmentStatus.confirmed:
        return AppTheme.primaryColor;
      case AppointmentStatus.completed:
        return AppTheme.successColor;
      case AppointmentStatus.cancelled:
        return AppTheme.errorColor;
    }
  }

  IconData _statusIcon(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.pending:
        return Icons.schedule;
      case AppointmentStatus.confirmed:
        return Icons.check_circle;
      case AppointmentStatus.completed:
        return Icons.done_all;
      case AppointmentStatus.cancelled:
        return Icons.cancel;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(appointment.status);
    final date = appointment.appointmentDate;
    final dateStr = '${date.day}/${date.month}/${date.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.cardShadow,
        border: Border(
          left: BorderSide(color: color, width: 4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                Icon(Icons.local_hospital,
                    color: AppTheme.primaryColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    appointment.hospitalName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_statusIcon(appointment.status),
                          size: 14, color: color),
                      const SizedBox(width: 4),
                      Text(
                        appointment.status.name.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Doctor info
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor:
                      AppTheme.secondaryColor.withValues(alpha: 0.1),
                  child: Text(
                    appointment.doctorName.isNotEmpty
                        ? appointment.doctorName[0]
                        : 'D',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.secondaryColor,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appointment.doctorName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      Text(
                        appointment.specialization,
                        style: const TextStyle(
                            fontSize: 11, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Date & Time
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month,
                      size: 16, color: AppTheme.primaryColor),
                  const SizedBox(width: 6),
                  Text(
                    dateStr,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.access_time,
                      size: 16, color: AppTheme.primaryColor),
                  const SizedBox(width: 6),
                  Text(
                    appointment.timeSlot,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),

            // Cancel button for pending appointments
            if (appointment.status == AppointmentStatus.pending) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.cancel_outlined, size: 18),
                  label: const Text('Cancel Appointment'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.errorColor,
                    side: const BorderSide(color: AppTheme.errorColor),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Cancel Appointment?'),
                        content: const Text(
                            'Are you sure you want to cancel this appointment?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('No'),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.errorColor),
                            onPressed: () {
                              ref
                                  .read(bookingProvider.notifier)
                                  .cancelAppointment(appointment.id);
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Appointment cancelled'),
                                  backgroundColor: AppTheme.errorColor,
                                ),
                              );
                            },
                            child: const Text('Yes, Cancel'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Bed Bookings Tab ────────────────────────────────────────────────────────

class _BedBookingsTab extends StatelessWidget {
  final List<BedBookingModel> bedBookings;
  final WidgetRef ref;

  const _BedBookingsTab({required this.bedBookings, required this.ref});

  @override
  Widget build(BuildContext context) {
    if (bedBookings.isEmpty) {
      return _buildEmptyState(
        icon: Icons.bed,
        title: 'No Bed Bookings',
        subtitle: 'Your bed reservations will appear here.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      itemCount: bedBookings.length,
      itemBuilder: (context, index) {
        final booking = bedBookings[index];
        return _BedBookingCard(booking: booking, ref: ref);
      },
    );
  }
}

class _BedBookingCard extends StatelessWidget {
  final BedBookingModel booking;
  final WidgetRef ref;

  const _BedBookingCard({required this.booking, required this.ref});

  Color _statusColor(BedBookingStatus status) {
    switch (status) {
      case BedBookingStatus.active:
        return AppTheme.successColor;
      case BedBookingStatus.released:
        return AppTheme.textSecondary;
      case BedBookingStatus.cancelled:
        return AppTheme.errorColor;
    }
  }

  IconData _bedIcon(BedType type) {
    switch (type) {
      case BedType.generalWard:
        return Icons.bed;
      case BedType.semiPrivate:
        return Icons.single_bed;
      case BedType.privateRoom:
        return Icons.king_bed;
      case BedType.icu:
        return Icons.monitor_heart;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(booking.status);
    final bookedDate = booking.bookedAt;
    final dateStr =
        '${bookedDate.day}/${bookedDate.month}/${bookedDate.year} at '
        '${bookedDate.hour.toString().padLeft(2, '0')}:'
        '${bookedDate.minute.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.cardShadow,
        border: Border(
          left: BorderSide(color: color, width: 4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Icon(_bedIcon(booking.bedType),
                      color: AppTheme.primaryColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.bedType.displayName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        booking.hospitalName,
                        style: const TextStyle(
                            fontSize: 13, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Text(
                    booking.status.displayName.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Details
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.attach_money,
                          size: 16, color: AppTheme.accentColor),
                      const SizedBox(width: 6),
                      Text(
                        booking.bedType.price,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: AppTheme.accentColor,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.access_time,
                          size: 16, color: AppTheme.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        'Booked: $dateStr',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                  if (booking.releasedAt != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.logout,
                            size: 16, color: AppTheme.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          'Released: ${booking.releasedAt!.day}/${booking.releasedAt!.month}/${booking.releasedAt!.year}',
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Release button for active bookings
            if (booking.status == BedBookingStatus.active) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.exit_to_app, size: 18),
                  label: const Text('Release Bed'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.secondaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Release Bed?'),
                        content: Text(
                          'Release your ${booking.bedType.displayName} bed at '
                          '${booking.hospitalName}?\n\n'
                          'This will mark the bed as available for others.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.secondaryColor),
                            onPressed: () {
                              ref
                                  .read(bookingProvider.notifier)
                                  .releaseBed(booking.id);
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Bed released successfully!'),
                                  backgroundColor: AppTheme.successColor,
                                ),
                              );
                            },
                            child: const Text('Release'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Empty State ─────────────────────────────────────────────────────────────

Widget _buildEmptyState({
  required IconData icon,
  required String title,
  required String subtitle,
}) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(AppTheme.spacingXl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 40, color: AppTheme.primaryColor),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
