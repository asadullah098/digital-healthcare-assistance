import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/hospital_model.dart';
import '../../providers/hospital_provider.dart';
import '../../providers/symptom_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';

/// Displays the AI analysis result:
/// predicted disease, severity, recommended hospitals, and suggested doctors.
class AnalysisResultScreen extends ConsumerWidget {
  const AnalysisResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysisState = ref.watch(symptomAnalysisProvider);
    final result = analysisState.result;

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Analysis Result')),
        body: const Center(child: Text('No analysis data available.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Analysis Result'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'New Analysis',
            onPressed: () {
              ref.read(symptomAnalysisProvider.notifier).reset();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Disease Prediction Card ──
            _buildPredictionCard(context, result.predictedDisease,
                result.description, result.confidenceScore, result.severity),
            const SizedBox(height: AppTheme.spacingMd),

            // ── Symptoms Analyzed ──
            _buildSectionTitle(context, Icons.checklist, 'Symptoms Analyzed'),
            const SizedBox(height: AppTheme.spacingSm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: analysisState.selectedSymptoms
                  .map((s) => Chip(
                        label: Text(s, style: const TextStyle(fontSize: 12)),
                        backgroundColor: AppTheme.surfaceColor,
                      ))
                  .toList(),
            ),
            const SizedBox(height: AppTheme.spacingLg),

            // ── Immediate Actions ──
            if (result.immediateActions.isNotEmpty) ...[
              _buildSectionTitle(
                  context, Icons.health_and_safety, 'Immediate Actions'),
              const SizedBox(height: AppTheme.spacingSm),
              ...result.immediateActions.asMap().entries.map((entry) {
                return _buildActionItem(entry.key + 1, entry.value);
              }),
              const SizedBox(height: AppTheme.spacingLg),
            ],

            // ── Recommended Specializations ──
            if (result.recommendedSpecializations.isNotEmpty) ...[
              _buildSectionTitle(
                  context, Icons.medical_services, 'Recommended Specializations'),
              const SizedBox(height: AppTheme.spacingSm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: result.recommendedSpecializations
                    .map((s) => Chip(
                          label: Text(s),
                          backgroundColor: AppTheme.secondaryColor
                              .withValues(alpha: 0.12),
                          labelStyle: const TextStyle(
                            color: AppTheme.secondaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: AppTheme.spacingLg),
            ],

            // ── Recommended Hospitals ──
            if (result.recommendedHospitals.isNotEmpty) ...[
              _buildSectionTitle(
                  context, Icons.local_hospital, 'Recommended Hospitals'),
              const SizedBox(height: AppTheme.spacingSm),
              ...result.recommendedHospitals.map((hospital) {
                return _buildHospitalCard(context, ref, hospital);
              }),
              const SizedBox(height: AppTheme.spacingLg),
            ],

            // ── Suggested Doctors ──
            if (result.suggestedDoctors.isNotEmpty) ...[
              _buildSectionTitle(context, Icons.person, 'Suggested Doctors'),
              const SizedBox(height: AppTheme.spacingSm),
              ...result.suggestedDoctors.map((doctor) {
                return _buildDoctorCard(context, doctor);
              }),
              const SizedBox(height: AppTheme.spacingLg),
            ],

            // ── Disclaimer ──
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              decoration: BoxDecoration(
                color: AppTheme.warningColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(
                  color: AppTheme.warningColor.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_amber,
                      color: AppTheme.warningColor, size: 20),
                  const SizedBox(width: AppTheme.spacingSm),
                  Expanded(
                    child: Text(
                      result.disclaimer,
                      style: const TextStyle(fontSize: 12, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),

            // ── Action Buttons ──
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: const Text('Book Appointment'),
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        AppConstants.routeBookAppointment,
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppTheme.spacingMd),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.bed),
                    label: const Text('Book Bed'),
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        AppConstants.routeBookBed,
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingXl),
          ],
        ),
      ),
    );
  }

  Widget _buildPredictionCard(BuildContext context, String disease,
      String description, double confidence, String severity) {
    final severityColor = AppTheme.getSeverityColor(severity);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.elevatedShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: const Icon(Icons.biotech, color: Colors.white, size: 28),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              const Expanded(
                child: Text(
                  'Predicted Condition',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Text(
            disease,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Text(
            description,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified, color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'Confidence: ${(confidence * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: severityColor.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  border: Border.all(color: severityColor),
                ),
                child: Text(
                  severity.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
      BuildContext context, IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 22),
        const SizedBox(width: AppTheme.spacingSm),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }

  Widget _buildActionItem(int index, String action) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppTheme.successColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$index',
                  style: const TextStyle(
                    color: AppTheme.successColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spacingMd),
            Expanded(
              child: Text(action, style: const TextStyle(fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a hospital card that navigates to the detail screen on tap.
  /// Converts the lightweight HospitalRecommendation into a full HospitalModel
  /// and sets it in the provider before navigating.
  Widget _buildHospitalCard(
      BuildContext context, WidgetRef ref, dynamic hospital) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        onTap: () {
          // Convert AI recommendation into a full HospitalModel
          // so hospital_detail_screen can display it.
          final hospitalModel = HospitalModel(
            id: 'rec_${hospital.name.hashCode}',
            name: hospital.name,
            address: hospital.address,
            city: hospital.address.split(',').length > 1
                ? hospital.address.split(',').last.trim()
                : '',
            state: '',
            latitude: 0.0,
            longitude: 0.0,
            phoneNumber: hospital.phoneNumber ?? '',
            specializations: [hospital.specialization],
            facilities: ['Emergency', 'OPD', 'Pharmacy', 'Lab'],
            totalBeds: 100,
            availableBeds: 25,
            rating: hospital.rating,
            doctors: [],
          );

          // Set in provider so detail screen can read it
          ref.read(hospitalProvider.notifier).selectHospital(hospitalModel);
          Navigator.pushNamed(context, AppConstants.routeHospitalDetail);
        },
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: const Icon(Icons.local_hospital,
                    color: AppTheme.primaryColor),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hospital.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hospital.address,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 14),
                        const SizedBox(width: 2),
                        Text('${hospital.rating}',
                            style: const TextStyle(fontSize: 12)),
                        if (hospital.phoneNumber != null) ...[
                          const SizedBox(width: 12),
                          Icon(Icons.phone,
                              size: 13, color: Colors.grey[600]),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              hospital.phoneNumber!,
                              style: const TextStyle(fontSize: 11),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDoctorCard(BuildContext context, dynamic doctor) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.secondaryColor.withValues(alpha: 0.12),
          child: const Icon(Icons.person, color: AppTheme.secondaryColor),
        ),
        title: Text(
          doctor.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(doctor.specialization,
                style: const TextStyle(fontSize: 12)),
            Text('${doctor.experienceYears} years exp. • ${doctor.hospital}',
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 14),
            Text('${doctor.rating}',
                style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
