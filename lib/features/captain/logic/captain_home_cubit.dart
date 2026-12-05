import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../rides/data/rides_repo.dart';
import '../../wallet/data/wallet_repo.dart';
import 'captain_home_state.dart';

/// Cubit for Screen 05: Captain Home (أهلاً بيك يا كابتن)
class CaptainHomeCubit extends Cubit<CaptainHomeState> {
  final RidesRepo _ridesRepo;
  final WalletRepo _walletRepo;

  CaptainHomeCubit({
    RidesRepo? ridesRepo,
    WalletRepo? walletRepo,
    CaptainHomeState? initialState,
  })  : _ridesRepo = ridesRepo ?? RidesRepo(),
        _walletRepo = walletRepo ?? WalletRepo(),
        super(initialState ?? const CaptainHomeState()) {
    loadCaptainData();
  }

  /// Switch bottom navigation tab
  void selectNavTab(int index) {
    emit(state.copyWith(selectedNavIndex: index));
  }

  /// Toggle Captain's operational online/offline status
  void toggleOnlineStatus() {
    emit(state.copyWith(isOnline: !state.isOnline));
  }

  /// Dismiss or handle the incoming live pending request
  void dismissPendingRequest() {
    emit(state.copyWith(pendingRequest: () => null));
  }

  /// Load live active rides for Captain from Supabase
  Future<void> loadCaptainData({String? captainId}) async {
    try {
      final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
      if (user != null && user.fullName.isNotEmpty) {
        final name = user.fullName.trim().split(' ').firstWhere((s) => s.isNotEmpty, orElse: () => 'سِكّة');
        emit(state.copyWith(captainName: name));
      }

      final effectiveCaptainId =
          captainId ?? user?.id ?? SupabaseConfig.currentUserId ?? '';
      if (effectiveCaptainId.isEmpty) return;

      final activeRides = await _ridesRepo.getCaptainActiveRides(effectiveCaptainId);
      if (isClosed) return;

      if (activeRides.isNotEmpty) {
        final first = activeRides.first;
        final hour = first.departureTime.hour;
        final minute = first.departureTime.minute.toString().padLeft(2, '0');
        final period = hour >= 12 ? 'م' : 'ص';
        final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

        emit(state.copyWith(
          upcomingRide: () => CaptainUpcomingRide(
            time: '$displayHour:$minute $period',
            expectedEarnings: (first.seatPrice * (first.totalSeats - first.availableSeats)).round(),
            pickupPoint: first.pickupTitle,
            dropoffPoint: first.dropoffTitle,
            totalSeats: first.totalSeats,
            bookedSeats: first.totalSeats - first.availableSeats,
          ),
        ));
      } else {
        emit(state.copyWith(
          upcomingRide: () => null,
        ));
      }

      // Load actual financial summary
      final balanceData = await _walletRepo.getCaptainBalance(effectiveCaptainId);
      if (isClosed) return;
      final totalEarned = (balanceData['total_earned'] as num?)?.round() ?? 0;
      final gross = totalEarned > 0 ? (totalEarned / 0.9).round() : 0;
      final commission = gross - totalEarned;

      emit(state.copyWith(
        financialSummary: CaptainFinancialSummary(
          weeklyRevenue: gross,
          commissionAmount: commission,
          netEarnings: totalEarned,
          gasGoal: 1000,
          gasGoalProgress: totalEarned > 0 ? (totalEarned / 1000.0).clamp(0.0, 1.0) : 0.0,
        ),
      ));
    } catch (_) {}
  }
}
