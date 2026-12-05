import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import '../../bookings/data/requests_repo.dart';
import 'ride_model.dart';

/// Repository for Carpool Rides (إنشاء الرحلات والبحث والتطابق الحقيقي عبر سوبابيز)
class RidesRepo {
  final SupabaseClient? _client;

  RidesRepo({SupabaseClient? client})
      : _client = client ?? (SupabaseConfig.isInitialized ? SupabaseConfig.client : null);

  bool get isConnected => _client != null && SupabaseConfig.isInitialized;

  /// Dynamic active rides registry created by captains in current session
  static final List<RideModel> _dynamicRides = <RideModel>[];

  /// Reset dynamic active rides registry
  static void resetDynamicRegistry() {
    _dynamicRides.clear();
  }

  /// Manually add a ride to dynamic registry (useful for testing or seeding session)
  static void addRide(RideModel ride) {
    if (!_dynamicRides.any((r) => r.id == ride.id)) {
      _dynamicRides.insert(0, ride);
    }
  }

  /// Create and publish a new ride route by captain
  Future<RideModel> createRide(RideModel ride) async {
    RideModel created = ride;
    if (!isConnected) {
      debugPrint('ℹ️ RidesRepo: createRide saving to dynamic registry');
      created = ride.copyWith(
        id: ride.id.isNotEmpty ? ride.id : 'ride_${DateTime.now().millisecondsSinceEpoch}',
      );
      _dynamicRides.insert(0, created);
      return created;
    }

    try {
      final response = await _client!
          .from('rides')
          .insert(ride.toMap())
          .select('*, profiles:captain_id (full_name, avatar_url, rating)')
          .single();

      created = RideModel.fromMap(response);
      _dynamicRides.insert(0, created);
      return created;
    } catch (e) {
      debugPrint('Error in RidesRepo.createRide: $e');
      created = ride.copyWith(
        id: ride.id.isNotEmpty ? ride.id : 'ride_${DateTime.now().millisecondsSinceEpoch}',
      );
      _dynamicRides.insert(0, created);
      return created;
    }
  }

  /// Search matching rides by pickup and dropoff queries from Supabase + dynamic registry
  Future<List<RideModel>> searchRides({
    String? pickupQuery,
    String? dropoffQuery,
    int seatsRequired = 1,
  }) async {
    List<RideModel> results = [];
    if (isConnected) {
      try {
        var query = _client!
            .from('rides')
            .select('*, profiles:captain_id (full_name, avatar_url, rating)')
            .inFilter('status', ['scheduled', 'ongoing'])
            .gte('available_seats', seatsRequired)
            .order('departure_time', ascending: true)
            .limit(20);

        final List<dynamic> response = await query;
        if (response.isNotEmpty) {
          results = response.map((data) => RideModel.fromMap(data)).toList();
        }
      } catch (e) {
        debugPrint('Error in RidesRepo.searchRides: $e');
      }
    }

    // Merge session-created dynamic rides
    for (final dr in _dynamicRides) {
      if (!results.any((r) => r.id == dr.id)) {
        results.insert(0, dr);
      }
    }

    if (pickupQuery != null && pickupQuery.trim().isNotEmpty) {
      final cleanP = pickupQuery.trim().toLowerCase();
      final pFiltered = results.where((r) =>
          r.pickupTitle.toLowerCase().contains(cleanP) ||
          cleanP.contains(r.pickupTitle.toLowerCase())).toList();
      if (pFiltered.isNotEmpty) results = pFiltered;
    }

    if (dropoffQuery != null && dropoffQuery.trim().isNotEmpty) {
      final cleanD = dropoffQuery.trim().toLowerCase();
      final dFiltered = results.where((r) =>
          r.dropoffTitle.toLowerCase().contains(cleanD) ||
          cleanD.contains(r.dropoffTitle.toLowerCase())).toList();
      if (dFiltered.isNotEmpty) results = dFiltered;
    }

    return results.where((r) => r.availableSeats >= seatsRequired).toList();
  }

  /// Fetch specific ride details by ID
  Future<RideModel?> getRideDetails(String rideId) async {
    final fromDynamic = _dynamicRides.where((r) => r.id == rideId).toList();
    if (fromDynamic.isNotEmpty) return fromDynamic.first;

    if (!isConnected) {
      return _dynamicRides.isNotEmpty ? _dynamicRides.first : null;
    }

    try {
      final response = await _client!
          .from('rides')
          .select('*, profiles:captain_id (full_name, avatar_url, rating)')
          .eq('id', rideId)
          .maybeSingle();

      if (response == null) {
        return _dynamicRides.isNotEmpty ? _dynamicRides.first : null;
      }
      return RideModel.fromMap(response);
    } catch (e) {
      debugPrint('Error in RidesRepo.getRideDetails: $e');
      return _dynamicRides.isNotEmpty ? _dynamicRides.first : null;
    }
  }

  /// Fetch captain's active scheduled routes
  Future<List<RideModel>> getCaptainActiveRides(String captainId) async {
    final captainRides = _dynamicRides
        .where((r) => r.captainId == captainId)
        .toList();

    if (!isConnected) {
      return captainRides;
    }

    try {
      final response = await _client!
          .from('rides')
          .select('*, profiles:captain_id (full_name, avatar_url, rating)')
          .eq('captain_id', captainId)
          .inFilter('status', ['scheduled', 'ongoing'])
          .order('departure_time', ascending: true);

      final list = (response as List).map((data) => RideModel.fromMap(data)).toList();
      for (final cr in captainRides) {
        if (!list.any((r) => r.id == cr.id)) {
          list.insert(0, cr);
        }
      }
      return list;
    } catch (e) {
      debugPrint('Error in RidesRepo.getCaptainActiveRides: $e');
      return captainRides;
    }
  }

  /// Fetch all rides created by a captain (scheduled, ongoing, completed)
  Future<List<RideModel>> getCaptainAllRides(String captainId) async {
    final captainRides = _dynamicRides
        .where((r) => captainId.isEmpty || r.captainId == captainId)
        .toList();

    if (!isConnected || captainId.isEmpty) {
      return captainRides;
    }

    try {
      final response = await _client!
          .from('rides')
          .select('*, profiles:captain_id (full_name, avatar_url, rating)')
          .eq('captain_id', captainId)
          .order('departure_time', ascending: false);

      final list = (response as List).map((data) => RideModel.fromMap(data)).toList();
      for (final cr in captainRides) {
        if (!list.any((r) => r.id == cr.id)) {
          list.insert(0, cr);
        }
      }
      return list;
    } catch (e) {
      debugPrint('Error in RidesRepo.getCaptainAllRides: $e');
      return captainRides;
    }
  }

  /// Fetch rides booked by a passenger from ride_requests
  Future<List<RideModel>> getPassengerBookedRides(String passengerId) async {
    final List<RideModel> list = [];

    if (isConnected && passengerId.isNotEmpty) {
      try {
        final response = await _client!
            .from('ride_requests')
            .select('status, rides(*, profiles:captain_id (full_name, avatar_url, rating))')
            .eq('passenger_id', passengerId)
            .order('created_at', ascending: false);

        for (final row in (response as List)) {
          final rideMap = row['rides'] as Map<String, dynamic>?;
          if (rideMap != null) {
            list.add(RideModel.fromMap(rideMap));
          }
        }
      } catch (e) {
        debugPrint('Error in RidesRepo.getPassengerBookedRides: $e');
      }
    }

    // Merge session requests if any
    for (final req in RequestsRepo.sessionRequests) {
      if (passengerId.isNotEmpty && req.passengerId != passengerId) continue;
      final match = _dynamicRides.where((r) => r.id == req.rideId).toList();
      if (match.isNotEmpty && !list.any((r) => r.id == match.first.id)) {
        list.add(match.first);
      }
    }

    return list;
  }

  /// Cancel a ride locally and in Supabase
  Future<void> cancelRide(String rideId) async {
    _dynamicRides.removeWhere((r) => r.id == rideId);
    if (!isConnected) return;
    try {
      await _client!
          .from('rides')
          .update({'status': 'cancelled'})
          .eq('id', rideId);
    } catch (e) {
      debugPrint('Error in RidesRepo.cancelRide: $e');
    }
  }
}
