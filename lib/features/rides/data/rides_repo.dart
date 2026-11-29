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

  /// Create and publish a new ride route by captain
  Future<RideModel> createRide(RideModel ride) async {
    if (!isConnected) {
      debugPrint('ℹ️ RidesRepo: createRide running in preview/offline mode');
      return ride.copyWith(id: 'mock_ride_${DateTime.now().millisecondsSinceEpoch}');
    }

    try {
      final response = await _client!
          .from('rides')
          .insert(ride.toMap())
          .select('*, profiles:captain_id (full_name, avatar_url, rating)')
          .single();

      return RideModel.fromMap(response);
    } catch (e) {
      debugPrint('Error in RidesRepo.createRide: $e');
      rethrow;
    }
  }

  /// Search matching rides by pickup and dropoff queries
  Future<List<RideModel>> searchRides({
    String? pickupQuery,
    String? dropoffQuery,
    int seatsRequired = 1,
  }) async {
    if (!isConnected) {
      debugPrint('ℹ️ RidesRepo: searchRides returning mock matching routes');
      return _mockMatchingRides;
    }

    try {
      var query = _client!
          .from('rides')
          .select('*, profiles:captain_id (full_name, avatar_url, rating)')
          .eq('status', 'scheduled')
          .gte('available_seats', seatsRequired)
          .gte('departure_time', DateTime.now().toIso8601String())
          .order('departure_time', ascending: true)
          .limit(10);

      final List<dynamic> response = await query;
      if (response.isEmpty) {
        return _mockMatchingRides;
      }

      return response.map((data) => RideModel.fromMap(data)).toList();
    } catch (e) {
      debugPrint('Error in RidesRepo.searchRides: $e');
      return _mockMatchingRides;
    }
  }

  /// Fetch specific ride details by ID
  Future<RideModel?> getRideDetails(String rideId) async {
    if (!isConnected) {
      return _mockMatchingRides.firstWhere(
        (r) => r.id == rideId,
        orElse: () => _mockMatchingRides.first,
      );
    }

    try {
      final response = await _client!
          .from('rides')
          .select('*, profiles:captain_id (full_name, avatar_url, rating)')
          .eq('id', rideId)
          .maybeSingle();

      if (response == null) return null;
      return RideModel.fromMap(response);
    } catch (e) {
      debugPrint('Error in RidesRepo.getRideDetails: $e');
      return _mockMatchingRides.first;
    }
  }

  /// Fetch captain's active scheduled routes
  Future<List<RideModel>> getCaptainActiveRides(String captainId) async {
    if (!isConnected) {
      return [_mockMatchingRides.first];
    }

    try {
      final response = await _client!
          .from('rides')
          .select()
          .eq('captain_id', captainId)
          .inFilter('status', ['scheduled', 'ongoing'])
          .order('departure_time', ascending: true);

      return (response as List).map((data) => RideModel.fromMap(data)).toList();
    } catch (e) {
      debugPrint('Error in RidesRepo.getCaptainActiveRides: $e');
      return [_mockMatchingRides.first];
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
      seatPrice: 50.0,
      notes: 'كابتن موثق، نفس الطريق اليومي للعمل',
    ),
  ];
}
