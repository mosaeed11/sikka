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

  static final List<RequestModel> _sessionRequests = <RequestModel>[];
  static List<RequestModel> get sessionRequests => List.unmodifiable(_sessionRequests);

  /// Send a ride request by passenger (with 10-second response countdown)
  Future<RequestModel> sendRequest({
    required String rideId,
    required String passengerId,
    required int seatsCount,
    required double totalFare,
    String passengerName = 'راكب سِكّة',
    String paymentMethod = 'cash',
  }) async {
    final expiresAt = DateTime.now().add(const Duration(seconds: 10));

    if (!isConnected) {
      debugPrint('ℹ️ RequestsRepo: sendRequest saved to session');
      final req = RequestModel(
        id: 'req_${DateTime.now().millisecondsSinceEpoch}',
        rideId: rideId,
        passengerId: passengerId,
        passengerName: passengerName,
        seatsCount: seatsCount,
        totalFare: totalFare,
        paymentMethod: paymentMethod,
        expiresAt: expiresAt,
      );
      _sessionRequests.insert(0, req);
      return req;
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

      final req = RequestModel.fromMap(response);
      _sessionRequests.insert(0, req);
      return req;
    } catch (e) {
      debugPrint('Error in RequestsRepo.sendRequest: $e');
      final req = RequestModel(
        id: 'req_${DateTime.now().millisecondsSinceEpoch}',
        rideId: rideId,
        passengerId: passengerId,
        passengerName: passengerName,
        seatsCount: seatsCount,
        totalFare: totalFare,
        paymentMethod: paymentMethod,
        expiresAt: expiresAt,
      );
      _sessionRequests.insert(0, req);
      return req;
    }
  }

  /// Captain response: accept or reject an incoming request
  Future<RequestModel> respondToRequest({
    required String requestId,
    required bool accept,
  }) async {
    final newStatus = accept ? 'accepted' : 'rejected';

    final idx = _sessionRequests.indexWhere((r) => r.id == requestId);
    if (idx != -1) {
      _sessionRequests[idx] = _sessionRequests[idx].copyWith(status: newStatus);
    }

    if (!isConnected) {
      return idx != -1
          ? _sessionRequests[idx]
          : RequestModel(
              id: requestId,
              rideId: '',
              passengerId: '',
              totalFare: 0.0,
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
        }).catchError((_) {});
      }

      return RequestModel.fromMap(response);
    } catch (e) {
      debugPrint('Error in RequestsRepo.respondToRequest: $e');
      return RequestModel(
        id: requestId,
        rideId: '',
        passengerId: '',
        totalFare: 0.0,
        status: newStatus,
      );
    }
  }

  /// Fetch all pending requests for a specific ride
  Future<List<RequestModel>> getPendingRequestsForRide(String rideId) async {
    final local = _sessionRequests
        .where((r) => r.rideId == rideId && r.status == 'pending')
        .toList();

    if (!isConnected) {
      return local;
    }

    try {
      final response = await _client!
          .from('ride_requests')
          .select('*, profiles:passenger_id (full_name, rating)')
          .eq('ride_id', rideId)
          .eq('status', 'pending');

      final list = (response as List).map((data) => RequestModel.fromMap(data)).toList();
      for (final lr in local) {
        if (!list.any((r) => r.id == lr.id)) list.insert(0, lr);
      }
      return list;
    } catch (e) {
      debugPrint('Error in RequestsRepo.getPendingRequestsForRide: $e');
      return local;
    }
  }

  /// Fetch accepted passenger names for a specific ride
  Future<List<String>> getAcceptedPassengerNamesForRide(String rideId) async {
    final local = _sessionRequests
        .where((r) => r.rideId == rideId && r.status == 'accepted')
        .map((r) => r.passengerName)
        .toList();

    if (!isConnected) return local;

    try {
      final response = await _client!
          .from('ride_requests')
          .select('*, profiles:passenger_id (full_name, rating)')
          .eq('ride_id', rideId)
          .eq('status', 'accepted');
      return (response as List)
          .map((data) => RequestModel.fromMap(data).passengerName)
          .toList();
    } catch (_) {
      return local;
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

  /// Realtime Stream watching a single booking request status
  Stream<RequestModel>? watchRequestStatus(String requestId) {
    if (!isConnected || requestId.isEmpty) return null;

    return _client!
        .from('ride_requests')
        .stream(primaryKey: ['id'])
        .eq('id', requestId)
        .where((rows) => rows.isNotEmpty)
        .map((rows) => RequestModel.fromMap(rows.first));
  }
}
