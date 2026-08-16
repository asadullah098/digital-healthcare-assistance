import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

/// Screen for hospital staff to update bed availability in real time.
class UpdateBedsScreen extends StatefulWidget {
  const UpdateBedsScreen({super.key});

  @override
  State<UpdateBedsScreen> createState() => _UpdateBedsScreenState();
}

class _UpdateBedsScreenState extends State<UpdateBedsScreen> {
  int _generalBeds = 12;
  int _semiPrivateBeds = 5;
  int _privateBeds = 2;
  int _icuBeds = 3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Update Bed Availability')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              decoration: BoxDecoration(
                gradient: AppTheme.cardGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: AppTheme.primaryColor),
                  SizedBox(width: AppTheme.spacingSm),
                  Expanded(
                    child: Text(
                      'Adjust the bed counts below to reflect current availability. '
                      'Changes are saved in real-time.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),

            _buildBedCounter('General Ward', _generalBeds, Colors.teal,
                (v) => setState(() => _generalBeds = v)),
            _buildBedCounter('Semi-Private', _semiPrivateBeds,
                AppTheme.primaryColor,
                (v) => setState(() => _semiPrivateBeds = v)),
            _buildBedCounter('Private Room', _privateBeds,
                AppTheme.accentColor,
                (v) => setState(() => _privateBeds = v)),
            _buildBedCounter('ICU', _icuBeds, AppTheme.errorColor,
                (v) => setState(() => _icuBeds = v)),

            const SizedBox(height: AppTheme.spacingLg),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Save Changes'),
                onPressed: () {
                  // TODO: Call hospitalService.updateBedAvailability()
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Bed availability updated successfully!'),
                      backgroundColor: AppTheme.successColor,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBedCounter(
      String label, int count, Color color, ValueChanged<int> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingMd),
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
            child: Icon(Icons.bed, color: color),
          ),
          const SizedBox(width: AppTheme.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 16)),
                Text('Available beds',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
          ),
          // Counter Controls
          Row(
            children: [
              IconButton(
                icon: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(4),
                  child: const Icon(Icons.remove, size: 18),
                ),
                onPressed: count > 0 ? () => onChanged(count - 1) : null,
              ),
              SizedBox(
                width: 40,
                child: Text(
                  '$count',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w700, color: color),
                ),
              ),
              IconButton(
                icon: Container(
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.add, size: 18, color: color),
                ),
                onPressed: () => onChanged(count + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
