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

  /// Submit captain verification and vehicle application
  Future<VehicleModel> submitApplication(VehicleModel vehicle) async {
    if (!isConnected) {
      debugPrint('ℹ️ CaptainRepo: submitApplication running in offline mode');
      return vehicle;
    }

    try {
      final response = await _client!
          .from('captain_vehicles')
          .upsert(vehicle.toMap(), onConflict: 'captain_id')
          .select()
          .single();

      return VehicleModel.fromMap(response);
    } catch (e) {
      debugPrint('Error in CaptainRepo.submitApplication: $e');
      return vehicle;
    }
  }

  /// Fetch captain's vehicle and verification status
  Future<VehicleModel?> getMyVehicle(String captainId) async {
    if (!isConnected) {
      final savedUser = AppPreferences.getUser();
      final isVerified = savedUser != null && savedUser.id == captainId && savedUser.isCaptainVerified;
      return VehicleModel(
        id: 'veh_$captainId',
        captainId: captainId,
        vehicleModel: 'بيانات المركبة',
        licensePlate: 'س ك ة',
        status: isVerified ? 'approved' : 'pending',
      );
    }

    try {
      final response = await _client!
          .from('captain_vehicles')
          .select()
          .eq('captain_id', captainId)
          .maybeSingle();

      if (response == null) return null;
      return VehicleModel.fromMap(response);
    } catch (e) {
      debugPrint('Error in CaptainRepo.getMyVehicle: $e');
      return null;
    }
  }
}
