import 'package:flutter_bloc/flutter_bloc.dart';
import 'passenger_home_state.dart';

class PassengerHomeCubit extends Cubit<PassengerHomeState> {
  PassengerHomeCubit() : super(const PassengerHomeState()) {
    loadHomeData();
  }

  /// Change bottom navigation index (0: الرئيسية, 1: رحلاتي, 2: الإشعارات, 3: حسابي)
  void changeNavIndex(int index) {
    emit(state.copyWith(currentNavIndex: index));
  }

  /// Update destination search query text
  void updateDestinationQuery(String query) {
    emit(state.copyWith(destinationQuery: query));
  }

  /// Select one of the quick destination chips (e.g., 'التجمع الخامس', 'القرية الذكية')
  void selectQuickDestination(String destination) {
    emit(state.copyWith(
      selectedQuickChip: destination,
      destinationQuery: destination,
    ));
  }

  /// Load initial mock / data for passenger home view
  void loadHomeData() {
    emit(state.copyWith(
      upcomingRide: const UpcomingRideInfo(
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
      ),
      previousRides: const [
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
      ],
    ));
  }
}
