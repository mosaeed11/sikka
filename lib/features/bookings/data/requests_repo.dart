import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import 'request_model.dart';

/// Repository for Ride Requests and Bookings (طلبات الركوب والحجوزات وقاعدة الـ 10 ثواني)
class RequestsRepo {
  final SupabaseClient? _client;

  RequestsRepo({SupabaseClient? client})
      : _client = client ?? (SupabaseConfig.isInitialized ? SupabaseConfig.client : null);

  bool get isConnected => _client != null && SupabaseConfig.isInitialized;

  /// Send a ride request by passenger (with 10-second response countdown)
  Future<RequestModel> sendRequest({
    required String rideId,
    required String passengerId,
    required int seatsCount,
    required double totalFare,
    String paymentMethod = 'cash',
  }) async {
    final expiresAt = DateTime.now().add(const Duration(seconds: 10));

    if (!isConnected) {
      debugPrint('ℹ️ RequestsRepo: sendRequest running in offline/preview mode');
      return RequestModel(
        id: 'mock_req_${DateTime.now().millisecondsSinceEpoch}',
        rideId: rideId,
        passengerId: passengerId,
        seatsCount: seatsCount,
        totalFare: totalFare,
        paymentMethod: paymentMethod,
        expiresAt: expiresAt,
      );
    }

    try {
      final response = await _client!
          .from('ride_requests')
          .insert({
            'ride_id': rideId,
            'passenger_id': passengerId,
            'seats_count': seatsCount,
            'total_fare': totalFare,
            'payment_method': paymentMethod,
            'status': 'pending',
            'expires_at': expiresAt.toIso8601String(),
          })
          .select('*, profiles:passenger_id (full_name, rating)')
          .single();

      return RequestModel.fromMap(response);
    } catch (e) {
      debugPrint('Error in RequestsRepo.sendRequest: $e');
      rethrow;
    }
  }

  /// Captain response: accept or reject an incoming request
  Future<RequestModel> respondToRequest({
    required String requestId,
    required bool accept,
  }) async {
    final newStatus = accept ? 'accepted' : 'rejected';

    if (!isConnected) {
      return RequestModel(
        id: requestId,
        rideId: 'ride_1',
        passengerId: 'passenger_1',
        totalFare: 45.0,
        status: newStatus,
      );
    }

    try {
      final response = await _client!
          .from('ride_requests')
          .update({'status': newStatus})
          .eq('id', requestId)
          .select('*, profiles:passenger_id (full_name, rating)')
          .single();

      // If accepted, decrement available seats in the ride table
      if (accept) {
        final request = RequestModel.fromMap(response);
        await _client.rpc('decrement_available_seats', params: {
          'p_ride_id': request.rideId,
          'p_count': request.seatsCount,
        }).catchError((_) {
          // Fallback direct update if rpc is not created yet
          _client
              .from('rides')
              .update({'available_seats': 0})
              .eq('id', request.rideId);
        });
      }

      return RequestModel.fromMap(response);
    } catch (e) {
      debugPrint('Error in RequestsRepo.respondToRequest: $e');
      return RequestModel(
        id: requestId,
        rideId: 'ride_1',
        passengerId: 'passenger_1',
        totalFare: 45.0,
        status: newStatus,
      );
    }
  }

  /// Fetch all pending requests for a specific ride
  Future<List<RequestModel>> getPendingRequestsForRide(String rideId) async {
    if (!isConnected) {
      return [
        RequestModel(
          id: 'req_live_1',
          rideId: rideId,
          passengerId: 'p_1',
          passengerName: 'عمر خالد',
          passengerRating: 4.85,
          seatsCount: 1,
          totalFare: 45.0,
          paymentMethod: 'cash',
          status: 'pending',
          expiresAt: DateTime.now().add(const Duration(seconds: 10)),
        ),
      ];
    }

    try {
      final response = await _client!
          .from('ride_requests')
          .select('*, profiles:passenger_id (full_name, rating)')
          .eq('ride_id', rideId)
          .eq('status', 'pending');

      return (response as List).map((data) => RequestModel.fromMap(data)).toList();
    } catch (e) {
      debugPrint('Error in RequestsRepo.getPendingRequestsForRide: $e');
      return [];
    }
  }

  /// Realtime Stream of incoming requests for a ride
  Stream<List<Map<String, dynamic>>>? watchIncomingRequests(String rideId) {
    if (!isConnected) return null;

    return _client!
        .from('ride_requests')
        .stream(primaryKey: ['id'])
        .eq('ride_id', rideId);
  }
}
