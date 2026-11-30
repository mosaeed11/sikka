import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/vehicle_model.dart';
import 'vehicle_state.dart';

class VehicleCubit extends Cubit<VehicleState> {
  VehicleCubit({VehicleModel? initialVehicle})
      : super(
          VehicleState(
            vehicle: initialVehicle ??
                const VehicleModel(
                  id: 'veh_01',
                  captainId: 'captain_01',
                  vehicleModel: 'تويوتا كورولا',
                  licensePlate: 'س ق ل ٧٤٢',
                  vehicleColor: 'فضي ميتاليك',
                  seatsCapacity: 4,
                  hasAc: true,
                  smokingAllowed: false,
                  status: 'approved',
                ),
          ),
        );

  void updateAc(bool hasAc) {
    emit(state.copyWith(hasAc: hasAc));
  }

  void updateSmoking(bool allowed) {
    emit(state.copyWith(isSmokingAllowed: allowed));
  }

  void updateVehicleDetails({
    required String manufacturer,
    required String modelName,
    required String color,
    required String plateLetters,
    required String plateNumbers,
  }) {
    emit(state.copyWith(
      manufacturer: manufacturer,
      modelName: modelName,
      color: color,
      plateLetters: plateLetters,
      plateNumbers: plateNumbers,
      message: 'تم حفظ بيانات المركبة بنجاح ✓',
    ));
  }
}
