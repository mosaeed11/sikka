import 'package:equatable/equatable.dart';

/// Financial Transaction & Commission Model matching Supabase 'transactions' table
class PaymentModel extends Equatable {
  final String id;
  final String? rideId;
  final String userId;
  final double amount;
  final double platformFee;
  final double netAmount;
  final String type; // 'ride_collection' | 'platform_commission' | 'settlement' | 'wallet_topup'
  final String status; // 'completed' | 'pending' | 'failed'
  final String? referenceNumber;
  final DateTime? createdAt;

  const PaymentModel({
    required this.id,
    this.rideId,
    required this.userId,
    required this.amount,
    required this.platformFee,
    required this.netAmount,
    required this.type,
    this.status = 'completed',
    this.referenceNumber,
    this.createdAt,
  });

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      id: map['id']?.toString() ?? '',
      rideId: map['ride_id']?.toString(),
      userId: map['user_id']?.toString() ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      platformFee: (map['platform_fee'] as num?)?.toDouble() ?? 0.0,
      netAmount: (map['net_amount'] as num?)?.toDouble() ?? 0.0,
      type: map['type']?.toString() ?? 'ride_collection',
      status: map['status']?.toString() ?? 'completed',
      referenceNumber: map['reference_number']?.toString(),
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (rideId != null) 'ride_id': rideId,
      'user_id': userId,
      'amount': amount,
      'platform_fee': platformFee,
      'net_amount': netAmount,
      'type': type,
      'status': status,
      if (referenceNumber != null) 'reference_number': referenceNumber,
    };
  }

  @override
  List<Object?> get props => [
        id,
        rideId,
        userId,
        amount,
        platformFee,
        netAmount,
        type,
        status,
        referenceNumber,
        createdAt,
      ];
}
