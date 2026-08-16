import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/bed_booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../utils/app_theme.dart';

/// Screen for booking a hospital bed.
/// Receives hospital info via route arguments.
/// Shows bed type availability with occupied/vacant counts.
class BookBedScreen extends ConsumerWidget {
  const BookBedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final hospitalId = args?['hospitalId'] as String? ?? '';
    final hospitalName = args?['hospitalName'] as String? ?? 'Hospital';
    final totalBeds = args?['totalBeds'] as int? ?? 50;

    final bookingState = ref.watch(bookingProvider);

    // Distribute total beds across types (simulated breakdown).
    final bedDistribution = _distributeBeds(totalBeds);

    return Scaffold(
      appBar: AppBar(title: const Text('Book Bed')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hospital Banner ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00897B), Color(0xFF00695C)],
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.local_hospital,
                          color: Colors.white, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          hospitalName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Bed summary counters
                  Row(
                    children: [
                      _buildCounterChip(
                        'Total',
                        totalBeds,
                        Colors.white,
                      ),
                      const SizedBox(width: 8),
                      _buildCounterChip(
                        'Occupied',
                        bookingState.occupiedBedsForHospital(hospitalId),
                        const Color(0xFFFFCDD2),
                      ),
                      const SizedBox(width: 8),
                      _buildCounterChip(
                        'Vacant',
                        totalBeds -
                            bookingState.occupiedBedsForHospital(hospitalId),
                        const Color(0xFFC8E6C9),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),

            Text('Select Bed Type',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppTheme.spacingMd),

            // ── Bed Type Cards ──
            ...BedType.values.map((bedType) {
              final totalOfType = bedDistribution[bedType] ?? 0;
              final occupiedOfType =
                  bookingState.occupiedBedsOfType(hospitalId, bedType);
              final availableOfType = totalOfType - occupiedOfType;

              return Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spacingSm),
                child: _BedTypeCard(
                  bedType: bedType,
                  totalBeds: totalOfType,
                  available: availableOfType < 0 ? 0 : availableOfType,
                  occupied: occupiedOfType,
                  onBook: availableOfType > 0
                      ? () => _confirmBooking(
                            context,
                            ref,
                            hospitalId: hospitalId,
                            hospitalName: hospitalName,
                            bedType: bedType,
                            available: availableOfType,
                          )
                      : null,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCounterChip(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Text(
        '$label: $count',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  /// Simulates a reasonable bed distribution across types.
  Map<BedType, int> _distributeBeds(int total) {
    if (total <= 0) {
      return {
        BedType.generalWard: 0,
        BedType.semiPrivate: 0,
        BedType.privateRoom: 0,
        BedType.icu: 0,
      };
    }
    final general = (total * 0.45).round();
    final semi = (total * 0.25).round();
    final priv = (total * 0.18).round();
    final icu = total - general - semi - priv; // remainder
    return {
      BedType.generalWard: general,
      BedType.semiPrivate: semi,
      BedType.privateRoom: priv,
      BedType.icu: icu < 0 ? 0 : icu,
    };
  }

  void _confirmBooking(
    BuildContext context,
    WidgetRef ref, {
    required String hospitalId,
    required String hospitalName,
    required BedType bedType,
    required int available,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Confirm ${bedType.displayName} Booking'),
        content: Text(
          'Book a ${bedType.displayName} bed at ${bedType.price}?\n'
          '$available bed(s) currently available.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final user = ref.read(authProvider).user;

              ref.read(bookingProvider.notifier).bookBed(
                    patientId: user?.id ?? 'guest',
                    patientName: user?.name ?? 'Guest Patient',
                    hospitalId: hospitalId,
                    hospitalName: hospitalName,
                    bedType: bedType,
                  );

              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      '${bedType.displayName} bed booked successfully!'),
                  backgroundColor: AppTheme.successColor,
                ),
              );
              Navigator.pop(context);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}

// ─── Bed Type Card ───────────────────────────────────────────────────────────

class _BedTypeCard extends StatelessWidget {
  final BedType bedType;
  final int totalBeds;
  final int available;
  final int occupied;
  final VoidCallback? onBook;

  const _BedTypeCard({
    required this.bedType,
    required this.totalBeds,
    required this.available,
    required this.occupied,
    this.onBook,
  });

  IconData get _icon {
    switch (bedType) {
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

  Color get _color {
    switch (bedType) {
      case BedType.generalWard:
        return AppTheme.secondaryColor;
      case BedType.semiPrivate:
        return AppTheme.primaryColor;
      case BedType.privateRoom:
        return AppTheme.accentColor;
      case BedType.icu:
        return AppTheme.errorColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAvailable = available > 0;

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onBook,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Icon(_icon, color: _color, size: 28),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bedType.displayName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 16)),
                    Text(bedType.description,
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(bedType.price,
                            style: TextStyle(
                                fontWeight: FontWeight.w700, color: _color)),
                        const Spacer(),
                        // Bed counters
                        _miniCounter('T', totalBeds, AppTheme.textSecondary),
                        const SizedBox(width: 6),
                        _miniCounter('O', occupied, AppTheme.errorColor),
                        const SizedBox(width: 6),
                        _miniCounter(
                          'V',
                          available,
                          isAvailable
                              ? AppTheme.successColor
                              : AppTheme.errorColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniCounter(String label, int value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Text(
        '$label:$value',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
