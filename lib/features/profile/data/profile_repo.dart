import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import '../../auth/data/user_model.dart';

/// Repository for User Profile and Settings
class ProfileRepo {
  final SupabaseClient? _client;

  ProfileRepo({SupabaseClient? client})
      : _client = client ?? (SupabaseConfig.isInitialized ? SupabaseConfig.client : null);

  bool get isConnected => _client != null && SupabaseConfig.isInitialized;

  /// Update user profile details
  Future<UserModel> updateProfile({
    required String userId,
    String? fullName,
    String? phone,
    String? avatarUrl,
  }) async {
    if (!isConnected) {
      return UserModel(
        id: userId,
        fullName: fullName ?? 'مستخدم سِكّة',
        phone: phone,
        avatarUrl: avatarUrl,
      );
    }

    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (fullName != null) updates['full_name'] = fullName;
      if (phone != null) updates['phone'] = phone;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

      final response = await _client!
          .from('profiles')
          .update(updates)
          .eq('id', userId)
          .select()
          .single();

      return UserModel.fromMap(response);
    } catch (e) {
      debugPrint('Error in ProfileRepo.updateProfile: $e');
      rethrow;
    }
  }
}
