import 'package:equatable/equatable.dart';
import '../data/vehicle_model.dart';

class VehicleState extends Equatable {
  final VehicleModel vehicle;
  final String manufacturer;
  final String modelName;
  final String year;
  final String color;
  final String plateLetters;
  final String plateNumbers;
  final int capacity;
  final bool hasAc;
  final bool isSmokingAllowed;
  final bool isInspected;
  final String inspectionExpiry;
  final bool isLoading;
  final String? message;

  const VehicleState({
    required this.vehicle,
    this.manufacturer = '',
    this.modelName = '',
    this.year = '',
    this.color = '',
    this.plateLetters = '',
    this.plateNumbers = '',
    this.capacity = 4,
    this.hasAc = true,
    this.isSmokingAllowed = false,
    this.isInspected = false,
    this.inspectionExpiry = '',
    this.isLoading = false,
    this.message,
  });

  VehicleState copyWith({
    VehicleModel? vehicle,
    String? manufacturer,
    String? modelName,
    String? year,
    String? color,
    String? plateLetters,
    String? plateNumbers,
    int? capacity,
    bool? hasAc,
    bool? isSmokingAllowed,
    bool? isInspected,
    String? inspectionExpiry,
    bool? isLoading,
    String? message,
  }) {
    return VehicleState(
      vehicle: vehicle ?? this.vehicle,
      manufacturer: manufacturer ?? this.manufacturer,
      modelName: modelName ?? this.modelName,
      year: year ?? this.year,
      color: color ?? this.color,
      plateLetters: plateLetters ?? this.plateLetters,
      plateNumbers: plateNumbers ?? this.plateNumbers,
      capacity: capacity ?? this.capacity,
      hasAc: hasAc ?? this.hasAc,
      isSmokingAllowed: isSmokingAllowed ?? this.isSmokingAllowed,
      isInspected: isInspected ?? this.isInspected,
      inspectionExpiry: inspectionExpiry ?? this.inspectionExpiry,
      isLoading: isLoading ?? this.isLoading,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
        vehicle,
        manufacturer,
        modelName,
        year,
        color,
        plateLetters,
        plateNumbers,
        capacity,
        hasAc,
        isSmokingAllowed,
        isInspected,
        inspectionExpiry,
        isLoading,
        message,
      ];
}
