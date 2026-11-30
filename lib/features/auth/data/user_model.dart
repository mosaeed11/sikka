import 'package:equatable/equatable.dart';

/// User Profile Model matching Supabase 'profiles' table
class UserModel extends Equatable {
  final String id;
  final String fullName;
  final String? phone;
  final String? email;
  final String role; // 'passenger' | 'captain'
  final String? avatarUrl;
  final double rating;
  final int totalRides;
  final String status; // 'active' | 'suspended' | 'inactive'
  final bool isCaptainVerified; // True only if captain verification is approved
  final String captainStatus; // 'pending' | 'approved' | 'rejected' | 'none'
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.fullName,
    this.phone,
    this.email,
    this.role = 'passenger',
    this.avatarUrl,
    this.rating = 5.0,
    this.totalRides = 0,
    this.status = 'active',
    this.isCaptainVerified = false,
    this.captainStatus = 'pending',
    this.createdAt,
  });

  bool get isCaptain => role == 'captain';
  bool get isPassenger => role == 'passenger';

  factory UserModel.fromMap(Map<String, dynamic> map) {
    final bool verified = map['is_captain_verified'] == true ||
        map['captain_status'] == 'approved';

    return UserModel(
      id: map['id']?.toString() ?? '',
      fullName: map['full_name']?.toString() ?? 'مستخدم سِكّة',
      phone: map['phone']?.toString(),
      email: map['email']?.toString(),
      role: map['role']?.toString() ?? 'passenger',
      avatarUrl: map['avatar_url']?.toString(),
      rating: (map['rating'] as num?)?.toDouble() ?? 5.0,
      totalRides: (map['total_rides'] as num?)?.toInt() ?? 0,
      status: map['status']?.toString() ?? 'active',
      isCaptainVerified: verified,
      captainStatus: map['captain_status']?.toString() ?? (verified ? 'approved' : 'pending'),
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      'role': role,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      'rating': rating,
      'total_rides': totalRides,
      'status': status,
      'is_captain_verified': isCaptainVerified,
      'captain_status': captainStatus,
    };
  }

  UserModel copyWith({
    String? id,
    String? fullName,
    String? phone,
    String? email,
    String? role,
    String? avatarUrl,
    double? rating,
    int? totalRides,
    String? status,
    bool? isCaptainVerified,
    String? captainStatus,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      rating: rating ?? this.rating,
      totalRides: totalRides ?? this.totalRides,
      status: status ?? this.status,
      isCaptainVerified: isCaptainVerified ?? this.isCaptainVerified,
      captainStatus: captainStatus ?? this.captainStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        fullName,
        phone,
        email,
        role,
        avatarUrl,
        rating,
        totalRides,
        status,
        isCaptainVerified,
        captainStatus,
        createdAt,
      ];
}
