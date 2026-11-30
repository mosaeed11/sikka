import 'dart:math' as math;
import 'package:latlong2/latlong.dart';
import 'sikka_pricing_calculator.dart';

class EgyptianLocation {
  final String title;
  final String area;
  final String governorate;
  final double lat;
  final double lng;

  const EgyptianLocation({
    required this.title,
    required this.area,
    this.governorate = 'مصر',
    required this.lat,
    required this.lng,
  });

  LatLng get toLatLng => LatLng(lat, lng);
}

abstract class EgyptianLocations {
  /// Comprehensive coverage of Egyptian governorates, cities, and major landmarks
  static const List<EgyptianLocation> all = [
    // ----------------- القاهرة الكبرى (Cairo) -----------------
    EgyptianLocation(
      title: 'المعادي — شارع ٩ وميدان الحرية',
      area: 'المعادي',
      governorate: 'القاهرة',
      lat: 29.9602,
      lng: 31.2569,
    ),
    EgyptianLocation(
      title: 'التجمع الخامس — شارع التسعين الجنوبي',
      area: 'القاهرة الجديدة',
      governorate: 'القاهرة',
      lat: 30.0240,
      lng: 31.4720,
    ),
    EgyptianLocation(
      title: 'التجمع الأول — محور السادات والرحاب',
      area: 'القاهرة الجديدة',
      governorate: 'القاهرة',
      lat: 30.0580,
      lng: 31.4890,
    ),
    EgyptianLocation(
      title: 'مدينة نصر — عباس العقاد وسيتي ستارز',
      area: 'مدينة نصر',
      governorate: 'القاهرة',
      lat: 30.0600,
      lng: 31.3400,
    ),
    EgyptianLocation(
      title: 'مصر الجديدة — ميدان روكسي والكوربة',
      area: 'مصر الجديدة',
      governorate: 'القاهرة',
      lat: 30.0910,
      lng: 31.3250,
    ),
    EgyptianLocation(
      title: 'وسط البلد — ميدان التحرير ورمسيس',
      area: 'وسط القاهرة',
      governorate: 'القاهرة',
      lat: 30.0444,
      lng: 31.2357,
    ),
    EgyptianLocation(
      title: 'الزمالك — شارع 26 يوليو والجزيرة',
      area: 'الزمالك',
      governorate: 'القاهرة',
      lat: 30.0610,
      lng: 31.2190,
    ),
    EgyptianLocation(
      title: 'حلوان — جامعة حلوان ومحطة المترو',
      area: 'حلوان',
      governorate: 'القاهرة',
      lat: 29.8410,
      lng: 31.3320,
    ),
    EgyptianLocation(
      title: 'المقطم — شارع ٩ وميدان النافورة',
      area: 'المقطم',
      governorate: 'القاهرة',
      lat: 30.0120,
      lng: 31.3030,
    ),
    EgyptianLocation(
      title: 'شبرا — ميدان الأفضل ومحطة مترو روض الفرج',
      area: 'شبرا',
      governorate: 'القاهرة',
      lat: 30.0750,
      lng: 31.2450,
    ),
    EgyptianLocation(
      title: 'الشروق ومدينتي — بوابة 1 والمحور الرئيسي',
      area: 'الشروق ومدينتي',
      governorate: 'القاهرة',
      lat: 30.1340,
      lng: 31.6250,
    ),
    EgyptianLocation(
      title: 'العاصمة الإدارية الجديدة — حي المال والأعمال',
      area: 'العاصمة الإدارية',
      governorate: 'القاهرة',
      lat: 30.0160,
      lng: 31.7450,
    ),
    EgyptianLocation(
      title: 'بدر والعبور — ميدان العبور والمنطقة الصناعية',
      area: 'العبور',
      governorate: 'القاهرة',
      lat: 30.2200,
      lng: 31.4700,
    ),

    // ----------------- الجيزة (Giza) -----------------
    EgyptianLocation(
      title: 'الدقي والمهندسين — شارع جامعة الدول العربية',
      area: 'الدقي والمهندسين',
      governorate: 'الجيزة',
      lat: 30.0520,
      lng: 31.2010,
    ),
    EgyptianLocation(
      title: 'الشيخ زايد — هايبر وان والسنتر',
      area: 'الشيخ زايد',
      governorate: 'الجيزة',
      lat: 30.0480,
      lng: 30.9850,
    ),
    EgyptianLocation(
      title: '٦ أكتوبر — ميدان الحصري وجامعة MSA',
      area: '٦ أكتوبر',
      governorate: 'الجيزة',
      lat: 29.9720,
      lng: 30.9450,
    ),
    EgyptianLocation(
      title: 'القرية الذكية (Smart Village)',
      area: 'طريق مصر إسكندرية الصحراوي',
      governorate: 'الجيزة',
      lat: 30.0750,
      lng: 31.0200,
    ),
    EgyptianLocation(
      title: 'الهرم وفيصل — ميدان الرماية ومشعل',
      area: 'الهرم وفيصل',
      governorate: 'الجيزة',
      lat: 29.9950,
      lng: 31.1450,
    ),
    EgyptianLocation(
      title: 'العجوزة وإمبابة — شارع النيل وكوبري 15 مايو',
      area: 'العجوزة',
      governorate: 'الجيزة',
      lat: 30.0630,
      lng: 31.2110,
    ),
    EgyptianLocation(
      title: 'الحوامدية والبدرشين — شارع الجمهورية ومحطة القطار',
      area: 'جنوب الجيزة',
      governorate: 'الجيزة',
      lat: 29.8970,
      lng: 31.2640,
    ),

    // ----------------- الإسكندرية والساحل الشمالي (Alexandria & North Coast) -----------------
    EgyptianLocation(
      title: 'الإسكندرية — محطة الرمل والكورنيش',
      area: 'وسط الإسكندرية',
      governorate: 'الإسكندرية',
      lat: 31.2001,
      lng: 29.9015,
    ),
    EgyptianLocation(
      title: 'الإسكندرية — سيدي جابر وسموحة',
      area: 'شرق الإسكندرية',
      governorate: 'الإسكندرية',
      lat: 31.2180,
      lng: 29.9450,
    ),
    EgyptianLocation(
      title: 'الإسكندرية — ميامي والمنتزه والمندرة',
      area: 'المنتزه',
      governorate: 'الإسكندرية',
      lat: 31.2720,
      lng: 30.0050,
    ),
    EgyptianLocation(
      title: 'الإسكندرية — العجمي والهانوفيل',
      area: 'غرب الإسكندرية',
      governorate: 'الإسكندرية',
      lat: 31.1150,
      lng: 29.7750,
    ),
    EgyptianLocation(
      title: 'برج العرب الجديدة ومطار برج العرب',
      area: 'برج العرب',
      governorate: 'الإسكندرية',
      lat: 30.9150,
      lng: 29.5850,
    ),
    EgyptianLocation(
      title: 'العلمين الجديدة وسيدي عبد الرحمن',
      area: 'الساحل الشمالي',
      governorate: 'مطروح',
      lat: 30.8350,
      lng: 28.9550,
    ),
    EgyptianLocation(
      title: 'مرسى مطروح — شارع الإسكندرية والكورنيش',
      area: 'مرسى مطروح',
      governorate: 'مطروح',
      lat: 31.3540,
      lng: 27.2370,
    ),

    // ----------------- مدن الدلتا والقليوبية (Delta & Qalyubia) -----------------
    EgyptianLocation(
      title: 'بنها — ميدان المحطة ومجلس المدينة',
      area: 'بنها',
      governorate: 'القليوبية',
      lat: 30.4660,
      lng: 31.1850,
    ),
    EgyptianLocation(
      title: 'شبرا الخيمة والمظلات — مسطرد ومحطة المترو',
      area: 'شبرا الخيمة',
      governorate: 'القليوبية',
      lat: 30.1280,
      lng: 31.2420,
    ),
    EgyptianLocation(
      title: 'قليوب وطوخ — ميدان قليوب المحطة',
      area: 'قليوب',
      governorate: 'القليوبية',
      lat: 30.1790,
      lng: 31.2060,
    ),
    EgyptianLocation(
      title: 'طنطا — ميدان المحطة وشارع البحر والجيش',
      area: 'طنطا',
      governorate: 'الغربية',
      lat: 30.7865,
      lng: 31.0004,
    ),
    EgyptianLocation(
      title: 'المحلة الكبرى — ميدان الشون وشارع شكري القوتلي',
      area: 'المحلة الكبرى',
      governorate: 'الغربية',
      lat: 30.9706,
      lng: 31.1648,
    ),
    EgyptianLocation(
      title: 'كفر الزيات وزفتى',
      area: 'كفر الزيات',
      governorate: 'الغربية',
      lat: 30.8250,
      lng: 30.8150,
    ),
    EgyptianLocation(
      title: 'المنصورة — شارع الجيش والمشاية والجامعة',
      area: 'المنصورة',
      governorate: 'الدقهلية',
      lat: 31.0409,
      lng: 31.3785,
    ),
    EgyptianLocation(
      title: 'طلخا وميت غمر — ميدان المعاهدة',
      area: 'طلخا وميت غمر',
      governorate: 'الدقهلية',
      lat: 31.0550,
      lng: 31.3650,
    ),
    EgyptianLocation(
      title: 'دكرنس والسنبلاوين وجمصة',
      area: 'الدقهلية',
      governorate: 'الدقهلية',
      lat: 31.1150,
      lng: 31.5950,
    ),
    EgyptianLocation(
      title: 'الزقازيق — ميدان القومية والمحطة والجامعة',
      area: 'الزقازيق',
      governorate: 'الشرقية',
      lat: 30.5877,
      lng: 31.5020,
    ),
    EgyptianLocation(
      title: 'العاشر من رمضان — الموقف الجديد وصيدناوي',
      area: 'العاشر من رمضان',
      governorate: 'الشرقية',
      lat: 30.2980,
      lng: 31.7450,
    ),
    EgyptianLocation(
      title: 'بلبيس وفاقوس ومنيا القمح',
      area: 'الشرقية',
      governorate: 'الشرقية',
      lat: 30.4200,
      lng: 31.5620,
    ),
    EgyptianLocation(
      title: 'شبين الكوم — شارع باريس والاستاد',
      area: 'شبين الكوم',
      governorate: 'المنوفية',
      lat: 30.5526,
      lng: 31.0090,
    ),
    EgyptianLocation(
      title: 'قويسنا ومدينة السادات ومنوف',
      area: 'المنوفية',
      governorate: 'المنوفية',
      lat: 30.5100,
      lng: 31.1400,
    ),
    EgyptianLocation(
      title: 'دمنهور — ميدان الساعة وشارع عبد السلام عارف',
      area: 'دمنهور',
      governorate: 'البحيرة',
      lat: 31.0425,
      lng: 30.4700,
    ),
    EgyptianLocation(
      title: 'كفر الدوار ورشيد وإدكو',
      area: 'كفر الدوار',
      governorate: 'البحيرة',
      lat: 31.1350,
      lng: 30.1300,
    ),
    EgyptianLocation(
      title: 'كفر الشيخ — ميدان النصر والجامعة',
      area: 'كفر الشيخ',
      governorate: 'كفر الشيخ',
      lat: 31.1107,
      lng: 30.9388,
    ),
    EgyptianLocation(
      title: 'دسوق وفوه وبلطيم',
      area: 'دسوق',
      governorate: 'كفر الشيخ',
      lat: 31.1320,
      lng: 30.6480,
    ),
    EgyptianLocation(
      title: 'دمياط ورأس البر — ميدان الساعة والكورنيش',
      area: 'دمياط',
      governorate: 'دمياط',
      lat: 31.4175,
      lng: 31.8144,
    ),
    EgyptianLocation(
      title: 'دمياط الجديدة — الموقف المركزي والمنطقة الصناعية',
      area: 'دمياط الجديدة',
      governorate: 'دمياط',
      lat: 31.4380,
      lng: 31.6620,
    ),

    // ----------------- مدن القناة وسيناء (Canal & Sinai) -----------------
    EgyptianLocation(
      title: 'بورسعيد — حي الشرق وبورفؤاد والمعدية',
      area: 'بورسعيد',
      governorate: 'بورسعيد',
      lat: 31.2653,
      lng: 32.3019,
    ),
    EgyptianLocation(
      title: 'الإسماعيلية — نمرة 6 والمحطة والجامعة',
      area: 'الإسماعيلية',
      governorate: 'الإسماعيلية',
      lat: 30.5965,
      lng: 32.2715,
    ),
    EgyptianLocation(
      title: 'فايد والقنطرة شرق وغرب',
      area: 'الإسماعيلية',
      governorate: 'الإسماعيلية',
      lat: 30.3280,
      lng: 32.2980,
    ),
    EgyptianLocation(
      title: 'السويس — ميدان الأربعين وحي السويس وبورتوفيق',
      area: 'السويس',
      governorate: 'السويس',
      lat: 29.9668,
      lng: 32.5498,
    ),
    EgyptianLocation(
      title: 'العين السخنة وبورتو السخنة',
      area: 'العين السخنة',
      governorate: 'السويس',
      lat: 29.6050,
      lng: 32.3250,
    ),
    EgyptianLocation(
      title: 'شرم الشيخ — خليج نعمة والسوق القديم والغرقانة',
      area: 'شرم الشيخ',
      governorate: 'جنوب سيناء',
      lat: 27.9158,
      lng: 34.3299,
    ),
    EgyptianLocation(
      title: 'دهب ونويبع وطابا ورأس سدر',
      area: 'جنوب سيناء',
      governorate: 'جنوب سيناء',
      lat: 28.5090,
      lng: 34.5130,
    ),
    EgyptianLocation(
      title: 'العريش وبئر العبد والشيخ زويد',
      area: 'شمال سيناء',
      governorate: 'شمال سيناء',
      lat: 31.1310,
      lng: 33.7980,
    ),

    // ----------------- البحر الأحمر والصعيد (Red Sea & Upper Egypt) -----------------
    EgyptianLocation(
      title: 'الغردقة — الممشى السياحي والدهار والميناء',
      area: 'الغردقة',
      governorate: 'البحر الأحمر',
      lat: 27.2579,
      lng: 33.8116,
    ),
    EgyptianLocation(
      title: 'الجونة وسفاجا ومرسى علم',
      area: 'البحر الأحمر',
      governorate: 'البحر الأحمر',
      lat: 27.3940,
      lng: 33.6780,
    ),
    EgyptianLocation(
      title: 'الفيوم — ميدان السواقي وجامعة الفيوم ووادي الريان',
      area: 'الفيوم',
      governorate: 'الفيوم',
      lat: 29.3084,
      lng: 30.8428,
    ),
    EgyptianLocation(
      title: 'بني سويف — ميدان المديرية والشارع الرياضي',
      area: 'بني سويف',
      governorate: 'بني سويف',
      lat: 29.0661,
      lng: 31.0994,
    ),
    EgyptianLocation(
      title: 'المنيا — كورنيش النيل وميدان بالاس وملوي',
      area: 'المنيا',
      governorate: 'المنيا',
      lat: 28.0871,
      lng: 30.7618,
    ),
    EgyptianLocation(
      title: 'أسيوط — ميدان المحطة وشارع النميس وجامعة أسيوط',
      area: 'أسيوط',
      governorate: 'أسيوط',
      lat: 27.1809,
      lng: 31.1837,
    ),
    EgyptianLocation(
      title: 'سوهاج — كورنيش النيل الشرقي والغربي وجامعة سوهاج',
      area: 'سوهاج',
      governorate: 'سوهاج',
      lat: 26.5591,
      lng: 31.6957,
    ),
    EgyptianLocation(
      title: 'قنا — ميدان الساعة ونجع حمادي وقوص',
      area: 'قنا',
      governorate: 'قنا',
      lat: 26.1551,
      lng: 32.7160,
    ),
    EgyptianLocation(
      title: 'الأقصر — معبد الأقصر والكرنك وطريق الكباش',
      area: 'الأقصر',
      governorate: 'الأقصر',
      lat: 25.6872,
      lng: 32.6396,
    ),
    EgyptianLocation(
      title: 'أسوان — كورنيش النيل والسد العالي وميدان المحطة',
      area: 'أسوان',
      governorate: 'أسوان',
      lat: 24.0889,
      lng: 32.8998,
    ),
    EgyptianLocation(
      title: 'الوادي الجديد — الخارجة والداخلة والفرافرة',
      area: 'الوادي الجديد',
      governorate: 'الوادي الجديد',
      lat: 25.4510,
      lng: 30.5470,
    ),
  ];

  /// Normalize Arabic text for resilient matching (e.g. أ, إ, آ -> ا; ة -> ه; ى -> ي)
  static String normalizeArabic(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll(RegExp(r'[\u064B-\u065F]'), ''); // Remove diacritics
  }

  /// Search locations across all of Egypt with ranking and fuzzy-fallback
  static List<EgyptianLocation> searchLocations(String query) {
    final clean = normalizeArabic(query);
    if (clean.isEmpty) return all;

    final exactMatches = <EgyptianLocation>[];
    final partialMatches = <EgyptianLocation>[];

    for (final loc in all) {
      final locTitleNorm = normalizeArabic(loc.title);
      final locAreaNorm = normalizeArabic(loc.area);
      final locGovNorm = normalizeArabic(loc.governorate);

      if (locTitleNorm.startsWith(clean) || locAreaNorm.startsWith(clean)) {
        exactMatches.add(loc);
      } else if (locTitleNorm.contains(clean) ||
          locAreaNorm.contains(clean) ||
          locGovNorm.contains(clean) ||
          clean.contains(locAreaNorm)) {
        partialMatches.add(loc);
      }
    }

    final results = [...exactMatches, ...partialMatches];
    return results;
  }

  /// Find matching Egyptian location or resolve to sensible coordinates anywhere in Egypt
  static EgyptianLocation resolveLocation(String query, {bool isDropoff = false}) {
    final clean = normalizeArabic(query);
    if (clean.isEmpty) {
      return isDropoff ? all[1] : all[0];
    }

    // 1. Direct match in Egyptian locations
    for (final loc in all) {
      final locTitleNorm = normalizeArabic(loc.title);
      final locAreaNorm = normalizeArabic(loc.area);
      final locGovNorm = normalizeArabic(loc.governorate);

      if (clean.contains(locAreaNorm) ||
          clean.contains(locGovNorm) ||
          locTitleNorm.contains(clean) ||
          locAreaNorm.contains(clean)) {
        return loc;
      }
    }

    // 2. Keyword heuristic for major regions in Egypt
    if (clean.contains('اسكندري') || clean.contains('سموح') || clean.contains('ميام')) {
      return all[20]; // Alex
    }
    if (clean.contains('منصور') || clean.contains('دقهلي')) {
      return all[32]; // Mansoura
    }
    if (clean.contains('طنت') || clean.contains('محله') || clean.contains('غربي')) {
      return all[29]; // Tanta
    }
    if (clean.contains('زقازيق') || clean.contains('شرقي') || clean.contains('عاشر')) {
      return all[35]; // Zagazig
    }
    if (clean.contains('اسماعيلي')) {
      return all[46]; // Ismailia
    }
    if (clean.contains('سويس') || clean.contains('سخن')) {
      return all[48]; // Suez
    }
    if (clean.contains('بورسعيد')) {
      return all[45]; // Port Said
    }
    if (clean.contains('اسوان') || clean.contains('نوب')) {
      return all[59]; // Aswan
    }
    if (clean.contains('اقصر')) {
      return all[58]; // Luxor
    }
    if (clean.contains('اسيوط')) {
      return all[55]; // Asyut
    }
    if (clean.contains('سوهاج')) {
      return all[56]; // Sohag
    }
    if (clean.contains('قنا')) {
      return all[57]; // Qena
    }
    if (clean.contains('منيا')) {
      return all[54]; // Minya
    }
    if (clean.contains('بني سويف')) {
      return all[53]; // Beni Suef
    }
    if (clean.contains('فيوم')) {
      return all[52]; // Fayoum
    }
    if (clean.contains('شرم') || clean.contains('سيناء') || clean.contains('دهب')) {
      return all[50]; // Sharm
    }
    if (clean.contains('غردق') || clean.contains('جون') || clean.contains('سفاج')) {
      return all[51]; // Hurghada
    }
    if (clean.contains('مطروح') || clean.contains('علمين') || clean.contains('ساحل')) {
      return all[25]; // North Coast / Matrouh
    }
    if (clean.contains('دمياط')) {
      return all[43]; // Damietta
    }
    if (clean.contains('بنها') || clean.contains('قليوب')) {
      return all[26]; // Banha
    }
    if (clean.contains('زايد') || clean.contains('اكتوبر')) {
      return all[14]; // Zayed / October
    }
    if (clean.contains('تجمع') || clean.contains('قاهره جديد')) {
      return all[1]; // New Cairo
    }

    // 3. Dynamic Egyptian coordinate derivation (within Egypt lat 24.0-31.5, lng 29.5-33.0)
    final hash = query.codeUnits.fold<int>(0, (prev, elem) => prev + elem);
    final latOffset = (hash % 100) / 1000.0;
    final lngOffset = ((hash ~/ 100) % 100) / 1000.0;

    final baseLat = isDropoff ? 30.0800 + latOffset : 29.9800 + latOffset;
    final baseLng = isDropoff ? 31.4200 + lngOffset : 31.2500 + lngOffset;

    return EgyptianLocation(
      title: query.trim(),
      area: 'نقطة في مصر',
      governorate: 'مصر',
      lat: (baseLat * 10000).round() / 10000,
      lng: (baseLng * 10000).round() / 10000,
    );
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
