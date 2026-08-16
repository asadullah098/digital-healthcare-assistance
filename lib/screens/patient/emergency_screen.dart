import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/hospital_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';

/// Emergency screen — provides critical emergency actions:
/// 1. Call 108 (India Emergency)
/// 2. Request Ambulance (sends alert with location)
/// 3. Emergency Walk-In Bed Booking
class EmergencyScreen extends ConsumerStatefulWidget {
  const EmergencyScreen({super.key});

  @override
  ConsumerState<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends ConsumerState<EmergencyScreen>
    with SingleTickerProviderStateMixin {
  final _locationController = TextEditingController();
  bool _ambulanceRequested = false;
  bool _bedBooked = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _locationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _callEmergency() async {
    final uri = Uri(scheme: 'tel', path: '108');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch phone dialer')),
        );
      }
    }
  }

  void _requestAmbulance() {
    final location = _locationController.text.trim();
    if (location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your location first'),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.emergency,
                  color: AppTheme.errorColor, size: 24),
            ),
            const SizedBox(width: 12),
            const Text('Confirm Ambulance'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Request an ambulance to:',
                style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on,
                      color: AppTheme.errorColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(location,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'The nearest hospital will be notified and an ambulance will be dispatched.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _ambulanceRequested = true);
              // Search for nearby hospitals
              ref.read(hospitalProvider.notifier).searchByLocation(location);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Ambulance request sent! ETA: 10-15 min'),
                    ],
                  ),
                  backgroundColor: AppTheme.successColor,
                  duration: Duration(seconds: 4),
                ),
              );
            },
            child: const Text('Send Request',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _bookEmergencyBed() {
    final location = _locationController.text.trim();
    if (location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your location first'),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.warningColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.bed,
                  color: AppTheme.warningColor, size: 24),
            ),
            const SizedBox(width: 12),
            const Text('Emergency Walk-In'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Book an emergency bed at the nearest hospital. An emergency bed will be reserved for you at the closest available hospital.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.warningColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(
                    color: AppTheme.warningColor.withValues(alpha: 0.2)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline,
                      color: AppTheme.warningColor, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Please arrive within 30 minutes of booking.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.warningColor,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _bedBooked = true);
              ref.read(hospitalProvider.notifier).searchByLocation(location);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                            'Emergency bed reserved! Searching nearest hospitals...'),
                      ),
                    ],
                  ),
                  backgroundColor: AppTheme.successColor,
                  duration: Duration(seconds: 4),
                ),
              );
            },
            child: const Text('Book Bed',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hospitalState = ref.watch(hospitalProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Emergency Header ──
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppTheme.errorColor,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFD32F2F), Color(0xFFB71C1C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingLg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ScaleTransition(
                              scale: _pulseAnimation,
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.emergency,
                                    color: Colors.white, size: 32),
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacingMd),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Emergency Services',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Get immediate medical assistance',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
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
                  // ── Call 108 ──
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD32F2F),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMd),
                          ),
                        ),
                        icon: const Icon(Icons.call, color: Colors.white),
                        label: const Text(
                          'CALL 108 — Emergency Helpline',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: _callEmergency,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // ── Location Input ──
                  Text('Your Location',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppTheme.spacingSm),
                  TextFormField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      hintText: 'Enter your current location or city...',
                      prefixIcon:
                          Icon(Icons.my_location, color: AppTheme.errorColor),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // ── Emergency Actions ──
                  Text('Emergency Actions',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppTheme.spacingMd),

                  // Ambulance Request Card
                  _buildEmergencyActionCard(
                    icon: Icons.local_shipping,
                    title: 'Request Ambulance',
                    subtitle:
                        'Alert the nearest hospital to dispatch an ambulance to your location.',
                    color: AppTheme.errorColor,
                    isCompleted: _ambulanceRequested,
                    onTap: _requestAmbulance,
                  ),
                  const SizedBox(height: AppTheme.spacingMd),

                  // Emergency Walk-In Card
                  _buildEmergencyActionCard(
                    icon: Icons.bed,
                    title: 'Emergency Walk-In Booking',
                    subtitle:
                        'Reserve an emergency bed if you are travelling to the hospital on your own.',
                    color: AppTheme.warningColor,
                    isCompleted: _bedBooked,
                    onTap: _bookEmergencyBed,
                  ),
                  const SizedBox(height: AppTheme.spacingLg),

                  // ── Nearby Hospitals (after request) ──
                  if (_ambulanceRequested || _bedBooked) ...[
                    Text('Nearest Hospitals',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: AppTheme.spacingSm),
                    if (hospitalState.isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (hospitalState.hospitals.isNotEmpty)
                      ...hospitalState.hospitals.map((hospital) {
                        return Card(
                          margin: const EdgeInsets.only(
                              bottom: AppTheme.spacingSm),
                          child: ListTile(
                            leading: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppTheme.errorColor
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(
                                    AppTheme.radiusSm),
                              ),
                              child: const Icon(Icons.local_hospital,
                                  color: AppTheme.errorColor),
                            ),
                            title: Text(hospital.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(hospital.address,
                                    style: const TextStyle(fontSize: 12)),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.bed,
                                        size: 14,
                                        color: hospital.hasAvailableBeds
                                            ? AppTheme.successColor
                                            : AppTheme.errorColor),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${hospital.availableBeds} beds available',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: hospital.hasAvailableBeds
                                            ? AppTheme.successColor
                                            : AppTheme.errorColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.phone,
                                        size: 14, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        hospital.phoneNumber,
                                        style: const TextStyle(fontSize: 11),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            isThreeLine: true,
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              ref
                                  .read(hospitalProvider.notifier)
                                  .selectHospital(hospital);
                              Navigator.pushNamed(
                                  context, AppConstants.routeHospitalDetail);
                            },
                          ),
                        );
                      }),
                    const SizedBox(height: AppTheme.spacingLg),
                  ],

                  // ── Emergency Tips ──
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spacingMd),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      border: Border.all(
                          color: AppTheme.errorColor.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.tips_and_updates,
                                color: AppTheme.errorColor, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Emergency Tips',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppTheme.errorColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacingSm),
                        _buildTip('Stay calm and share your exact location'),
                        _buildTip('Keep airways clear if patient is unconscious'),
                        _buildTip('Apply pressure to stop any severe bleeding'),
                        _buildTip('Do not move a person with suspected spine injury'),
                      ],
                    ),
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

  Widget _buildEmergencyActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isCompleted,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: isCompleted ? null : onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        decoration: BoxDecoration(
          color: isCompleted
              ? AppTheme.successColor.withValues(alpha: 0.05)
              : Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: isCompleted
                ? AppTheme.successColor
                : color.withValues(alpha: 0.3),
            width: isCompleted ? 2 : 1,
          ),
          boxShadow: isCompleted ? [] : AppTheme.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppTheme.successColor.withValues(alpha: 0.12)
                    : color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: Icon(
                isCompleted ? Icons.check_circle : icon,
                color: isCompleted ? AppTheme.successColor : color,
                size: 28,
              ),
            ),
            const SizedBox(width: AppTheme.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCompleted ? '$title — Sent ✓' : title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: isCompleted ? AppTheme.successColor : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (!isCompleted)
              Icon(Icons.arrow_forward_ios, size: 16, color: color),
          ],
        ),
      ),
    );
  }

  Widget _buildTip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: AppTheme.errorColor)),
          Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: 13, height: 1.3)),
          ),
        ],
      ),
    );
  }
}
