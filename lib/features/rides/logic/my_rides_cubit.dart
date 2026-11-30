import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/ride_model.dart';
import '../data/rides_repo.dart';
import 'my_rides_state.dart';

class MyRidesCubit extends Cubit<MyRidesState> {
  final RidesRepo _ridesRepo;
  RidesRepo get ridesRepo => _ridesRepo;

  MyRidesCubit({RidesRepo? ridesRepo})
      : _ridesRepo = ridesRepo ?? RidesRepo(),
        super(
          MyRidesState(
            upcomingRides: [
              RideModel(
                id: 'ride_active_01',
                captainId: 'captain_01',
                captainName: 'أحمد محمد',
                captainAvatar: null,
                captainRating: 4.9,
                pickupTitle: 'محطة مترو المعادي (شارع النصر)',
                pickupLat: 29.9600,
                pickupLng: 31.2580,
                dropoffTitle: 'ميدان التحرير، وسط البلد',
                dropoffLat: 30.0444,
                dropoffLng: 31.2357,
                departureTime: DateTime.now().add(const Duration(minutes: 15)),
                seatPrice: 45.0,
                availableSeats: 1,
                totalSeats: 3,
                status: 'ongoing',
              ),
              RideModel(
                id: 'ride_upcoming_02',
                captainId: 'captain_02',
                captainName: 'محمود حسن',
                captainAvatar: null,
                captainRating: 4.85,
                pickupTitle: 'ميدان الحجاز، مصر الجديدة',
                pickupLat: 30.1020,
                pickupLng: 31.3410,
                dropoffTitle: 'القرية الذكية، الشيخ زايد',
                dropoffLat: 30.0750,
                dropoffLng: 31.0200,
                departureTime: DateTime.now().add(const Duration(hours: 18)),
                seatPrice: 65.0,
                availableSeats: 2,
                totalSeats: 3,
                status: 'scheduled',
              ),
            ],
            completedRides: [
              RideModel(
                id: 'ride_done_01',
                captainId: 'captain_03',
                captainName: 'طارق عبد الله',
                captainAvatar: null,
                captainRating: 4.95,
                pickupTitle: 'عباس العقاد، مدينة نصر',
                pickupLat: 30.0600,
                pickupLng: 31.3400,
                dropoffTitle: 'شارع التسعين الشمالي، التجمع الخامس',
                dropoffLat: 30.0300,
                dropoffLng: 31.4700,
                departureTime: DateTime.now().subtract(const Duration(days: 1)),
                seatPrice: 40.0,
                availableSeats: 0,
                totalSeats: 3,
                status: 'completed',
              ),
              RideModel(
                id: 'ride_done_02',
                captainId: 'captain_04',
                captainName: 'سامح مصطفى',
                captainAvatar: null,
                captainRating: 4.8,
                pickupTitle: 'ميدان الدقي',
                pickupLat: 30.0380,
                pickupLng: 31.2120,
                dropoffTitle: 'المهندسين، شارع جامعة الدول',
                dropoffLat: 30.0520,
                dropoffLng: 31.2010,
                departureTime: DateTime.now().subtract(const Duration(days: 3)),
                seatPrice: 30.0,
                availableSeats: 0,
                totalSeats: 3,
                status: 'completed',
              ),
            ],
          ),
        );

  /// Change active tab
  void selectTab(MyRidesTab tab) {
    emit(state.copyWith(selectedTab: tab));
  }

  /// Cancel upcoming ride
  void cancelRide(String rideId) {
    final updatedUpcoming = state.upcomingRides.where((r) => r.id != rideId).toList();
    emit(state.copyWith(
      upcomingRides: updatedUpcoming,
      message: 'تم إلغاء الرحلة بنجاح',
    ));
  }
}
