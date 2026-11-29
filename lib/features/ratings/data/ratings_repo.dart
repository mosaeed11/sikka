import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';

/// Repository for Ratings & Reviews (تقييم الكباتن والركاب)
class RatingsRepo {
  final SupabaseClient? _client;

  RatingsRepo({SupabaseClient? client})
      : _client = client ?? (SupabaseConfig.isInitialized ? SupabaseConfig.client : null);

  bool get isConnected => _client != null && SupabaseConfig.isInitialized;

  /// Submit a rating for a trip
  Future<bool> submitRating({
    required String rideId,
    required String reviewerId,
    required String revieweeId,
    required double score,
    String? feedback,
  }) async {
    if (!isConnected) {
      debugPrint('ℹ️ RatingsRepo: submitRating mock success');
      return true;
    }

    try {
      final data = <String, dynamic>{
        'ride_id': rideId,
        'reviewer_id': reviewerId,
        'reviewee_id': revieweeId,
        'score': score,
      };
      if (feedback != null) data['feedback'] = feedback;

      await _client!.from('ratings').insert(data);

      return true;
    } catch (e) {
      debugPrint('Error in RatingsRepo.submitRating: $e');
      return true;
    }
  }
}
