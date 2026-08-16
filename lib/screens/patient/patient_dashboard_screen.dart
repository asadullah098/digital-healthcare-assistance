import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/appointment_model.dart';
import '../../models/bed_booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/dashboard_card.dart';

/// Patient Dashboard — main hub for patients.
/// Provides quick access to symptom analysis, hospital search, emergency,
/// and shows the patient's booked appointments and bed bookings.
class PatientDashboardScreen extends ConsumerWidget {
  const PatientDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final bookingState = ref.watch(bookingProvider);
    final patientId = user?.id ?? '';

    final appointments = bookingState.appointmentsForPatient(patientId);
    final bedBookings = bookingState.bedBookingsForPatient(patientId);
    final activeAppointments = appointments
        .where((a) => a.status != AppointmentStatus.cancelled)
        .toList();
    final activeBedBookings = bedBookings
        .where((b) => b.status == BedBookingStatus.active)
        .toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Gradient App Bar ──
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.2),
                              child: Text(
                                user?.name.isNotEmpty == true
                                    ? user!.name[0].toUpperCase()
                                    : 'P',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacingMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hello, ${user?.name ?? 'Patient'} 👋',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'How are you feeling today?',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white
                                          .withValues(alpha: 0.85),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.logout,
                                  color: Colors.white),
                              onPressed: () {
                                ref.read(authProvider.notifier).logout();
                                Navigator.pushReplacementNamed(
                                    context, AppConstants.routeLogin);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Dashboard Content ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ═══ EMERGENCY SOS SECTION ═══
                  const SizedBox(height: AppTheme.spacingSm),
                  _buildEmergencyCard(context),
                  const SizedBox(height: AppTheme.spacingLg),

                  // ── Quick Actions ──
                  Text(
                    'Quick Actions',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppTheme.spacingMd),

                  // Symptom Analysis
                  DashboardCard(
                    icon: Icons.medical_information,
                    title: 'Enter Symptoms',
                    subtitle:
                        'Describe your symptoms and get AI-powered disease prediction with hospital recommendations.',
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                    ),
                    onTap: () => Navigator.pushNamed(
                        context, AppConstants.routeSymptomEntry),
                  ),
                  const SizedBox(height: AppTheme.spacingMd),

                  // Hospital Search
                  DashboardCard(
                    icon: Icons.location_on,
                    title: 'Search Hospital by Location',
                    subtitle:
                        'Find hospitals near you with available beds, doctors, and facilities.',
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00897B), Color(0xFF00695C)],
                    ),
                    onTap: () => Navigator.pushNamed(
                        context, AppConstants.routeHospitalSearch),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // ═══════════════════════════════════════════════════════════
                  // ═══ MY BOOKINGS SECTION ═══
                  // ═══════════════════════════════════════════════════════════
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'My Bookings',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      if (appointments.isNotEmpty || bedBookings.isNotEmpty)
                        TextButton.icon(
                          icon: const Icon(Icons.arrow_forward, size: 16),
                          label: const Text('View All'),
                          onPressed: () => Navigator.pushNamed(
                              context, AppConstants.routeMyBookings),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingSm),

                  // ── Booking summary counters ──
                  Row(
                    children: [
                      _buildBookingCounter(
                        icon: Icons.calendar_today,
                        count: activeAppointments.length,
                        label: 'Appointments',
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(width: AppTheme.spacingSm),
                      _buildBookingCounter(
                        icon: Icons.bed,
                        count: activeBedBookings.length,
                        label: 'Active Beds',
                        color: AppTheme.secondaryColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingMd),

                  // ── Recent Appointments Preview ──
                  if (activeAppointments.isNotEmpty) ...[
                    const Text(
                      'Upcoming Appointments',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingSm),
                    ...activeAppointments.take(2).map(
                        (appt) => _buildAppointmentPreview(context, appt)),
                  ],

                  // ── Active Bed Bookings Preview ──
                  if (activeBedBookings.isNotEmpty) ...[
                    const SizedBox(height: AppTheme.spacingMd),
                    const Text(
                      'Active Bed Bookings',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingSm),
                    ...activeBedBookings
                        .take(2)
                        .map((b) => _buildBedBookingPreview(context, ref, b)),
                  ],

                  // ── Empty booking state ──
                  if (appointments.isEmpty && bedBookings.isEmpty)
                    _buildEmptyBookingsCard(context),

                  const SizedBox(height: AppTheme.spacingLg),

                  // ── Health Tips ──
                  Text(
                    'Health Tips',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppTheme.spacingMd),

                  _buildHealthTipCard(
                    context,
                    icon: Icons.water_drop,
                    title: 'Stay Hydrated',
                    tip:
                        'Drink at least 8 glasses of water daily to maintain optimal health.',
                    color: const Color(0xFF42A5F5),
                  ),
                  const SizedBox(height: AppTheme.spacingSm),
                  _buildHealthTipCard(
                    context,
                    icon: Icons.nightlight_round,
                    title: 'Quality Sleep',
                    tip:
                        'Aim for 7-9 hours of sleep every night for better immunity.',
                    color: const Color(0xFF7E57C2),
                  ),
                  const SizedBox(height: AppTheme.spacingSm),
                  _buildHealthTipCard(
                    context,
                    icon: Icons.fitness_center,
                    title: 'Regular Exercise',
                    tip:
                        '30 minutes of daily exercise reduces the risk of chronic diseases.',
                    color: const Color(0xFFEF5350),
                  ),
                  const SizedBox(height: AppTheme.spacingXl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // ═══ WIDGET BUILDERS ═══
  // ═══════════════════════════════════════════════════════════════════════════

  /// Emergency SOS Card — prominent red card at the top of dashboard.
  Widget _buildEmergencyCard(BuildContext context) {
    return InkWell(
      onTap: () =>
          Navigator.pushNamed(context, AppConstants.routeEmergency),
      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFD32F2F), Color(0xFFB71C1C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD32F2F).withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: const Icon(Icons.emergency, color: Colors.white, size: 32),
            ),
            const SizedBox(width: AppTheme.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🚨 Emergency SOS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Request ambulance or book emergency bed instantly',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                color: Colors.white70, size: 18),
          ],
        ),
      ),
    );
  }

  /// Booking counters row (appointments/beds).
  Widget _buildBookingCounter({
    required IconData icon,
    required int count,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Appointment preview card.
  Widget _buildAppointmentPreview(
      BuildContext context, AppointmentModel appt) {
    final date = appt.appointmentDate;
    final dateStr = '${date.day}/${date.month}/${date.year}';
    final statusColor = _appointmentStatusColor(appt.status);

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.cardShadow,
        border: Border(
          left: BorderSide(color: statusColor, width: 3),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
            child: Text(
              appt.doctorName.isNotEmpty ? appt.doctorName[0] : 'D',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryColor,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appt.doctorName,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                ),
                Text(
                  '${appt.hospitalName} • $dateStr • ${appt.timeSlot}',
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
            child: Text(
              appt.status.name.toUpperCase(),
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Bed booking preview card with release button.
  Widget _buildBedBookingPreview(
      BuildContext context, WidgetRef ref, BedBookingModel booking) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.cardShadow,
        border: Border(
          left: BorderSide(color: AppTheme.successColor, width: 3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.secondaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: const Icon(Icons.bed,
                color: AppTheme.secondaryColor, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${booking.bedType.displayName} — ${booking.hospitalName}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${booking.bedType.price} • Booked ${_formatDate(booking.bookedAt)}',
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 30,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.secondaryColor,
                side: const BorderSide(color: AppTheme.secondaryColor),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                textStyle: const TextStyle(fontSize: 11),
              ),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Release Bed?'),
                    content: Text(
                      'Release your ${booking.bedType.displayName} bed at '
                      '${booking.hospitalName}?',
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
                              content: Text('Bed released successfully!'),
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
              child: const Text('Release'),
            ),
          ),
        ],
      ),
    );
  }

  /// Empty state card when no bookings exist.
  Widget _buildEmptyBookingsCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.event_note,
                color: AppTheme.primaryColor, size: 28),
          ),
          const SizedBox(height: 12),
          const Text(
            'No Bookings Yet',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Search for a hospital and book an appointment\nor bed to get started.',
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHealthTipCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String tip,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: AppTheme.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tip,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ──

  Color _appointmentStatusColor(AppointmentStatus status) {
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

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
