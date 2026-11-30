import 'dart:math' as math;
import 'package:latlong2/latlong.dart';
import 'sikka_pricing_calculator.dart';

class EgyptianLocation {
  final String title;
  final String area;
  final double lat;
  final double lng;

  const EgyptianLocation({
    required this.title,
    required this.area,
    required this.lat,
    required this.lng,
  });

  LatLng get toLatLng => LatLng(lat, lng);
}

abstract class EgyptianLocations {
  static const List<EgyptianLocation> all = [
    EgyptianLocation(
      title: 'المعادي — شارع ٩ وميدان الحرية',
      area: 'المعادي',
      lat: 29.9602,
      lng: 31.2569,
    ),
    EgyptianLocation(
      title: 'التجمع الخامس — شارع التسعين الجنوبي',
      area: 'القاهرة الجديدة',
      lat: 30.0240,
      lng: 31.4720,
    ),
    EgyptianLocation(
      title: 'مدينة نصر — عباس العقاد وسيتي ستارز',
      area: 'مدينة نصر',
      lat: 30.0600,
      lng: 31.3400,
    ),
    EgyptianLocation(
      title: 'مصر الجديدة — ميدان روكسي والكوربة',
      area: 'مصر الجديدة',
      lat: 30.0910,
      lng: 31.3250,
    ),
    EgyptianLocation(
      title: 'وسط البلد — ميدان التحرير ورمسيس',
      area: 'وسط القاهرة',
      lat: 30.0444,
      lng: 31.2357,
    ),
    EgyptianLocation(
      title: 'الدقي والمهندسين — شارع جامعة الدول',
      area: 'الجيزة',
      lat: 30.0520,
      lng: 31.2010,
    ),
    EgyptianLocation(
      title: 'القرية الذكية (Smart Village)',
      area: 'طريق مصر إسكندرية الصحراوي',
      lat: 30.0750,
      lng: 31.0200,
    ),
    EgyptianLocation(
      title: 'الشيخ زايد — هايبر وان والسنتر',
      area: 'الشيخ زايد',
      lat: 30.0480,
      lng: 30.9850,
    ),
    EgyptianLocation(
      title: '٦ أكتوبر — ميدان الحصري وجامعة MSA',
      area: '٦ أكتوبر',
      lat: 29.9720,
      lng: 30.9450,
    ),
    EgyptianLocation(
      title: 'العاصمة الإدارية الجديدة — حي المال والأعمال',
      area: 'العاصمة الإدارية',
      lat: 30.0160,
      lng: 31.7450,
    ),
    EgyptianLocation(
      title: 'الهرم وفيصل — ميدان الرماية ومشعل',
      area: 'الهرم',
      lat: 29.9950,
      lng: 31.1450,
    ),
    EgyptianLocation(
      title: 'شبرا الخيمة والمظلات',
      area: 'شبرا',
      lat: 30.1150,
      lng: 31.2480,
    ),
  ];

  /// Find matching Egyptian location or return approximate coordinates
  static EgyptianLocation resolveLocation(String query, {bool isDropoff = false}) {
    final clean = query.trim().toLowerCase();
    for (final loc in all) {
      if (clean.contains(loc.area.toLowerCase()) ||
          loc.title.toLowerCase().contains(clean)) {
        return loc;
      }
    }

    if (isDropoff) {
      // Default dropoff Tagamoa
      return all[1];
    }
    // Default pickup Maadi
    return all[0];
  }

  /// Calculate distance between two GPS coordinates in kilometers (Haversine formula)
  static double calculateDistanceKm(LatLng point1, LatLng point2) {
    const earthRadiusKm = 6371.0;
    final dLat = _deg2rad(point2.latitude - point1.latitude);
    final dLon = _deg2rad(point2.longitude - point1.longitude);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_deg2rad(point1.latitude)) *
            math.cos(_deg2rad(point2.latitude)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    final distance = earthRadiusKm * c;
    return (distance * 10).roundToDouble() / 10;
  }

  /// Calculate estimated driving time in minutes based on Cairo traffic
  static int calculateEstimatedMinutes(double km) {
    if (km <= 0) return 5;
    // Cairo traffic average: ~1.8 to 2.2 minutes per km
    final minutes = (km * 1.9).round();
    return minutes < 10 ? 10 : minutes;
  }

  /// Suggested fair seat price in EGP based on distance using Sikka economic formula
  static int calculateSuggestedFare(double km, {bool isSummer = false}) {
    if (km <= 0) return 15;
    final fare = SikkaPricingCalculator.calculateFare(
      distanceKm: km,
      season: isSummer ? SikkaSeason.summer : SikkaSeason.winter,
    );
    return fare.round();
  }

  static double _deg2rad(double deg) => deg * (math.pi / 180.0);
}
