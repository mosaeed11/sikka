import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/services/road_routing_service.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/utils/egyptian_locations.dart';
import '../../../core/utils/validators.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../captain/data/captain_repo.dart';
import '../data/ride_model.dart';
import '../data/rides_repo.dart';
import 'create_ride_state.dart';

/// Cubit for Screen 06: Create Ride (اعمل رحلة - نشر مسار جديد)
class CreateRideCubit extends Cubit<CreateRideState> {
  final RidesRepo _ridesRepo;
  final CaptainRepo _captainRepo;
  final RoadRoutingService _routingService;

  CreateRideCubit({
    RidesRepo? ridesRepo,
    CaptainRepo? captainRepo,
    RoadRoutingService? routingService,
  })  : _ridesRepo = ridesRepo ?? RidesRepo(),
        _captainRepo = captainRepo ?? CaptainRepo(),
        _routingService = routingService ?? RoadRoutingService.instance,
        super(CreateRideState()) {
    _initInitialRoute();
    _loadCaptainVehicle();
  }

  Future<void> _loadCaptainVehicle() async {
    final user = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
    final uid = user?.id ?? SupabaseConfig.currentUserId;
    if (uid == null || uid.isEmpty) return;

    final vehicle = await _captainRepo.getMyVehicle(uid);
    if (!isClosed && vehicle != null) {
      emit(state.copyWith(
        vehicleModel: vehicle.vehicleModel,
        vehicleColor: vehicle.vehicleColor,
        vehiclePlate: vehicle.licensePlate,
      ));
    }
  }

  void _initInitialRoute() {
    final start = LatLng(state.pickupLat, state.pickupLng);
    final end = LatLng(state.dropoffLat, state.dropoffLng);
    final fallback = _routingService.generateFallbackRoadRoute(start, end);
    emit(state.copyWith(routePoints: fallback.points));

    _routingService.getRoadRoute(start, end).then((live) {
      if (!isClosed) {
        emit(state.copyWith(routePoints: live.points));
      }
    }).catchError((_) {});
  }

  /// Toggle scheduled vs instant timing mode
  void setScheduled(bool isScheduled) {
    emit(state.copyWith(isScheduled: isScheduled));
  }

  /// Set planned departure time
  void setTime(TimeOfDay time) {
    emit(state.copyWith(selectedTime: time));
  }

  /// Set planned departure date
  void setDate(DateTime date) {
    emit(state.copyWith(selectedDate: date));
  }

  /// Update pickup location
  void setPickupLocation(String title, [double? lat, double? lng]) {
    final loc = EgyptianLocations.resolveLocation(title, isDropoff: false);
    final pLat = lat ?? loc.lat;
    final pLng = lng ?? loc.lng;

    final start = LatLng(pLat, pLng);
    final end = LatLng(state.dropoffLat, state.dropoffLng);
    final fallback = _routingService.generateFallbackRoadRoute(start, end);
    final suggestedFare = EgyptianLocations.calculateSuggestedFare(fallback.distanceKm);

    emit(state.copyWith(
      pickupTitle: title,
      pickupLat: pLat,
      pickupLng: pLng,
      seatFare: suggestedFare,
      routePoints: fallback.points,
    ));

    _routingService.getRoadRoute(start, end).then((live) {
      if (!isClosed && state.pickupLat == pLat && state.pickupLng == pLng) {
        emit(state.copyWith(
          routePoints: live.points,
          seatFare: EgyptianLocations.calculateSuggestedFare(live.distanceKm),
        ));
      }
    }).catchError((_) {});
  }

  /// Update dropoff location
  void setDropoffLocation(String title, [double? lat, double? lng]) {
    final loc = EgyptianLocations.resolveLocation(title, isDropoff: true);
    final dLat = lat ?? loc.lat;
    final dLng = lng ?? loc.lng;

    final start = LatLng(state.pickupLat, state.pickupLng);
    final end = LatLng(dLat, dLng);
    final fallback = _routingService.generateFallbackRoadRoute(start, end);
    final suggestedFare = EgyptianLocations.calculateSuggestedFare(fallback.distanceKm);

    emit(state.copyWith(
      dropoffTitle: title,
      dropoffLat: dLat,
      dropoffLng: dLng,
      seatFare: suggestedFare,
      routePoints: fallback.points,
    ));

    _routingService.getRoadRoute(start, end).then((live) {
      if (!isClosed && state.dropoffLat == dLat && state.dropoffLng == dLng) {
        emit(state.copyWith(
          routePoints: live.points,
          seatFare: EgyptianLocations.calculateSuggestedFare(live.distanceKm),
        ));
      }
    }).catchError((_) {});
  }

  /// Set custom fare per seat
  void setSeatFare(int fare) {
    if (fare <= 0) return;
    emit(state.copyWith(seatFare: fare));
  }

  /// Increment available seats count (up to 4)
  void incrementSeats() {
    if (state.availableSeats < 4) {
      emit(state.copyWith(availableSeats: state.availableSeats + 1));
    }
  }

  /// Decrement available seats count (min 1)
  void decrementSeats() {
    if (state.availableSeats > 1) {
      emit(state.copyWith(availableSeats: state.availableSeats - 1));
    }
  }

  /// Toggle acceptance of cash payment
  void toggleAcceptCash() {
    emit(state.copyWith(acceptCash: !state.acceptCash));
  }

  /// Toggle acceptance of Sikka wallet payment
  void toggleAcceptWallet() {
    emit(state.copyWith(acceptWallet: !state.acceptWallet));
  }

  /// Publish ride request and save to dynamic repository + Supabase
  Future<RideModel> publishRide({
    String? captainId,
    String? pickupTitle,
    double? pickupLat,
    double? pickupLng,
    String? dropoffTitle,
    double? dropoffLat,
    double? dropoffLng,
  }) async {
    final pTitle = pickupTitle ?? state.pickupTitle;
    final dTitle = dropoffTitle ?? state.dropoffTitle;
    final validationError = Validators.validateEndpoints(pTitle, dTitle) ??
        Validators.validateSeatCount(state.availableSeats) ??
        Validators.validateFare(state.seatFare);

    if (validationError != null) {
      emit(state.copyWith(isLoading: false));
      throw ArgumentError(validationError);
    }

    emit(state.copyWith(isLoading: true));

    final departureDateTime = DateTime(
      state.selectedDate.year,
      state.selectedDate.month,
      state.selectedDate.day,
      state.selectedTime.hour,
      state.selectedTime.minute,
    );

    final currentCaptain = AuthCubit.currentUserSession ?? AppPreferences.savedUser;
    final activeCaptainId = captainId ??
        SupabaseConfig.currentUserId ??
        currentCaptain?.id ??
        '';
    final activeCaptainName = currentCaptain?.fullName ?? 'كابتن سِكّة';
    final activeRating = currentCaptain?.rating ?? 4.9;

    final ride = RideModel(
      id: 'ride_${DateTime.now().millisecondsSinceEpoch}',
      captainId: activeCaptainId,
      captainName: activeCaptainName,
      captainRating: activeRating,
      carModel: state.vehicleModel,
      carColor: state.vehicleColor,
      carPlate: state.vehiclePlate,
      pickupTitle: pickupTitle ?? state.pickupTitle,
      pickupLat: pickupLat ?? state.pickupLat,
      pickupLng: pickupLng ?? state.pickupLng,
      dropoffTitle: dropoffTitle ?? state.dropoffTitle,
      dropoffLat: dropoffLat ?? state.dropoffLat,
      dropoffLng: dropoffLng ?? state.dropoffLng,
      departureTime: departureDateTime,
      isScheduled: state.isScheduled,
      totalSeats: state.availableSeats,
      availableSeats: state.availableSeats,
      seatPrice: state.seatFare.toDouble(),
      acceptCash: state.acceptCash,
      acceptWallet: state.acceptWallet,
      notes: state.acceptCash && state.acceptWallet
          ? 'كاش أو محفظة سِكّة'
          : (state.acceptCash ? 'كاش فقط' : 'محفظة فقط'),
      status: 'scheduled',
    );

    try {
      final created = await _ridesRepo.createRide(ride);
      emit(state.copyWith(
        isLoading: false,
        isRidePublished: true,
      ));
      return created;
    } catch (_) {
      emit(state.copyWith(
        isLoading: false,
        isRidePublished: true,
      ));
      return ride;
    }
  }

  /// Reset publication status after modal dismissal
  void resetPublishStatus() {
    emit(state.copyWith(isRidePublished: false));
  }
}
