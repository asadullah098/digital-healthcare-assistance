import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/symptom_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';

/// Patient Symptom Entry Screen.
///
/// Allows patients to select from common symptoms, add custom symptoms,
/// and submit them for AI-powered analysis via the Grok API.
class SymptomEntryScreen extends ConsumerStatefulWidget {
  const SymptomEntryScreen({super.key});

  @override
  ConsumerState<SymptomEntryScreen> createState() => _SymptomEntryScreenState();
}

class _SymptomEntryScreenState extends ConsumerState<SymptomEntryScreen>
    with SingleTickerProviderStateMixin {
  final _customSymptomController = TextEditingController();
  final _locationController = TextEditingController();
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    // Reset analysis state when entering the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(symptomAnalysisProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _customSymptomController.dispose();
    _locationController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _addCustomSymptom() {
    final text = _customSymptomController.text.trim();
    if (text.isNotEmpty) {
      ref.read(symptomAnalysisProvider.notifier).addCustomSymptom(text);
      _customSymptomController.clear();
    }
  }

  Future<void> _analyzeSymptoms() async {
    // Set location if provided.
    final location = _locationController.text.trim();
    if (location.isNotEmpty) {
      ref.read(symptomAnalysisProvider.notifier).setLocation(location);
    }

    await ref.read(symptomAnalysisProvider.notifier).analyzeSymptoms();

    // Navigate to results if analysis succeeded.
    if (mounted) {
      final state = ref.read(symptomAnalysisProvider);
      if (state.result != null) {
        Navigator.pushNamed(context, AppConstants.routeAnalysisResult);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final analysisState = ref.watch(symptomAnalysisProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Symptom Analysis'),
        elevation: 0,
      ),
      body: FadeTransition(
        opacity: _animController,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Instructions Card ──
              _buildInstructionCard(context),
              const SizedBox(height: AppTheme.spacingLg),

              // ── Selected Symptoms ──
              if (analysisState.selectedSymptoms.isNotEmpty) ...[
                Text(
                  'Selected Symptoms (${analysisState.selectedSymptoms.length})',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppTheme.spacingSm),
                _buildSelectedSymptoms(analysisState.selectedSymptoms),
                const SizedBox(height: AppTheme.spacingLg),
              ],

              // ── Common Symptoms Grid ──
              Text(
                'Common Symptoms',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppTheme.spacingXs),
              Text(
                'Tap to select your symptoms',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppTheme.spacingMd),
              _buildSymptomChips(analysisState.selectedSymptoms),
              const SizedBox(height: AppTheme.spacingLg),

              // ── Custom Symptom Input ──
              Text(
                'Add Custom Symptom',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppTheme.spacingSm),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _customSymptomController,
                      decoration: const InputDecoration(
                        hintText: 'e.g., tingling in fingers',
                        prefixIcon: Icon(Icons.add_circle_outline),
                      ),
                      onFieldSubmitted: (_) => _addCustomSymptom(),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingSm),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryColor,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add, color: Colors.white),
                      onPressed: _addCustomSymptom,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingLg),

              // ── Location Input ──
              Text(
                'Your Location (Optional)',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppTheme.spacingSm),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  hintText: 'e.g., Chennai, New Delhi',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: AppTheme.spacingLg),

              // ── Error Message ──
              if (analysisState.errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppTheme.spacingMd),
                  margin:
                      const EdgeInsets.only(bottom: AppTheme.spacingMd),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor.withValues(alpha: 0.1),
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(
                      color: AppTheme.errorColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppTheme.errorColor, size: 20),
                      const SizedBox(width: AppTheme.spacingSm),
                      Expanded(
                        child: Text(
                          analysisState.errorMessage!,
                          style: const TextStyle(
                            color: AppTheme.errorColor,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // ── Analyze Button ──
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: analysisState.isAnalyzing ||
                          analysisState.selectedSymptoms.isEmpty
                      ? null
                      : _analyzeSymptoms,
                  icon: analysisState.isAnalyzing
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.psychology),
                  label: Text(
                    analysisState.isAnalyzing
                        ? 'Analyzing with AI...'
                        : 'Analyze Symptoms',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    disabledBackgroundColor: Colors.grey.shade400,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingMd),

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
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline,
                        color: AppTheme.warningColor, size: 20),
                    SizedBox(width: AppTheme.spacingSm),
                    Expanded(
                      child: Text(
                        'This AI analysis is for informational purposes only and does not '
                        'constitute medical advice. Always consult a qualified healthcare '
                        'professional for accurate diagnosis and treatment.',
                        style: TextStyle(fontSize: 12, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacingXl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: const Icon(
                  Icons.psychology,
                  color: AppTheme.primaryColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI-Powered Analysis',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Powered by Grok AI',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          const Text(
            '1. Select or type your symptoms below\n'
            '2. Optionally add your location for nearby hospitals\n'
            '3. Tap "Analyze Symptoms" to get AI predictions',
            style: TextStyle(fontSize: 13, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedSymptoms(List<String> symptoms) {
    return Wrap(
      spacing: AppTheme.spacingSm,
      runSpacing: AppTheme.spacingSm,
      children: symptoms.map((symptom) {
        return Chip(
          label: Text(
            symptom,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
          backgroundColor: AppTheme.primaryColor,
          deleteIcon: const Icon(Icons.close, size: 18, color: Colors.white),
          onDeleted: () {
            ref.read(symptomAnalysisProvider.notifier).removeSymptom(symptom);
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSymptomChips(List<String> selectedSymptoms) {
    return Wrap(
      spacing: AppTheme.spacingSm,
      runSpacing: AppTheme.spacingSm,
      children: AppConstants.commonSymptoms.map((symptom) {
        final isSelected = selectedSymptoms.contains(symptom);
        return FilterChip(
          label: Text(symptom),
          selected: isSelected,
          onSelected: (_) {
            ref
                .read(symptomAnalysisProvider.notifier)
                .toggleSymptom(symptom);
          },
          selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
          checkmarkColor: AppTheme.primaryColor,
          labelStyle: TextStyle(
            color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 13,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            side: BorderSide(
              color:
                  isSelected ? AppTheme.primaryColor : Colors.grey.shade300,
            ),
          ),
        );
      }).toList(),
    );
  }
}
