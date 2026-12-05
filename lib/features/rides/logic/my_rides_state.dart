import 'package:equatable/equatable.dart';
import '../data/ride_model.dart';

enum MyRidesTab {
  upcoming,   // الحالية والقادمة
  completed,  // السابقة والمنتهية
}

class MyRidesState extends Equatable {
  final MyRidesTab selectedTab;
  final List<RideModel> upcomingRides;
  final List<RideModel> completedRides;
  final bool isCaptain;
  final bool isLoading;
  final String? message;

  const MyRidesState({
    this.selectedTab = MyRidesTab.upcoming,
    this.upcomingRides = const [],
    this.completedRides = const [],
    this.isCaptain = false,
    this.isLoading = false,
    this.message,
  });

  List<RideModel> get currentList =>
      selectedTab == MyRidesTab.upcoming ? upcomingRides : completedRides;

  MyRidesState copyWith({
    MyRidesTab? selectedTab,
    List<RideModel>? upcomingRides,
    List<RideModel>? completedRides,
    bool? isCaptain,
    bool? isLoading,
    String? message,
  }) {
    return MyRidesState(
      selectedTab: selectedTab ?? this.selectedTab,
      upcomingRides: upcomingRides ?? this.upcomingRides,
      completedRides: completedRides ?? this.completedRides,
      isCaptain: isCaptain ?? this.isCaptain,
      isLoading: isLoading ?? this.isLoading,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
        selectedTab,
        upcomingRides,
        completedRides,
        isCaptain,
        isLoading,
        message,
      ];
}
