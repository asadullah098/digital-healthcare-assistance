import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/appointment_model.dart';
import '../../models/bed_booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';

/// System Admin Dashboard.
/// Provides high-level oversight with live booking stats.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final bookingState = ref.watch(bookingProvider);

    final totalAppointments = bookingState.appointments.length;
    final activeAppointments = bookingState.appointments
        .where((a) => a.status != AppointmentStatus.cancelled)
        .length;
    final totalBedBookings = bookingState.bedBookings.length;
    final activeBeds = bookingState.totalOccupiedBeds;
    final allAppointments = bookingState.appointments.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final allActiveBeds = bookingState.allActiveBedBookings;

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
                    colors: [Color(0xFF6A1B9A), Color(0xFF4A148C)],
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
                              child: const Icon(
                                  Icons.admin_panel_settings,
                                  color: Colors.white),
                            ),
                            const SizedBox(width: AppTheme.spacingMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Admin Portal',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white
                                          .withValues(alpha: 0.8),
                                    ),
                                  ),
                                  Text(
                                    user?.name ?? 'System Admin',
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
                  Text('System Overview',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: AppTheme.spacingMd),

                  // ── Stats Grid (LIVE DATA) ──
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: AppTheme.spacingSm,
                    mainAxisSpacing: AppTheme.spacingSm,
                    childAspectRatio: 1.4,
                    children: [
                      _buildAdminStat(
                        icon: Icons.calendar_today,
                        value: '$totalAppointments',
                        label: 'Total Appointments',
                        color: AppTheme.primaryColor,
                      ),
                      _buildAdminStat(
                        icon: Icons.check_circle,
                        value: '$activeAppointments',
                        label: 'Active Appointments',
                        color: AppTheme.secondaryColor,
                      ),
                      _buildAdminStat(
                        icon: Icons.bed,
                        value: '$totalBedBookings',
                        label: 'Total Bed Bookings',
                        color: AppTheme.accentColor,
                      ),
                      _buildAdminStat(
                        icon: Icons.person_pin,
                        value: '$activeBeds',
                        label: 'Beds Occupied Now',
                        color: AppTheme.errorColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // ═══ ALL APPOINTMENTS ═══
                  Text('All Appointments',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: AppTheme.spacingMd),

                  if (allAppointments.isEmpty)
                    _buildEmptyCard(
                      icon: Icons.calendar_today,
                      message: 'No appointments in the system yet',
                    )
                  else
                    ...allAppointments.take(8).map(
                        (appt) => _buildAppointmentTile(context, appt)),

                  const SizedBox(height: AppTheme.spacingLg),

                  // ═══ ALL ACTIVE BED BOOKINGS ═══
                  Text('Active Bed Bookings',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: AppTheme.spacingMd),

                  if (allActiveBeds.isEmpty)
                    _buildEmptyCard(
                      icon: Icons.bed,
                      message: 'No active bed bookings',
                    )
                  else
                    ...allActiveBeds
                        .take(8)
                        .map((b) => _buildBedBookingTile(context, b)),

                  const SizedBox(height: AppTheme.spacingLg),

                  Text('Management',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: AppTheme.spacingMd),

                  _buildManagementTile(
                    context,
                    icon: Icons.local_hospital,
                    title: 'Manage Hospitals',
                    subtitle: 'View, add, and moderate hospital listings',
                    color: AppTheme.primaryColor,
                  ),
                  _buildManagementTile(
                    context,
                    icon: Icons.people,
                    title: 'Manage Users',
                    subtitle: 'View patient, staff, and admin accounts',
                    color: AppTheme.secondaryColor,
                  ),
                  _buildManagementTile(
                    context,
                    icon: Icons.analytics,
                    title: 'Analytics & Reports',
                    subtitle: 'System health, usage trends, and insights',
                    color: const Color(0xFF7E57C2),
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

  Widget _buildAdminStat({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Text(value,
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w700, color: color)),
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: AppTheme.textSecondary)),
        ],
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
            radius: 16,
            backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
            child: Text(
              appt.patientName.isNotEmpty ? appt.patientName[0] : 'P',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryColor,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${appt.patientName} → ${appt.doctorName}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${appt.hospitalName} • $dateStr • ${appt.timeSlot}',
                  style: const TextStyle(
                      fontSize: 10, color: AppTheme.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
            child: Text(
              appt.status.name.toUpperCase(),
              style: TextStyle(
                fontSize: 8,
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
    final dateStr =
        '${booking.bookedAt.day}/${booking.bookedAt.month}/${booking.bookedAt.year}';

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
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.secondaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: const Icon(Icons.bed,
                color: AppTheme.secondaryColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${booking.patientName} — ${booking.bedType.displayName}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${booking.hospitalName} • $dateStr',
                  style: const TextStyle(
                      fontSize: 10, color: AppTheme.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
            child: const Text(
              'ACTIVE',
              style: TextStyle(
                fontSize: 8,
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

  Widget _buildManagementTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
          child: Icon(icon, color: color),
        ),
        title:
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // TODO: Navigate to respective management screen.
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title — Coming soon')),
          );
        },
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
