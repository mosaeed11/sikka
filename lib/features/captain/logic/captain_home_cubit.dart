import 'package:flutter_bloc/flutter_bloc.dart';
import 'captain_home_state.dart';

/// Cubit for Screen 05: Captain Home (أهلاً بيك يا كابتن)
class CaptainHomeCubit extends Cubit<CaptainHomeState> {
  CaptainHomeCubit() : super(const CaptainHomeState());

  /// Switch bottom navigation tab
  void selectNavTab(int index) {
    emit(state.copyWith(selectedNavIndex: index));
  }

  /// Toggle Captain's operational online/offline status
  void toggleOnlineStatus() {
    emit(state.copyWith(isOnline: !state.isOnline));
  }

  /// Dismiss or handle the incoming live pending request
  void dismissPendingRequest() {
    emit(state.copyWith(pendingRequest: () => null));
  }
}
