import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/hospital_provider.dart';
import '../../providers/booking_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';

/// Hospital detail screen showing full information, doctors, facilities,
/// and bed status (Total / Vacant / Occupied) with booking actions.
class HospitalDetailScreen extends ConsumerWidget {
  const HospitalDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hospitalState = ref.watch(hospitalProvider);
    final hospital = hospitalState.selectedHospital;
    final bookingState = ref.watch(bookingProvider);

    if (hospital == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hospital Details')),
        body: const Center(child: Text('No hospital selected.')),
      );
    }

    final occupiedBeds = bookingState.occupiedBedsForHospital(hospital.id);
    final vacantBeds = hospital.totalBeds - occupiedBeds;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Hero Header ──
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                hospital.name,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                ),
                child: Center(
                  child: Icon(
                    Icons.local_hospital,
                    size: 64,
                    color: Colors.white.withValues(alpha: 0.3),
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
                  // ── Contact & Location ──
                  _buildInfoRow(Icons.location_on,
                      '${hospital.address}, ${hospital.city}, ${hospital.state}'),
                  _buildInfoRow(Icons.phone, hospital.phoneNumber),
                  if (hospital.email != null)
                    _buildInfoRow(Icons.email, hospital.email!),
                  const SizedBox(height: AppTheme.spacingMd),

                  // ── Rating ──
                  Row(
                    children: [
                      _buildStatCard(
                        context,
                        icon: Icons.star,
                        value: '${hospital.rating}',
                        label: 'Rating',
                        color: Colors.amber,
                      ),
                      const SizedBox(width: AppTheme.spacingSm),
                      _buildStatCard(
                        context,
                        icon: Icons.people,
                        value: '${hospital.doctors.length}',
                        label: 'Doctors',
                        color: AppTheme.secondaryColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingMd),

                  // ══════ BED AVAILABILITY SECTION ══════
                  Text('Bed Availability',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppTheme.spacingSm),
                  Row(
                    children: [
                      _buildBedCounter(
                        context,
                        icon: Icons.bed,
                        value: hospital.totalBeds,
                        label: 'Total Beds',
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(width: AppTheme.spacingSm),
                      _buildBedCounter(
                        context,
                        icon: Icons.check_circle_outline,
                        value: vacantBeds < 0 ? 0 : vacantBeds,
                        label: 'Vacant',
                        color: AppTheme.successColor,
                      ),
                      const SizedBox(width: AppTheme.spacingSm),
                      _buildBedCounter(
                        context,
                        icon: Icons.person_pin,
                        value: occupiedBeds,
                        label: 'Occupied',
                        color: AppTheme.errorColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Occupancy bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: hospital.totalBeds > 0
                          ? occupiedBeds / hospital.totalBeds
                          : 0.0,
                      backgroundColor: AppTheme.successColor.withValues(alpha: 0.2),
                      color: occupiedBeds / (hospital.totalBeds == 0 ? 1 : hospital.totalBeds) > 0.8
                          ? AppTheme.errorColor
                          : AppTheme.accentColor,
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(hospital.totalBeds > 0 ? (occupiedBeds / hospital.totalBeds * 100) : 0).toStringAsFixed(0)}% occupancy',
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // ── Specializations ──
                  Text('Specializations',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppTheme.spacingSm),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: hospital.specializations
                        .map((s) => Chip(
                              label: Text(s),
                              backgroundColor: AppTheme.primaryColor
                                  .withValues(alpha: 0.1),
                              labelStyle: const TextStyle(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.w500),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // ── Facilities ──
                  Text('Facilities',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppTheme.spacingSm),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: hospital.facilities
                        .map((f) => Chip(
                              avatar: const Icon(Icons.check_circle,
                                  size: 16, color: AppTheme.successColor),
                              label: Text(f),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // ── Doctors ──
                  Text('Active Doctors',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppTheme.spacingSm),
                  ...hospital.doctors.map((doctor) {
                    return Card(
                      margin: const EdgeInsets.only(
                          bottom: AppTheme.spacingSm),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.primaryColor.withValues(alpha: 0.1),
                          child: Text(
                            doctor.name.isNotEmpty
                                ? doctor.name[0]
                                : 'D',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                        title: Text(
                          doctor.name,
                          style:
                              const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${doctor.specialization} • ${doctor.qualification}\n'
                          '${doctor.experienceYears} yrs experience',
                          style: const TextStyle(fontSize: 12),
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star,
                                color: Colors.amber, size: 16),
                            Text(' ${doctor.rating}'),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: AppTheme.spacingLg),

                  // ── Action Buttons ──
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.calendar_today),
                          label: const Text('Book Appointment'),
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppConstants.routeBookAppointment,
                              arguments: {
                                'hospitalId': hospital.id,
                                'hospitalName': hospital.name,
                                'doctors': hospital.doctors,
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacingMd),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.bed),
                          label: const Text('Book Bed'),
                          onPressed: vacantBeds > 0
                              ? () {
                                  Navigator.pushNamed(
                                    context,
                                    AppConstants.routeBookBed,
                                    arguments: {
                                      'hospitalId': hospital.id,
                                      'hospitalName': hospital.name,
                                      'totalBeds': hospital.totalBeds,
                                    },
                                  );
                                }
                              : null,
                        ),
                      ),
                    ],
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

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.textSecondary, size: 18),
          const SizedBox(width: AppTheme.spacingSm),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 14, color: AppTheme.textSecondary)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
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
            Text(
              value,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w700, color: color),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Build a bed counter tile with icon, value, and label.
  Widget _buildBedCounter(
    BuildContext context, {
    required IconData icon,
    required int value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: AppTheme.spacingMd, horizontal: AppTheme.spacingSm),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              '$value',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                  fontSize: 11, color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
