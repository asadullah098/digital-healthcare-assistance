import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/hospital_model.dart';
import '../services/hospital_service.dart';
import '../services/grok_api_service.dart';
import '../utils/constants.dart';

// ─── Grok Service Provider (shared) ──────────────────────────────────────────
final grokServiceProvider = Provider<GrokApiService>((ref) {
  return GrokApiService(
    apiKey: AppConstants.grokApiKey,
    baseUrl: AppConstants.grokBaseUrl,
    model: AppConstants.grokModel,
  );
});

// ─── Hospital Service Provider ───────────────────────────────────────────────
final hospitalServiceProvider = Provider<HospitalService>((ref) {
  final grokService = ref.watch(grokServiceProvider);
  return HospitalService(grokService: grokService);
});

// ─── Hospital List State ─────────────────────────────────────────────────────
class HospitalListState {
  final List<HospitalModel> hospitals;
  final bool isLoading;
  final String? errorMessage;
  final HospitalModel? selectedHospital;

  const HospitalListState({
    this.hospitals = const [],
    this.isLoading = false,
    this.errorMessage,
    this.selectedHospital,
  });

  HospitalListState copyWith({
    List<HospitalModel>? hospitals,
    bool? isLoading,
    String? errorMessage,
    HospitalModel? selectedHospital,
  }) {
    return HospitalListState(
      hospitals: hospitals ?? this.hospitals,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      selectedHospital: selectedHospital ?? this.selectedHospital,
    );
  }
}

// ─── Hospital Notifier ───────────────────────────────────────────────────────
class HospitalNotifier extends Notifier<HospitalListState> {
  @override
  HospitalListState build() {
    return const HospitalListState();
  }

  HospitalService get _hospitalService => ref.read(hospitalServiceProvider);

  /// Searches REAL hospitals by location using Grok AI.
  Future<void> searchByLocation(String location) async {
    if (location.trim().isEmpty) return;

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final hospitals =
          await _hospitalService.fetchHospitalsByLocation(location);
      state = state.copyWith(hospitals: hospitals, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Searches REAL hospitals by specialization/disease using Grok AI.
  Future<void> searchBySpecialization(String specialization) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final hospitals =
          await _hospitalService.fetchHospitalsBySpecialization(specialization);
      state = state.copyWith(hospitals: hospitals, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Selects a hospital for detailed viewing.
  void selectHospital(HospitalModel hospital) {
    state = state.copyWith(selectedHospital: hospital);
  }

  /// Updates bed availability (hospital staff action).
  Future<bool> updateBedAvailability(String hospitalId, int beds) async {
    try {
      return await _hospitalService.updateBedAvailability(
        hospitalId: hospitalId,
        availableBeds: beds,
      );
    } catch (_) {
      return false;
    }
  }

  /// Clears the current hospital list and selection.
  void clear() {
    state = const HospitalListState();
  }
}

// ─── Provider ────────────────────────────────────────────────────────────────
final hospitalProvider =
    NotifierProvider<HospitalNotifier, HospitalListState>(
  HospitalNotifier.new,
);
