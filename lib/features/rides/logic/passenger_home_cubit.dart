import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/rides_repo.dart';
import 'passenger_home_state.dart';

class PassengerHomeCubit extends Cubit<PassengerHomeState> {
  final RidesRepo _ridesRepo;

  PassengerHomeCubit({RidesRepo? ridesRepo})
      : _ridesRepo = ridesRepo ?? RidesRepo(),
        super(const PassengerHomeState()) {
    loadHomeData();
  }

  static const UpcomingRideInfo _defaultUpcomingRide = UpcomingRideInfo(
    id: 'ride_cairo_101',
    captainName: 'كابتن محمود عادل',
    captainPhone: '01012345678',
    captainRating: '٤.٩',
    carModel: 'هيونداي إلنترا CN7',
    carColor: 'فضي ميتاليك',
    carPlate: 'أ ب ج ٥٤٣٢',
    departureTime: '٠٨:٣٠ ص (بعد ٢٥ دقيقة)',
    from: 'ميدان الحرية، المعادي',
    to: 'كونكورد بلازا، التسعين الجنوبي، التجمع الخامس',
    fare: 45,
    status: 'مؤكدة',
  );

  static const List<PreviousRideInfo> _defaultPreviousRides = [
    PreviousRideInfo(
      destination: 'القرية الذكية، طريق مصر إسكندرية الصحراوي',
      date: 'أمس، ٠٩:١٥ ص',
      fare: 65,
      captainName: 'كابتن عمرو كمال',
    ),
    PreviousRideInfo(
      destination: 'مطار القاهرة الدولي (مبنى الركاب ٣)',
      date: '١٤ مايو، ٠٦:٤٥ م',
      fare: 80,
      captainName: 'كابتن شريف عثمان',
    ),
  ];

  /// Change bottom navigation index (0: الرئيسية, 1: رحلاتي, 2: الإشعارات, 3: حسابي)
  void changeNavIndex(int index) {
    emit(state.copyWith(currentNavIndex: index));
  }

  /// Update pickup starting point query text
  void updatePickupQuery(String query) {
    emit(state.copyWith(pickupQuery: query));
  }

  /// Update destination search query text
  void updateDestinationQuery(String query) {
    emit(state.copyWith(destinationQuery: query));
  }

  /// Swap pickup and destination locations
  void swapQueries() {
    final currentPickup = state.pickupQuery;
    final currentDest = state.destinationQuery.isEmpty ? 'التجمع الخامس — كونكورد بلازا' : state.destinationQuery;
    emit(state.copyWith(
      pickupQuery: currentDest,
      destinationQuery: currentPickup,
    ));
  }

  /// Select one of the quick destination chips (e.g., 'التجمع الخامس', 'القرية الذكية')
  void selectQuickDestination(String destination) {
    emit(state.copyWith(
      selectedQuickChip: destination,
      destinationQuery: destination,
    ));
  }

  /// Load initial preview data for passenger home view
  void loadHomeData() {
    emit(state.copyWith(
      isLoading: false,
      upcomingRide: _defaultUpcomingRide,
      previousRides: _defaultPreviousRides,
    ));
  }

  /// Fetch live data from Supabase backend
  Future<void> fetchLiveRides() async {
    emit(state.copyWith(isLoading: true));
    try {
      final rides = await _ridesRepo.searchRides();
      if (rides.isNotEmpty) {
        final firstRide = rides.first;
        final hour = firstRide.departureTime.hour;
        final minute = firstRide.departureTime.minute.toString().padLeft(2, '0');
        final period = hour >= 12 ? 'م' : 'ص';
        final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

        emit(state.copyWith(
          isLoading: false,
          upcomingRide: UpcomingRideInfo(
            id: firstRide.id,
            captainName: firstRide.captainName,
            captainPhone: '01012345678',
            captainRating: firstRide.captainRating.toStringAsFixed(1),
            carModel: 'هيونداي إلنترا CN7',
            carColor: 'فضي ميتاليك',
            carPlate: 'أ ب ج ٥٤٣٢',
            departureTime: '$displayHour:$minute $period',
            from: firstRide.pickupTitle,
            to: firstRide.dropoffTitle,
            fare: firstRide.seatPrice.round(),
            status: 'مؤكدة',
          ),
          previousRides: _defaultPreviousRides,
        ));
      } else {
        emit(state.copyWith(isLoading: false));
      }
    } catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }
}
