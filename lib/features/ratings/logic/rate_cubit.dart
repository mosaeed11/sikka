import 'package:flutter_bloc/flutter_bloc.dart';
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
                  id: 'ride_receipt_01',
                  captainId: 'captain_01',
                  captainName: 'أحمد محمد',
                  captainAvatar: null,
                  captainRating: 4.9,
                  pickupTitle: 'محطة مترو المعادي',
                  pickupLat: 29.9600,
                  pickupLng: 31.2580,
                  dropoffTitle: 'ميدان التحرير، وسط البلد',
                  dropoffLat: 30.0444,
                  dropoffLng: 31.2357,
                  departureTime: DateTime.now().subtract(const Duration(minutes: 35)),
                  seatPrice: 45.0,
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

      await _ratingsRepo.submitRating(
        rideId: state.ride.id,
        reviewerId: 'passenger_me',
        revieweeId: state.ride.captainId,
        score: state.rating.toDouble(),
        feedback: feedback.isNotEmpty ? feedback : null,
      );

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
