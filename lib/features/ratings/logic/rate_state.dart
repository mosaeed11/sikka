import 'package:equatable/equatable.dart';
import '../../rides/data/ride_model.dart';

class RateState extends Equatable {
  final RideModel ride;
  final int rating;
  final List<String> selectedTags;
  final String comment;
  final bool isSubmitted;
  final bool isLoading;
  final String? message;

  const RateState({
    required this.ride,
    this.rating = 5,
    this.selectedTags = const [],
    this.comment = '',
    this.isSubmitted = false,
    this.isLoading = false,
    this.message,
  });

  RateState copyWith({
    RideModel? ride,
    int? rating,
    List<String>? selectedTags,
    String? comment,
    bool? isSubmitted,
    bool? isLoading,
    String? message,
  }) {
    return RateState(
      ride: ride ?? this.ride,
      rating: rating ?? this.rating,
      selectedTags: selectedTags ?? this.selectedTags,
      comment: comment ?? this.comment,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      isLoading: isLoading ?? this.isLoading,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
        ride,
        rating,
        selectedTags,
        comment,
        isSubmitted,
        isLoading,
        message,
      ];
}
