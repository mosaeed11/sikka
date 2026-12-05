import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/storage/app_preferences.dart';
import 'vehicle_model.dart';

/// Repository for Captain Applications and Vehicle Documents
class CaptainRepo {
  final SupabaseClient? _client;

  CaptainRepo({SupabaseClient? client})
      : _client = client ?? (SupabaseConfig.isInitialized ? SupabaseConfig.client : null);

  bool get isConnected => _client != null && SupabaseConfig.isInitialized;

  /// Check whether captain account is verified and approved by Sikka administration
  Future<bool> isCaptainVerified(String captainId) async {
    if (captainId.isEmpty) return false;

    if (isConnected) {
      try {
        final vehicleRes = await _client!
            .from('captain_vehicles')
            .select('status')
            .eq('captain_id', captainId)
            .maybeSingle();

        if (vehicleRes != null && vehicleRes['status'] == 'approved') {
          return true;
        }

        final profileRes = await _client
            .from('profiles')
            .select('role, status, is_captain_verified, captain_status')
            .eq('id', captainId)
            .maybeSingle();

        if (profileRes != null) {
          if (profileRes['is_captain_verified'] == true ||
              profileRes['captain_status'] == 'approved' ||
              (profileRes['role'] == 'captain' && profileRes['status'] == 'approved')) {
            return true;
          }
        }
        return false;
      } catch (e) {
        debugPrint('Error in CaptainRepo.isCaptainVerified: $e');
      }
    }

    // Check active saved user session
    final savedUser = AppPreferences.getUser();
    if (savedUser != null && savedUser.id == captainId) {
      return savedUser.isCaptainVerified || savedUser.captainStatus == 'approved';
    }

    return false;
  }

  static final Map<String, VehicleModel> _sessionVehicles = {};

  /// Submit captain verification and vehicle application
  Future<VehicleModel> submitApplication(VehicleModel vehicle) async {
    _sessionVehicles[vehicle.captainId] = vehicle;
    if (!isConnected) {
      debugPrint('ℹ️ CaptainRepo: submitApplication saved locally (offline mode)');
      return vehicle;
    }

    try {
      final response = await _client!
          .from('captain_vehicles')
          .upsert(vehicle.toMap(), onConflict: 'captain_id')
          .select()
          .single();

      final saved = VehicleModel.fromMap(response);
      _sessionVehicles[vehicle.captainId] = saved;
      return saved;
    } catch (e) {
      debugPrint('Error in CaptainRepo.submitApplication: $e');
      return vehicle;
    }
  }

  /// Fetch captain's vehicle and verification status from Supabase
  Future<VehicleModel?> getMyVehicle(String captainId) async {
    if (captainId.isEmpty) return null;

    if (!isConnected) {
      return _sessionVehicles[captainId];
    }

    try {
      final response = await _client!
          .from('captain_vehicles')
          .select()
          .eq('captain_id', captainId)
          .maybeSingle();

      if (response == null) return _sessionVehicles[captainId];
      final vehicle = VehicleModel.fromMap(response);
      _sessionVehicles[captainId] = vehicle;
      return vehicle;
    } catch (e) {
      debugPrint('Error in CaptainRepo.getMyVehicle: $e');
      return _sessionVehicles[captainId];
    }
  }
}
