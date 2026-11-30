import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../rides/data/rides_repo.dart';
import 'captain_home_state.dart';

/// Cubit for Screen 05: Captain Home (أهلاً بيك يا كابتن)
class CaptainHomeCubit extends Cubit<CaptainHomeState> {
  final RidesRepo _ridesRepo;

  CaptainHomeCubit({RidesRepo? ridesRepo})
      : _ridesRepo = ridesRepo ?? RidesRepo(),
        super(const CaptainHomeState());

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
      final effectiveCaptainId =
          captainId ?? SupabaseConfig.currentUserId ?? 'captain_1';
      final activeRides = await _ridesRepo.getCaptainActiveRides(effectiveCaptainId);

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
      }
    } catch (_) {
      // Keep initial defaults
    }
  }
}
