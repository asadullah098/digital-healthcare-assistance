import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

/// Screen for hospital staff to update general hospital information.
class UpdateHospitalInfoScreen extends StatefulWidget {
  const UpdateHospitalInfoScreen({super.key});

  @override
  State<UpdateHospitalInfoScreen> createState() =>
      _UpdateHospitalInfoScreenState();
}

class _UpdateHospitalInfoScreenState extends State<UpdateHospitalInfoScreen> {
  final _nameController = TextEditingController(text: 'Apollo Multispecialty Hospital');
  final _addressController = TextEditingController(text: '21, Greams Lane');
  final _phoneController = TextEditingController(text: '+91-44-2829-3333');

  final List<String> _facilities = [
    'ICU', 'Emergency', 'Pharmacy', 'Lab', 'Radiology', 'Blood Bank'
  ];
  final _newFacilityController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _newFacilityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Update Hospital Info')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Basic Info ──
            Text('Basic Information',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppTheme.spacingMd),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Hospital Name',
                prefixIcon: Icon(Icons.local_hospital),
              ),
            ),
            const SizedBox(height: AppTheme.spacingMd),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Address',
                prefixIcon: Icon(Icons.location_on),
              ),
            ),
            const SizedBox(height: AppTheme.spacingMd),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),

            // ── Facilities ──
            Text('Facilities',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppTheme.spacingSm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _facilities.map((f) {
                return Chip(
                  label: Text(f),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () {
                    setState(() => _facilities.remove(f));
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppTheme.spacingSm),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _newFacilityController,
                    decoration: const InputDecoration(
                      hintText: 'Add new facility...',
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacingSm),
                ElevatedButton(
                  onPressed: () {
                    final text = _newFacilityController.text.trim();
                    if (text.isNotEmpty) {
                      setState(() => _facilities.add(text));
                      _newFacilityController.clear();
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingXl),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Save Changes'),
                onPressed: () {
                  // TODO: Call hospitalService.updateHospitalInfo()
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Hospital information updated!'),
                      backgroundColor: AppTheme.successColor,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),
          ],
        ),
      ),
    );
  }
}
