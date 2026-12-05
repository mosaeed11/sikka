import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/logic/auth_cubit.dart';
import '../data/captain_repo.dart';
import '../data/vehicle_model.dart';
import 'vehicle_state.dart';

class VehicleCubit extends Cubit<VehicleState> {
  final CaptainRepo _captainRepo;

  VehicleCubit({CaptainRepo? captainRepo, VehicleModel? initialVehicle})
      : _captainRepo = captainRepo ?? CaptainRepo(),
        super(
          _stateFromVehicle(
            initialVehicle ??
                const VehicleModel(
                  id: '',
                  captainId: '',
                  vehicleModel: '',
                  licensePlate: '',
                ),
          ),
        ) {
    if (initialVehicle == null) {
      loadVehicle();
    }
  }

  static VehicleState _stateFromVehicle(VehicleModel v) {
    final modelParts = v.vehicleModel.trim().split(' ');
    final manufacturer = modelParts.isNotEmpty ? modelParts.first : '';
    final modelName = modelParts.length > 1 ? modelParts.sublist(1).join(' ') : '';

    final plateParts = v.licensePlate.trim().split(RegExp(r'\s+'));
    final plateLetters = plateParts.where((p) => !RegExp(r'^[0-9٠-٩]+$').hasMatch(p)).join(' ');
    final plateNumbers = plateParts.where((p) => RegExp(r'^[0-9٠-٩]+$').hasMatch(p)).join(' ');

    return VehicleState(
      vehicle: v,
      manufacturer: manufacturer,
      modelName: modelName,
      color: v.vehicleColor ?? '',
      plateLetters: plateLetters,
      plateNumbers: plateNumbers,
      capacity: v.seatsCapacity,
      hasAc: v.hasAc,
      isSmokingAllowed: v.smokingAllowed,
      isInspected: v.isApproved,
      inspectionExpiry: v.isApproved ? 'ساري ومعتمد' : 'قيد المراجعة',
    );
  }

  String get _captainId {
    final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
    return user?.id ?? SupabaseConfig.currentUserId ?? '';
  }

  /// Load captain vehicle details from Supabase
  Future<void> loadVehicle() async {
    final cid = _captainId;
    if (cid.isEmpty) return;

    emit(state.copyWith(isLoading: true));
    try {
      final vehicle = await _captainRepo.getMyVehicle(cid);
      if (isClosed) return;
      if (vehicle != null) {
        emit(_stateFromVehicle(vehicle));
      } else {
        emit(state.copyWith(isLoading: false));
      }
    } catch (_) {
      if (!isClosed) emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> updateAc(bool hasAc) async {
    final updated = state.vehicle.copyWith(hasAc: hasAc);
    emit(state.copyWith(hasAc: hasAc, vehicle: updated));
    if (updated.captainId.isNotEmpty) {
      await _captainRepo.submitApplication(updated);
    }
  }

  Future<void> updateSmoking(bool allowed) async {
    final updated = state.vehicle.copyWith(smokingAllowed: allowed);
    emit(state.copyWith(isSmokingAllowed: allowed, vehicle: updated));
    if (updated.captainId.isNotEmpty) {
      await _captainRepo.submitApplication(updated);
    }
  }

  Future<void> updateVehicleDetails({
    required String manufacturer,
    required String modelName,
    required String color,
    required String plateLetters,
    required String plateNumbers,
  }) async {
    final fullModel = '$manufacturer $modelName'.trim();
    final fullPlate = '$plateLetters $plateNumbers'.trim();
    final cid = state.vehicle.captainId.isNotEmpty ? state.vehicle.captainId : _captainId;

    final updated = state.vehicle.copyWith(
      captainId: cid,
      vehicleModel: fullModel,
      vehicleColor: color,
      licensePlate: fullPlate,
    );

    emit(state.copyWith(
      vehicle: updated,
      manufacturer: manufacturer,
      modelName: modelName,
      color: color,
      plateLetters: plateLetters,
      plateNumbers: plateNumbers,
      message: 'تم حفظ بيانات المركبة بنجاح ✓',
    ));

    if (cid.isNotEmpty) {
      await _captainRepo.submitApplication(updated);
    }
  }
}
