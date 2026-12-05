import 'package:equatable/equatable.dart';

/// Ride model representing a carpool route in Sikka matching Supabase 'rides' table
class RideModel extends Equatable {
  final String id;
  final String captainId;
  final String captainName;
  final String? captainAvatar;
  final double captainRating;
  final String carModel;
  final String carColor;
  final String carPlate;
  final String pickupTitle;
  final double pickupLat;
  final double pickupLng;
  final String dropoffTitle;
  final double dropoffLat;
  final double dropoffLng;
  final DateTime departureTime;
  final bool isScheduled;
  final int totalSeats;
  final int availableSeats;
  final double seatPrice;
  final bool acceptCash;
  final bool acceptWallet;
  final String? notes;
  final String status; // 'scheduled' | 'ongoing' | 'completed' | 'cancelled'
  final DateTime? createdAt;

  const RideModel({
    this.id = '',
    required this.captainId,
    this.captainName = 'كابتن سِكّة',
    this.captainAvatar,
    this.captainRating = 4.85,
    this.carModel = '',
    this.carColor = '',
    this.carPlate = '',
    required this.pickupTitle,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropoffTitle,
    required this.dropoffLat,
    required this.dropoffLng,
    required this.departureTime,
    this.isScheduled = true,
    this.totalSeats = 3,
    this.availableSeats = 3,
    required this.seatPrice,
    this.acceptCash = true,
    this.acceptWallet = true,
    this.notes,
    this.status = 'scheduled',
    this.createdAt,
  });

  bool get isFull => availableSeats <= 0;

  factory RideModel.fromMap(Map<String, dynamic> map) {
    // If profiles join is present
    final captainData = map['profiles'] as Map<String, dynamic>?;
    final vehicleData = map['captain_vehicles'] as Map<String, dynamic>?;

    return RideModel(
      id: map['id']?.toString() ?? '',
      captainId: map['captain_id']?.toString() ?? '',
      captainName: captainData?['full_name']?.toString() ??
          map['captain_name']?.toString() ??
          'كابتن سِكّة',
      captainAvatar: captainData?['avatar_url']?.toString() ??
          map['captain_avatar']?.toString(),
      captainRating: (captainData?['rating'] as num?)?.toDouble() ??
          (map['captain_rating'] as num?)?.toDouble() ??
          4.85,
      carModel: vehicleData?['vehicle_model']?.toString() ??
          map['car_model']?.toString() ??
          '',
      carColor: vehicleData?['vehicle_color']?.toString() ??
          map['car_color']?.toString() ??
          '',
      carPlate: vehicleData?['license_plate']?.toString() ??
          map['car_plate']?.toString() ??
          '',
      pickupTitle: map['pickup_title']?.toString() ?? 'نقطة الانطلاق',
      pickupLat: (map['pickup_lat'] as num?)?.toDouble() ?? 29.9600,
      pickupLng: (map['pickup_lng'] as num?)?.toDouble() ?? 31.2580,
      dropoffTitle: map['dropoff_title']?.toString() ?? 'نقطة الوصول',
      dropoffLat: (map['dropoff_lat'] as num?)?.toDouble() ?? 30.0150,
      dropoffLng: (map['dropoff_lng'] as num?)?.toDouble() ?? 31.4250,
      departureTime: map['departure_time'] != null
          ? DateTime.tryParse(map['departure_time'].toString()) ?? DateTime.now()
          : DateTime.now(),
      isScheduled: map['is_scheduled'] == true || map['is_scheduled'] == null,
      totalSeats: (map['total_seats'] as num?)?.toInt() ?? 3,
      availableSeats: (map['available_seats'] as num?)?.toInt() ?? 3,
      seatPrice: (map['seat_price'] as num?)?.toDouble() ?? 45.0,
      acceptCash: map['accept_cash'] != false,
      acceptWallet: map['accept_wallet'] != false,
      notes: map['notes']?.toString(),
      status: map['status']?.toString() ?? 'scheduled',
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'captain_id': captainId,
      'pickup_title': pickupTitle,
      'pickup_lat': pickupLat,
      'pickup_lng': pickupLng,
      'dropoff_title': dropoffTitle,
      'dropoff_lat': dropoffLat,
      'dropoff_lng': dropoffLng,
      'departure_time': departureTime.toIso8601String(),
      'is_scheduled': isScheduled,
      'total_seats': totalSeats,
      'available_seats': availableSeats,
      'seat_price': seatPrice,
      'accept_cash': acceptCash,
      'accept_wallet': acceptWallet,
      if (notes != null) 'notes': notes,
      'status': status,
    };
  }

  RideModel copyWith({
    String? id,
    String? captainId,
    String? captainName,
    String? captainAvatar,
    double? captainRating,
    String? carModel,
    String? carColor,
    String? carPlate,
    String? pickupTitle,
    double? pickupLat,
    double? pickupLng,
    String? dropoffTitle,
    double? dropoffLat,
    double? dropoffLng,
    DateTime? departureTime,
    bool? isScheduled,
    int? totalSeats,
    int? availableSeats,
    double? seatPrice,
    bool? acceptCash,
    bool? acceptWallet,
    String? notes,
    String? status,
    DateTime? createdAt,
  }) {
    return RideModel(
      id: id ?? this.id,
      captainId: captainId ?? this.captainId,
      captainName: captainName ?? this.captainName,
      captainAvatar: captainAvatar ?? this.captainAvatar,
      captainRating: captainRating ?? this.captainRating,
      carModel: carModel ?? this.carModel,
      carColor: carColor ?? this.carColor,
      carPlate: carPlate ?? this.carPlate,
      pickupTitle: pickupTitle ?? this.pickupTitle,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      dropoffTitle: dropoffTitle ?? this.dropoffTitle,
      dropoffLat: dropoffLat ?? this.dropoffLat,
      dropoffLng: dropoffLng ?? this.dropoffLng,
      departureTime: departureTime ?? this.departureTime,
      isScheduled: isScheduled ?? this.isScheduled,
      totalSeats: totalSeats ?? this.totalSeats,
      availableSeats: availableSeats ?? this.availableSeats,
      seatPrice: seatPrice ?? this.seatPrice,
      acceptCash: acceptCash ?? this.acceptCash,
      acceptWallet: acceptWallet ?? this.acceptWallet,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        captainId,
        captainName,
        captainAvatar,
        captainRating,
        carModel,
        carColor,
        carPlate,
        pickupTitle,
        pickupLat,
        pickupLng,
        dropoffTitle,
        dropoffLat,
        dropoffLng,
        departureTime,
        isScheduled,
        totalSeats,
        availableSeats,
        seatPrice,
        acceptCash,
        acceptWallet,
        notes,
        status,
        createdAt,
      ];
}
