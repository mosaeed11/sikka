import 'dart:convert';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../utils/egyptian_locations.dart';

/// Result of a road route calculation between two points
class RoadRouteResult {
  final List<LatLng> points;
  final double distanceKm;
  final int durationMinutes;
  final bool isFromRoadApi;

  const RoadRouteResult({
    required this.points,
    required this.distanceKm,
    required this.durationMinutes,
    this.isFromRoadApi = true,
  });
}

/// Service that queries OpenStreetMap OSRM driving service for real street routes
/// and Nominatim for street-level reverse geocoding, with a graceful offline fallback.
class RoadRoutingService {
  static final RoadRoutingService instance = RoadRoutingService();

  final http.Client _client;

  RoadRoutingService({http.Client? client}) : _client = client ?? http.Client();

  // Simple in-memory caches to save bandwidth and speed up repeated requests
  final Map<String, RoadRouteResult> _routeCache = {};
  final Map<String, String> _geocodeCache = {};

  /// Fetch actual road driving route along real streets from OSRM
  Future<RoadRouteResult> getRoadRoute(LatLng start, LatLng end) async {
    final cacheKey =
        '${start.latitude.toStringAsFixed(4)},${start.longitude.toStringAsFixed(4)}->${end.latitude.toStringAsFixed(4)},${end.longitude.toStringAsFixed(4)}';
    if (_routeCache.containsKey(cacheKey)) {
      return _routeCache[cacheKey]!;
    }

    try {
      // OSRM expects coordinates in {lon},{lat} order
      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${start.longitude},${start.latitude};${end.longitude},${end.latitude}'
        '?overview=full&geometries=geojson',
      );

      final response = await _client.get(
        url,
        headers: {'User-Agent': 'SikkaApp/1.0 (RideSharing Cairo)'},
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['code'] == 'Ok' && data['routes'] is List && (data['routes'] as List).isNotEmpty) {
          final firstRoute = (data['routes'] as List).first as Map<String, dynamic>;
          final geometry = firstRoute['geometry'] as Map<String, dynamic>;
          final rawCoords = geometry['coordinates'] as List<dynamic>;

          final roadPoints = <LatLng>[];
          for (final c in rawCoords) {
            if (c is List && c.length >= 2) {
              final lon = (c[0] as num).toDouble();
              final lat = (c[1] as num).toDouble();
              roadPoints.add(LatLng(lat, lon));
            }
          }

          final distanceMeters = (firstRoute['distance'] as num?)?.toDouble() ?? 0.0;
          final durationSeconds = (firstRoute['duration'] as num?)?.toDouble() ?? 0.0;

          final distanceKm = math.max(1.0, (distanceMeters / 1000.0 * 10).roundToDouble() / 10);
          final durationMinutes = math.max(2, (durationSeconds / 60.0).round());

          if (roadPoints.isNotEmpty) {
            final result = RoadRouteResult(
              points: roadPoints,
              distanceKm: distanceKm,
              durationMinutes: durationMinutes,
              isFromRoadApi: true,
            );
            _routeCache[cacheKey] = result;
            return result;
          }
        }
      }
    } catch (_) {
      // Fallback silently to offline road model
    }

    // Graceful offline fallback
    final fallback = generateFallbackRoadRoute(start, end);
    _routeCache[cacheKey] = fallback;
    return fallback;
  }

  /// Generates a realistic road route when offline or in test environments
  /// Applies Egyptian city tortuosity (~1.28x of straight-line distance) and multi-point road curvature.
  RoadRouteResult generateFallbackRoadRoute(LatLng start, LatLng end) {
    final straightKm = EgyptianLocations.calculateDistanceKm(start, end);
    // Real road distance in Cairo urban network is ~28% longer than straight-line distance
    final roadDistanceKm = math.max(1.0, ((straightKm * 1.28) * 10).roundToDouble() / 10);
    final durationMinutes = EgyptianLocations.calculateEstimatedMinutes(roadDistanceKm);

    // Create realistic road polyline waypoints along the route instead of a 1-segment straight line
    final points = <LatLng>[start];
    const steps = 6;
    for (int i = 1; i < steps; i++) {
      final t = i / steps;
      // Perpendicular curvature offset to simulate road corridors and turns
      final offset = math.sin(t * math.pi) * 0.006 * ((i % 2 == 0) ? 1.0 : -0.7);
      final lat = start.latitude + (end.latitude - start.latitude) * t + offset;
      final lng = start.longitude + (end.longitude - start.longitude) * t + (offset * 0.5);
      points.add(LatLng(lat, lng));
    }
    points.add(end);

    return RoadRouteResult(
      points: points,
      distanceKm: roadDistanceKm,
      durationMinutes: durationMinutes,
      isFromRoadApi: false,
    );
  }

  /// Reverse geocode GPS coordinate to a street / neighborhood name in Arabic
  Future<String> reverseGeocode(LatLng point) async {
    final cacheKey = '${point.latitude.toStringAsFixed(4)},${point.longitude.toStringAsFixed(4)}';
    if (_geocodeCache.containsKey(cacheKey)) {
      return _geocodeCache[cacheKey]!;
    }

    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?format=json&lat=${point.latitude}&lon=${point.longitude}&accept-language=ar',
      );

      final response = await _client.get(
        url,
        headers: {'User-Agent': 'SikkaApp/1.0 (RideSharing Cairo)'},
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final address = data['address'] as Map<String, dynamic>?;
        if (address != null) {
          final road = (address['road'] ?? address['pedestrian'] ?? address['suburb']) as String?;
          final neighbourhood = (address['neighbourhood'] ??
              address['residential'] ??
              address['quarter'] ??
              address['city_district'] ??
              address['city']) as String?;

          if (road != null && road.isNotEmpty) {
            final formatted = neighbourhood != null && neighbourhood.isNotEmpty && road != neighbourhood
                ? '$road — $neighbourhood'
                : road;
            _geocodeCache[cacheKey] = formatted;
            return formatted;
          } else if (neighbourhood != null && neighbourhood.isNotEmpty) {
            _geocodeCache[cacheKey] = neighbourhood;
            return neighbourhood;
          }
        }
      }
    } catch (_) {
      // Offline fallback
    }

    // Fallback: match closest known Egyptian area or format coordinates
    final fallback = _resolveClosestEgyptianArea(point);
    _geocodeCache[cacheKey] = fallback;
    return fallback;
  }

  String _resolveClosestEgyptianArea(LatLng point) {
    EgyptianLocation? closest;
    double minKm = double.infinity;

    for (final loc in EgyptianLocations.all) {
      final dist = EgyptianLocations.calculateDistanceKm(point, LatLng(loc.lat, loc.lng));
      if (dist < minKm) {
        minKm = dist;
        closest = loc;
      }
    }

    if (closest != null && minKm <= 2.5) {
      return '${closest.title} — ${closest.area}';
    }

    return 'موقع على الخريطة (${point.latitude.toStringAsFixed(3)}, ${point.longitude.toStringAsFixed(3)})';
  }
}
