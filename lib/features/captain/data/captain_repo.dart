import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import 'vehicle_model.dart';

/// Repository for Captain Applications and Vehicle Documents
class CaptainRepo {
  final SupabaseClient? _client;

  CaptainRepo({SupabaseClient? client})
      : _client = client ?? (SupabaseConfig.isInitialized ? SupabaseConfig.client : null);

  bool get isConnected => _client != null && SupabaseConfig.isInitialized;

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
      return VehicleModel(
        id: 'mock_v1',
        captainId: captainId,
        vehicleModel: 'نيسان صني ٢٠٢٢',
        licensePlate: 'س ك ة ٩ ٩ ٩',
        status: 'approved',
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
