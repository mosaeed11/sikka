import 'package:equatable/equatable.dart';
import '../../auth/data/user_model.dart';
import '../../captain/data/vehicle_model.dart';

class ProfileState extends Equatable {
  final UserModel user;
  final VehicleModel? vehicle;
  final bool isCaptainMode;
  final int commitmentRate;
  final int cancellationsCount;
  final bool isVerified;
  final bool isLoading;
  final String? message;

  const ProfileState({
    required this.user,
    this.vehicle,
    this.isCaptainMode = false,
    this.commitmentRate = 100,
    this.cancellationsCount = 0,
    this.isVerified = false,
    this.isLoading = false,
    this.message,
  });

  ProfileState copyWith({
    UserModel? user,
    VehicleModel? vehicle,
    bool? isCaptainMode,
    int? commitmentRate,
    int? cancellationsCount,
    bool? isVerified,
    bool? isLoading,
    String? message,
  }) {
    return ProfileState(
      user: user ?? this.user,
      vehicle: vehicle ?? this.vehicle,
      isCaptainMode: isCaptainMode ?? this.isCaptainMode,
      commitmentRate: commitmentRate ?? this.commitmentRate,
      cancellationsCount: cancellationsCount ?? this.cancellationsCount,
      isVerified: isVerified ?? this.isVerified,
      isLoading: isLoading ?? this.isLoading,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
        user,
        vehicle,
        isCaptainMode,
        commitmentRate,
        cancellationsCount,
        isVerified,
        isLoading,
        message,
      ];
}
