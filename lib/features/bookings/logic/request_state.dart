import 'package:equatable/equatable.dart';

enum RequestBookingStatus {
  initial,
  sending,
  pending,
  accepted,
  rejected,
  expired,
  cancelled,
}

class RequestState extends Equatable {
  final RequestBookingStatus status;
  final int secondsRemaining;
  final String? requestId;
  final String rideId;
  final String captainName;
  final String captainPhone;
  final double captainRating;
  final String carModel;
  final String carColor;
  final String carPlate;
  final String pickupTitle;
  final double pickupLat;
  final double pickupLng;
  final String dropoffTitle;
  final double dropoffLat;
  final double dropoffLng;
  final String departureTime;
  final int seatsBooked;
  final double totalFare;
  final String paymentMethod;
  final String? errorMessage;

  const RequestState({
    this.status = RequestBookingStatus.pending,
    this.secondsRemaining = 10,
    this.requestId,
    this.rideId = 'ride_1',
    this.captainName = 'كابتن سِكّة',
    this.captainPhone = '01012345678',
    this.captainRating = 4.9,
    this.carModel = 'هيونداي إلنترا 2022',
    this.carColor = 'فضي ميتاليك',
    this.carPlate = 'أ ب ج ٥٤٣٢',
    this.pickupTitle = 'محطة مترو المعادي (شارع ٩)',
    this.pickupLat = 29.9600,
    this.pickupLng = 31.2580,
    this.dropoffTitle = 'التجمع الخامس (شارع التسعين الجنوبي)',
    this.dropoffLat = 30.0150,
    this.dropoffLng = 31.4250,
    this.departureTime = '٠٨:٣٠ ص',
    this.seatsBooked = 1,
    this.totalFare = 45.0,
    this.paymentMethod = 'cash',
    this.errorMessage,
  });

  bool get isPending => status == RequestBookingStatus.pending;
  bool get isAccepted => status == RequestBookingStatus.accepted;
  bool get isRejected => status == RequestBookingStatus.rejected;
  bool get isExpired => status == RequestBookingStatus.expired;
  bool get isCancelled => status == RequestBookingStatus.cancelled;

  RequestState copyWith({
    RequestBookingStatus? status,
    int? secondsRemaining,
    String? requestId,
    String? rideId,
    String? captainName,
    String? captainPhone,
    double? captainRating,
    String? carModel,
    String? carColor,
    String? carPlate,
    String? pickupTitle,
    double? pickupLat,
    double? pickupLng,
    String? dropoffTitle,
    double? dropoffLat,
    double? dropoffLng,
    String? departureTime,
    int? seatsBooked,
    double? totalFare,
    String? paymentMethod,
    String? errorMessage,
  }) {
    return RequestState(
      status: status ?? this.status,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      requestId: requestId ?? this.requestId,
      rideId: rideId ?? this.rideId,
      captainName: captainName ?? this.captainName,
      captainPhone: captainPhone ?? this.captainPhone,
      captainRating: captainRating ?? this.captainRating,
      carModel: carModel ?? this.carModel,
      carColor: carColor ?? this.carColor,
      carPlate: carPlate ?? this.carPlate,
      pickupTitle: pickupTitle ?? this.pickupTitle,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      dropoffTitle: dropoffTitle ?? this.dropoffTitle,
      dropoffLat: dropoffLat ?? this.dropoffLat,
      dropoffLng: dropoffLng ?? this.dropoffLng,
      departureTime: departureTime ?? this.departureTime,
      seatsBooked: seatsBooked ?? this.seatsBooked,
      totalFare: totalFare ?? this.totalFare,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        secondsRemaining,
        requestId,
        rideId,
        captainName,
        captainPhone,
        captainRating,
        carModel,
        carColor,
        carPlate,
        pickupTitle,
        pickupLat,
        pickupLng,
        dropoffTitle,
        dropoffLat,
        dropoffLng,
        departureTime,
        seatsBooked,
        totalFare,
        paymentMethod,
        errorMessage,
      ];
}
