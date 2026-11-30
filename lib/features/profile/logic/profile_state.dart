import 'package:equatable/equatable.dart';
import '../../auth/data/user_model.dart';

class ProfileState extends Equatable {
  final UserModel user;
  final bool isCaptainMode;
  final int commitmentRate;
  final int cancellationsCount;
  final bool isVerified;
  final bool isLoading;
  final String? message;

  const ProfileState({
    required this.user,
    this.isCaptainMode = false,
    this.commitmentRate = 98,
    this.cancellationsCount = 1,
    this.isVerified = true,
    this.isLoading = false,
    this.message,
  });

  ProfileState copyWith({
    UserModel? user,
    bool? isCaptainMode,
    int? commitmentRate,
    int? cancellationsCount,
    bool? isVerified,
    bool? isLoading,
    String? message,
  }) {
    return ProfileState(
      user: user ?? this.user,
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
        isCaptainMode,
        commitmentRate,
        cancellationsCount,
        isVerified,
        isLoading,
        message,
      ];
}
