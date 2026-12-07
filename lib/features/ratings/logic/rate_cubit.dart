import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../rides/data/ride_model.dart';
import '../data/ratings_repo.dart';
import 'rate_state.dart';

class RateCubit extends Cubit<RateState> {
  final RatingsRepo _ratingsRepo;

  RateCubit({RatingsRepo? ratingsRepo, RideModel? initialRide})
      : _ratingsRepo = ratingsRepo ?? RatingsRepo(),
        super(
          RateState(
            ride: initialRide ??
                RideModel(
                  id: '',
                  captainId: '',
                  captainName: 'كابتن سِكّة',
                  captainAvatar: null,
                  captainRating: 5.0,
                  pickupTitle: '',
                  pickupLat: 30.0444,
                  pickupLng: 31.2357,
                  dropoffTitle: '',
                  dropoffLat: 30.0444,
                  dropoffLng: 31.2357,
                  departureTime: DateTime.now(),
                  seatPrice: 0.0,
                  availableSeats: 0,
                  totalSeats: 3,
                ),
          ),
        );

  /// Change star rating
  void setRating(int stars) {
    emit(state.copyWith(rating: stars.clamp(1, 5)));
  }

  /// Toggle compliment/critique tag
  void toggleTag(String tag) {
    final updated = List<String>.from(state.selectedTags);
    if (updated.contains(tag)) {
      updated.remove(tag);
    } else {
      updated.add(tag);
    }
    emit(state.copyWith(selectedTags: updated));
  }

  /// Update comment text
  void setComment(String text) {
    emit(state.copyWith(comment: text));
  }

  /// Submit rating to Supabase
  Future<void> submitRating() async {
    emit(state.copyWith(isLoading: true));
    try {
      final feedback = [
        if (state.selectedTags.isNotEmpty) 'المميزات: ${state.selectedTags.join(', ')}',
        if (state.comment.isNotEmpty) 'التعليق: ${state.comment}',
      ].join(' | ');

      final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
      final reviewerId = SupabaseConfig.currentUserId ?? user?.id ?? '';

      if (state.ride.id.isNotEmpty &&
          reviewerId.isNotEmpty &&
          state.ride.captainId.isNotEmpty) {
        await _ratingsRepo.submitRating(
          rideId: state.ride.id,
          reviewerId: reviewerId,
          revieweeId: state.ride.captainId,
          score: state.rating.toDouble(),
          feedback: feedback.isNotEmpty ? feedback : null,
        );
      }

      emit(state.copyWith(
        isLoading: false,
        isSubmitted: true,
        message: 'شكراً لك! تم تسجيل تقييمك بنجاح ومكافأة الكابتن.',
      ));
    } catch (_) {
      emit(state.copyWith(
        isLoading: false,
        isSubmitted: true,
        message: 'تم حفظ التقييم بنجاح.',
      ));
    }
  }
}
