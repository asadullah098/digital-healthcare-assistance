import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/appointment_model.dart';
import '../../models/bed_booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/dashboard_card.dart';

/// Hospital Staff Dashboard.
/// Shows real-time booking stats, recent appointments, active bed bookings,
/// and management actions.
class StaffDashboardScreen extends ConsumerWidget {
  const StaffDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final bookingState = ref.watch(bookingProvider);

    final allAppointments = bookingState.appointments;
    final todayCount = bookingState.todayAppointmentCount;
    final activeBeds = bookingState.allActiveBedBookings;
    final pendingAppointments = allAppointments
        .where((a) => a.status == AppointmentStatus.pending)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00897B), Color(0xFF00695C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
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
                              radius: 24,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.2),
                              child: const Icon(Icons.local_hospital,
                                  color: Colors.white),
                            ),
                            const SizedBox(width: AppTheme.spacingMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Staff Portal',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white
                                          .withValues(alpha: 0.8),
                                    ),
                                  ),
                                  Text(
                                    user?.name ?? 'Hospital Staff',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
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
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppTheme.spacingSm),
                  Text('Quick Stats',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: AppTheme.spacingMd),

                  // ── Stat Cards Row ── (LIVE DATA)
                  Row(
                    children: [
                      _buildStatTile(
                        icon: Icons.bed,
                        value: '${activeBeds.length}',
                        label: 'Occupied Beds',
                        color: AppTheme.errorColor,
                      ),
                      const SizedBox(width: AppTheme.spacingSm),
                      _buildStatTile(
                        icon: Icons.calendar_today,
                        value: '$todayCount',
                        label: "Today's Appts",
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(width: AppTheme.spacingSm),
                      _buildStatTile(
                        icon: Icons.pending_actions,
                        value: '${pendingAppointments.length}',
                        label: 'Pending',
                        color: AppTheme.warningColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // ═══ RECENT APPOINTMENTS SECTION ═══
                  Text('Recent Appointments',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: AppTheme.spacingMd),

                  if (allAppointments.isEmpty)
                    _buildEmptyCard(
                      icon: Icons.calendar_today,
                      message: 'No appointments yet',
                    )
                  else
                    ...allAppointments.take(5).map(
                        (appt) => _buildAppointmentTile(context, appt)),

                  const SizedBox(height: AppTheme.spacingLg),

                  // ═══ ACTIVE BED BOOKINGS SECTION ═══
                  Text('Active Bed Bookings',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: AppTheme.spacingMd),

                  if (activeBeds.isEmpty)
                    _buildEmptyCard(
                      icon: Icons.bed,
                      message: 'No active bed bookings',
                    )
                  else
                    ...activeBeds
                        .take(5)
                        .map((b) => _buildBedBookingTile(context, b)),

                  const SizedBox(height: AppTheme.spacingLg),

                  Text('Management',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: AppTheme.spacingMd),

                  // ── Action Cards ──
                  DashboardCard(
                    icon: Icons.bed,
                    title: 'Update Bed Availability',
                    subtitle:
                        'Update real-time bed counts for your hospital.',
                    gradient: const LinearGradient(
                      colors: [Color(0xFF43A047), Color(0xFF2E7D32)],
                    ),
                    onTap: () => Navigator.pushNamed(
                        context, AppConstants.routeUpdateBeds),
                  ),
                  const SizedBox(height: AppTheme.spacingMd),

                  DashboardCard(
                    icon: Icons.edit_note,
                    title: 'Update Hospital Info',
                    subtitle:
                        'Edit facilities, active doctors, and specializations.',
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                    ),
                    onTap: () => Navigator.pushNamed(
                        context, AppConstants.routeUpdateHospitalInfo),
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

  // ── Helpers ──

  Widget _buildStatTile({
    required IconData icon,
    required String value,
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
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w700, color: color)),
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: AppTheme.textSecondary),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentTile(BuildContext context, AppointmentModel appt) {
    final statusColor = _statusColor(appt.status);
    final date = appt.appointmentDate;
    final dateStr = '${date.day}/${date.month}/${date.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.cardShadow,
        border: Border(left: BorderSide(color: statusColor, width: 3)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
            child: Text(
              appt.patientName.isNotEmpty ? appt.patientName[0] : 'P',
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
                  appt.patientName,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                ),
                Text(
                  '${appt.doctorName} • $dateStr • ${appt.timeSlot}',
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

  Widget _buildBedBookingTile(BuildContext context, BedBookingModel booking) {
    final bookedDate = booking.bookedAt;
    final dateStr = '${bookedDate.day}/${bookedDate.month}/${bookedDate.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.cardShadow,
        border: Border(
            left: BorderSide(color: AppTheme.successColor, width: 3)),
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
                  booking.patientName,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                ),
                Text(
                  '${booking.bedType.displayName} • ${booking.hospitalName} • $dateStr',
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
              color: AppTheme.successColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
            child: const Text(
              'ACTIVE',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppTheme.successColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCard({
    required IconData icon,
    required String message,
  }) {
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
          Icon(icon, size: 36, color: AppTheme.textHint),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(
                fontSize: 13, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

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
}
