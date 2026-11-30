import 'dart:math' as math;
import 'package:latlong2/latlong.dart';
import 'egyptian_locations.dart';

/// Represents a primary highway / artery meeting station in Egypt
class CorridorStation {
  final String id;
  final String name;
  final String corridorName; // e.g. 'الطريق الدائري', 'الأوتوستراد', 'محور 26 يوليو'
  final double lat;
  final double lng;
  final String walkingAdvice;

  const CorridorStation({
    required this.id,
    required this.name,
    required this.corridorName,
    required this.lat,
    required this.lng,
    required this.walkingAdvice,
  });

  LatLng get toLatLng => LatLng(lat, lng);
}

/// Result of snapping a free user location pin to the nearest main corridor
class CorridorMeetingResult {
  final LatLng originalPin;
  final CorridorStation station;
  final double walkingDistanceMeters;
  final int walkingMinutes;
  final String note;

  const CorridorMeetingResult({
    required this.originalPin,
    required this.station,
    required this.walkingDistanceMeters,
    required this.walkingMinutes,
    required this.note,
  });

  LatLng get meetingLatLng => station.toLatLng;
  String get meetingAddress => '${station.name} (${station.corridorName})';
}

/// Matches arbitrary map coordinates to Egypt's primary traffic corridors
class CorridorMatcher {
  /// Egypt's primary arterial corridor stations where carpooling captains pick up/drop off passengers
  static const List<CorridorStation> primaryCorridorStations = [
    // 1. الأوتوستراد وصقر قريش (المعادي / البساتين)
    CorridorStation(
      id: 'autostrad_saqr',
      name: 'صقر قريش — محطة الميكروباص والركوب',
      corridorName: 'طريق الأوتوستراد',
      lat: 29.9715,
      lng: 31.2820,
      walkingAdvice: 'مخرج المعادي المباشر على الأوتوستراد لتجنب الشوارع الجانبية',
    ),
    // 2. كورنيش المعادي
    CorridorStation(
      id: 'corniche_maadi',
      name: 'كورنيش النيل — أمام مستشفى السلام الدولي',
      corridorName: 'كورنيش النيل',
      lat: 29.9610,
      lng: 31.2460,
      walkingAdvice: 'الوقوف على الكورنيش مباشرة لسهولة توقف الكابتن',
    ),
    // 3. الدائري — كارفور المعادي
    CorridorStation(
      id: 'ring_carrefour_maadi',
      name: 'نزلة كارفور المعادي — الدائري',
      corridorName: 'الطريق الدائري',
      lat: 29.9880,
      lng: 31.3120,
      walkingAdvice: 'صينية كارفور المعادي — نقطة التقاء رئيسية',
    ),
    // 4. الدائري — كايرو فيستيفال سيتي (التجمع)
    CorridorStation(
      id: 'ring_cfc',
      name: 'محطة كايرو فيستيفال سيتي — مطلع الدائري',
      corridorName: 'الطريق الدائري',
      lat: 30.0310,
      lng: 31.4080,
      walkingAdvice: 'بجوار كوبري المشاة أمام CFC',
    ),
    // 5. التسعين الجنوبي — الداون تاون
    CorridorStation(
      id: 'tagamoa_downtown',
      name: 'مدخل شارع التسعين الجنوبي — الداون تاون كبسولة',
      corridorName: 'محور التسعين الجنوبي',
      lat: 30.0190,
      lng: 31.4350,
      walkingAdvice: 'على الشارع الرئيسي بدون الدخول في الشوارع الداخلية',
    ),
    // 6. التسعين الجنوبي — كونكورد بلازا
    CorridorStation(
      id: 'tagamoa_concord',
      name: 'كونكورد بلازا والجامعة الأمريكية',
      corridorName: 'محور التسعين الجنوبي',
      lat: 30.0240,
      lng: 31.4720,
      walkingAdvice: 'محطة الركوب الرئيسية أمام كونكورد بلازا',
    ),
    // 7. طريق النصر — سيتي ستارز ومكرم عبيد
    CorridorStation(
      id: 'nasr_city_makram',
      name: 'طريق النصر — تقاطع مكرم عبيد وسيتي ستارز',
      corridorName: 'طريق النصر / الأوتوستراد',
      lat: 30.0600,
      lng: 31.3400,
      walkingAdvice: 'على طريق النصر السريع مباشرة',
    ),
    // 8. طريق السويس — مدخل الرحاب
    CorridorStation(
      id: 'suez_rehab',
      name: 'بوابة الرحاب ١ — طريق السويس',
      corridorName: 'طريق السويس الصحراوي',
      lat: 30.0620,
      lng: 31.4920,
      walkingAdvice: 'على طريق السويس الخدمي مباشرة',
    ),
    // 9. محور المشير طنطاوي — استاد الدفاع الجوي
    CorridorStation(
      id: 'mosheer_tantawy',
      name: 'محور المشير — أمام استاد الدفاع الجوي',
      corridorName: 'محور المشير طنطاوي',
      lat: 30.0380,
      lng: 31.3650,
      walkingAdvice: 'نقطة الربط السريعة بين التجمع ومدينة نصر',
    ),
    // 10. صلاح سالم — عمارات العبور
    CorridorStation(
      id: 'salah_salem_obour',
      name: 'صلاح سالم — كوبري الفردوس ونادي الجلاء',
      corridorName: 'شارع صلاح سالم',
      lat: 30.0780,
      lng: 31.3150,
      walkingAdvice: 'على طريق صلاح سالم المباشر',
    ),
    // 11. محور 26 يوليو — ميدان لبنان
    CorridorStation(
      id: 'mehwar_lebnan',
      name: 'مطلع محور 26 يوليو — ميدان لبنان',
      corridorName: 'محور 26 يوليو',
      lat: 30.0630,
      lng: 31.2020,
      walkingAdvice: 'مطلع المحور باتجاه زايد وأكتوبر',
    ),
    // 12. محور 26 يوليو — هايبر وان الشيخ زايد
    CorridorStation(
      id: 'zayed_hyperone',
      name: 'هايبر وان — مدخل الشيخ زايد على المحور',
      corridorName: 'محور 26 يوليو',
      lat: 30.0480,
      lng: 30.9850,
      walkingAdvice: 'أمام هايبر وان على المحور مباشرة',
    ),
    // 13. القرية الذكية — مدخل البوابة الرئيسية
    CorridorStation(
      id: 'smart_village_gate',
      name: 'البوابة الرئيسية للقرية الذكية',
      corridorName: 'طريق مصر إسكندرية الصحراوي',
      lat: 30.0750,
      lng: 31.0200,
      walkingAdvice: 'على الطريق الصحراوي السريع لسهولة دخول وخروج الكابتن',
    ),
    // 14. ٦ أكتوبر — الحصري ومحور ٢٦ يوليو
    CorridorStation(
      id: 'october_hosary',
      name: 'ميدان الحصري — المحور المركزي',
      corridorName: 'المحور المركزي بأكتوبر',
      lat: 29.9720,
      lng: 30.9450,
      walkingAdvice: 'المحطة الرئيسية على المحور المركزي',
    ),
    // 15. رمسيس ووسط البلد — مطلع كوبري أكتوبر
    CorridorStation(
      id: 'ramses_october',
      name: 'مطلع كوبري ٦ أكتوبر — رمسيس وعبد المنعم رياض',
      corridorName: 'كوبري ٦ أكتوبر',
      lat: 30.0490,
      lng: 31.2380,
      walkingAdvice: 'الموقف الرئيسي أعلى كوبري أكتوبر لسرعة التحرك',
    ),
  ];

  /// Find the nearest primary corridor station for any arbitrary coordinate
  static CorridorMeetingResult snapToNearestCorridor(LatLng pin) {
    CorridorStation closestStation = primaryCorridorStations.first;
    double minDistanceKm = double.infinity;

    for (final station in primaryCorridorStations) {
      final distKm = EgyptianLocations.calculateDistanceKm(pin, station.toLatLng);
      if (distKm < minDistanceKm) {
        minDistanceKm = distKm;
        closestStation = station;
      }
    }

    final walkingMeters = (minDistanceKm * 1000).roundToDouble();
    // Assuming pedestrian walking speed is ~80 meters / minute
    final walkingMins = math.max(1, (walkingMeters / 80).round());

    final note = walkingMeters <= 800
        ? 'مشي حوالي ${walkingMins.toString()} دقائق ($walkingMeters م) للمحور الرئيسي لتوفير وقت الكابتن وعدم الدخول في حواري'
        : 'نقطة ركوب سريعة على المحور الرئيسي (${closestStation.corridorName}) لتجنب الزحام والشوارع الضيقة';

    return CorridorMeetingResult(
      originalPin: pin,
      station: closestStation,
      walkingDistanceMeters: walkingMeters,
      walkingMinutes: walkingMins,
      note: note,
    );
  }

  /// Resolve approximate address label from coordinates
  static String resolveAreaName(LatLng point) {
    final result = snapToNearestCorridor(point);
    return '${result.station.name} (${result.station.corridorName})';
  }
}
