import 'package:equatable/equatable.dart';

/// Ride Request / Booking Model matching Supabase 'ride_requests' table
class RequestModel extends Equatable {
  final String id;
  final String rideId;
  final String passengerId;
  final String passengerName;
  final double passengerRating;
  final int seatsCount;
  final double totalFare;
  final String paymentMethod; // 'cash' | 'wallet'
  final String status; // 'pending' | 'accepted' | 'rejected' | 'expired' | 'cancelled'
  final DateTime? expiresAt;
  final DateTime? createdAt;

  const RequestModel({
    required this.id,
    required this.rideId,
    required this.passengerId,
    this.passengerName = 'راكب سِكّة',
    this.passengerRating = 4.85,
    this.seatsCount = 1,
    required this.totalFare,
    this.paymentMethod = 'cash',
    this.status = 'pending',
    this.expiresAt,
    this.createdAt,
  });

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';
  bool get isExpired => status == 'expired';

  factory RequestModel.fromMap(Map<String, dynamic> map) {
    final passengerData = map['profiles'] as Map<String, dynamic>?;

    return RequestModel(
      id: map['id']?.toString() ?? '',
      rideId: map['ride_id']?.toString() ?? '',
      passengerId: map['passenger_id']?.toString() ?? '',
      passengerName: passengerData?['full_name']?.toString() ??
          map['passenger_name']?.toString() ??
          'راكب سِكّة',
      passengerRating: (passengerData?['rating'] as num?)?.toDouble() ??
          (map['passenger_rating'] as num?)?.toDouble() ??
          4.85,
      seatsCount: (map['seats_count'] as num?)?.toInt() ?? 1,
      totalFare: (map['total_fare'] as num?)?.toDouble() ?? 45.0,
      paymentMethod: map['payment_method']?.toString() ?? 'cash',
      status: map['status']?.toString() ?? 'pending',
      expiresAt: map['expires_at'] != null
          ? DateTime.tryParse(map['expires_at'].toString())
          : null,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ride_id': rideId,
      'passenger_id': passengerId,
      'seats_count': seatsCount,
      'total_fare': totalFare,
      'payment_method': paymentMethod,
      'status': status,
      if (expiresAt != null) 'expires_at': expiresAt!.toIso8601String(),
    };
  }

  RequestModel copyWith({
    String? id,
    String? rideId,
    String? passengerId,
    String? passengerName,
    double? passengerRating,
    int? seatsCount,
    double? totalFare,
    String? paymentMethod,
    String? status,
    DateTime? expiresAt,
    DateTime? createdAt,
  }) {
    return RequestModel(
      id: id ?? this.id,
      rideId: rideId ?? this.rideId,
      passengerId: passengerId ?? this.passengerId,
      passengerName: passengerName ?? this.passengerName,
      passengerRating: passengerRating ?? this.passengerRating,
      seatsCount: seatsCount ?? this.seatsCount,
      totalFare: totalFare ?? this.totalFare,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        rideId,
        passengerId,
        passengerName,
        passengerRating,
        seatsCount,
        totalFare,
        paymentMethod,
        status,
        expiresAt,
        createdAt,
      ];
}
