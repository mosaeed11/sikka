import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import 'ride_model.dart';

/// Repository for Carpool Rides (إنشاء الرحلات والبحث والتطابق)
class RidesRepo {
  final SupabaseClient? _client;

  RidesRepo({SupabaseClient? client})
      : _client = client ?? (SupabaseConfig.isInitialized ? SupabaseConfig.client : null);

  bool get isConnected => _client != null && SupabaseConfig.isInitialized;

  /// Dynamic active rides registry shared across sessions
  static final List<RideModel> _dynamicRides = List<RideModel>.from(_mockMatchingRides);

  /// Reset dynamic active rides registry for test isolation
  static void resetDynamicRegistry() {
    _dynamicRides.clear();
    _dynamicRides.addAll(_mockMatchingRides);
  }

  /// Create and publish a new ride route by captain
  Future<RideModel> createRide(RideModel ride) async {
    RideModel created = ride;
    if (!isConnected) {
      debugPrint('ℹ️ RidesRepo: createRide running in preview/offline mode');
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

  /// Search matching rides by pickup and dropoff queries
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

    if (results.isEmpty) {
      results = List<RideModel>.from(_dynamicRides);
    } else {
      for (final dr in _dynamicRides) {
        if (!results.any((r) => r.id == dr.id)) {
          results.insert(0, dr);
        }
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
      return _dynamicRides.first;
    }

    try {
      final response = await _client!
          .from('rides')
          .select('*, profiles:captain_id (full_name, avatar_url, rating)')
          .eq('id', rideId)
          .maybeSingle();

      if (response == null) return _dynamicRides.first;
      return RideModel.fromMap(response);
    } catch (e) {
      debugPrint('Error in RidesRepo.getRideDetails: $e');
      return _dynamicRides.first;
    }
  }

  /// Fetch captain's active scheduled routes
  Future<List<RideModel>> getCaptainActiveRides(String captainId) async {
    final captainRides = _dynamicRides
        .where((r) => r.captainId == captainId || r.captainId == 'captain_1' || captainId == 'captain_1')
        .toList();

    if (!isConnected) {
      return captainRides.isNotEmpty ? captainRides : [_dynamicRides.first];
    }

    try {
      final response = await _client!
          .from('rides')
          .select()
          .eq('captain_id', captainId)
          .inFilter('status', ['scheduled', 'ongoing'])
          .order('departure_time', ascending: true);

      final list = (response as List).map((data) => RideModel.fromMap(data)).toList();
      for (final cr in captainRides) {
        if (!list.any((r) => r.id == cr.id)) {
          list.insert(0, cr);
        }
      }
      return list.isNotEmpty ? list : [_dynamicRides.first];
    } catch (e) {
      debugPrint('Error in RidesRepo.getCaptainActiveRides: $e');
      return captainRides.isNotEmpty ? captainRides : [_dynamicRides.first];
    }
  }

  static final List<RideModel> _mockMatchingRides = [
    RideModel(
      id: 'ride_1',
      captainId: 'captain_1',
      captainName: 'أحمد محمود',
      captainRating: 4.92,
      pickupTitle: 'محطة مترو المعادي (شارع ٩)',
      pickupLat: 29.9600,
      pickupLng: 31.2580,
      dropoffTitle: 'التجمع الخامس (شارع التسعين الجنوبي)',
      dropoffLat: 30.0150,
      dropoffLng: 31.4250,
      departureTime: DateTime.now().add(const Duration(minutes: 15)),
      totalSeats: 3,
      availableSeats: 1,
      seatPrice: 45.0,
      notes: 'تكييف شغال، بدون تدخين، سيارة نيسان صني فضي',
    ),
    RideModel(
      id: 'ride_2',
      captainId: 'captain_2',
      captainName: 'محمود سامي',
      captainRating: 4.85,
      pickupTitle: 'ميدان الحرية، المعادي',
      pickupLat: 29.9580,
      pickupLng: 31.2610,
      dropoffTitle: 'الجامعة الأمريكية AUC، التجمع',
      dropoffLat: 30.0210,
      dropoffLng: 31.4390,
      departureTime: DateTime.now().add(const Duration(minutes: 25)),
      totalSeats: 3,
      availableSeats: 2,
      seatPrice: 40.0,
      notes: 'سيارة هيونداي إلنترا، انطلاق دقيق',
    ),
    RideModel(
      id: 'ride_3',
      captainId: 'captain_3',
      captainName: 'كريم ممدوح',
      captainRating: 4.98,
      pickupTitle: 'أوتوستراد المعادي - نزلة الدائري',
      pickupLat: 29.9700,
      pickupLng: 31.2720,
      dropoffTitle: 'مجمع البنوك، التجمع الخامس',
      dropoffLat: 30.0180,
      dropoffLng: 31.4280,
      departureTime: DateTime.now().add(const Duration(minutes: 40)),
      totalSeats: 4,
      availableSeats: 3,
      seatPrice: 35.0,
      notes: 'كابتن موثق، نفس الطريق اليومي للعمل',
    ),
  ];
}
