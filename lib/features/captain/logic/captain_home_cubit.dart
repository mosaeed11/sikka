import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../bookings/data/requests_repo.dart';
import '../../rides/data/rides_repo.dart';
import '../../wallet/data/wallet_repo.dart';
import 'captain_home_state.dart';

/// Cubit for Screen 05: Captain Home (أهلاً بيك يا كابتن)
class CaptainHomeCubit extends Cubit<CaptainHomeState> {
  final RidesRepo _ridesRepo;
  final WalletRepo _walletRepo;
  final RequestsRepo _requestsRepo;

  CaptainHomeCubit({
    RidesRepo? ridesRepo,
    WalletRepo? walletRepo,
    RequestsRepo? requestsRepo,
    CaptainHomeState? initialState,
  })  : _ridesRepo = ridesRepo ?? RidesRepo(),
        _walletRepo = walletRepo ?? WalletRepo(),
        _requestsRepo = requestsRepo ?? RequestsRepo(),
        super(initialState ?? const CaptainHomeState()) {
    if (initialState == null) {
      loadCaptainData();
    }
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

  /// Load live active rides, pending requests, and financial summary for Captain from Supabase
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

        final acceptedNames = await _requestsRepo.getAcceptedPassengerNamesForRide(first.id);
        final pendingList = await _requestsRepo.getPendingRequestsForRide(first.id);
        if (isClosed) return;

        emit(state.copyWith(
          upcomingRide: () => CaptainUpcomingRide(
            time: '$displayHour:$minute $period',
            expectedEarnings: (first.seatPrice * (first.totalSeats - first.availableSeats)).round(),
            pickupPoint: first.pickupTitle,
            dropoffPoint: first.dropoffTitle,
            totalSeats: first.totalSeats,
            bookedSeats: first.totalSeats - first.availableSeats,
            confirmedPassengers: acceptedNames,
          ),
          pendingRequest: () => pendingList.isNotEmpty
              ? CaptainPendingRequest(
                  passengerName: pendingList.first.passengerName,
                  route: '${first.pickupTitle} ← ${first.dropoffTitle}',
                  rating: pendingList.first.passengerRating.toStringAsFixed(1),
                  secondsRemaining: 10,
                )
              : null,
        ));
      } else {
        emit(state.copyWith(
          upcomingRide: () => null,
          pendingRequest: () => null,
        ));
      }

      // Load actual financial summary from Supabase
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
