import 'package:equatable/equatable.dart';

/// Captain Vehicle & Verification Application Model
class VehicleModel extends Equatable {
  final String id;
  final String captainId;
  final String vehicleModel;
  final String licensePlate;
  final String? vehicleColor;
  final int seatsCapacity;
  final bool hasAc;
  final bool smokingAllowed;
  final String? nationalIdFront;
  final String? nationalIdBack;
  final String? driverLicenseFront;
  final String? driverLicenseBack;
  final String? vehicleLicenseFront;
  final String? vehicleLicenseBack;
  final String status; // 'pending' | 'approved' | 'rejected' | 'more_info'
  final DateTime? createdAt;

  const VehicleModel({
    required this.id,
    required this.captainId,
    required this.vehicleModel,
    required this.licensePlate,
    this.vehicleColor,
    this.seatsCapacity = 4,
    this.hasAc = true,
    this.smokingAllowed = false,
    this.nationalIdFront,
    this.nationalIdBack,
    this.driverLicenseFront,
    this.driverLicenseBack,
    this.vehicleLicenseFront,
    this.vehicleLicenseBack,
    this.status = 'pending',
    this.createdAt,
  });

  bool get isApproved => status == 'approved';

  factory VehicleModel.fromMap(Map<String, dynamic> map) {
    return VehicleModel(
      id: map['id']?.toString() ?? '',
      captainId: map['captain_id']?.toString() ?? '',
      vehicleModel: map['vehicle_model']?.toString() ?? '',
      licensePlate: map['license_plate']?.toString() ?? '',
      vehicleColor: map['vehicle_color']?.toString(),
      seatsCapacity: (map['seats_capacity'] as num?)?.toInt() ?? 4,
      hasAc: map['has_ac'] != false,
      smokingAllowed: map['smoking_allowed'] == true,
      nationalIdFront: map['national_id_front']?.toString(),
      nationalIdBack: map['national_id_back']?.toString(),
      driverLicenseFront: map['driver_license_front']?.toString(),
      driverLicenseBack: map['driver_license_back']?.toString(),
      vehicleLicenseFront: map['vehicle_license_front']?.toString(),
      vehicleLicenseBack: map['vehicle_license_back']?.toString(),
      status: map['status']?.toString() ?? 'pending',
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'captain_id': captainId,
      'vehicle_model': vehicleModel,
      'license_plate': licensePlate,
      if (vehicleColor != null) 'vehicle_color': vehicleColor,
      'seats_capacity': seatsCapacity,
      'has_ac': hasAc,
      'smoking_allowed': smokingAllowed,
      if (nationalIdFront != null) 'national_id_front': nationalIdFront,
      if (nationalIdBack != null) 'national_id_back': nationalIdBack,
      if (driverLicenseFront != null) 'driver_license_front': driverLicenseFront,
      if (driverLicenseBack != null) 'driver_license_back': driverLicenseBack,
      if (vehicleLicenseFront != null) 'vehicle_license_front': vehicleLicenseFront,
      if (vehicleLicenseBack != null) 'vehicle_license_back': vehicleLicenseBack,
      'status': status,
    };
  }

  VehicleModel copyWith({
    String? id,
    String? captainId,
    String? vehicleModel,
    String? licensePlate,
    String? vehicleColor,
    int? seatsCapacity,
    bool? hasAc,
    bool? smokingAllowed,
    String? status,
  }) {
    return VehicleModel(
      id: id ?? this.id,
      captainId: captainId ?? this.captainId,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      licensePlate: licensePlate ?? this.licensePlate,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      seatsCapacity: seatsCapacity ?? this.seatsCapacity,
      hasAc: hasAc ?? this.hasAc,
      smokingAllowed: smokingAllowed ?? this.smokingAllowed,
      nationalIdFront: nationalIdFront,
      nationalIdBack: nationalIdBack,
      driverLicenseFront: driverLicenseFront,
      driverLicenseBack: driverLicenseBack,
      vehicleLicenseFront: vehicleLicenseFront,
      vehicleLicenseBack: vehicleLicenseBack,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        captainId,
        vehicleModel,
        licensePlate,
        vehicleColor,
        seatsCapacity,
        hasAc,
        smokingAllowed,
        status,
        createdAt,
      ];
}
