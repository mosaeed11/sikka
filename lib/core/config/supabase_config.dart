import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Configuration for Supabase Backend
/// Project ID: lnzmrhummzfehuijkbuw
class SupabaseConfig {
  static const String projectId = 'lnzmrhummzfehuijkbuw';
  static const String url = 'https://lnzmrhummzfehuijkbuw.supabase.co';

  /// Publishable / Anon public key from Supabase Dashboard > Project Settings > API
  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_J7FLDnI7UZKnKri4YugMjQ_F4brqxUp',
  );

  static bool _isInitialized = false;

  /// Check whether Supabase client has been successfully initialized
  static bool get isInitialized => _isInitialized;

  /// Current authenticated user ID or null if unauthenticated or uninitialized
  static String? get currentUserId {
    if (!_isInitialized) return null;
    return Supabase.instance.client.auth.currentUser?.id;
  }

  /// Get the active Supabase client instance
  static SupabaseClient get client {
    if (!_isInitialized) {
      throw StateError(
        'Supabase is not initialized. Call SupabaseConfig.initialize() first.',
      );
    }
    return Supabase.instance.client;
  }

  /// Initialize Supabase gracefully with error handling
  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      if (anonKey.isEmpty) {
        throw ArgumentError(
          'SUPABASE_ANON_KEY is not set. Define the environment variable SUPABASE_ANON_KEY before running the app.\n'
          'Example: flutter run --dart-define=SUPABASE_ANON_KEY=your_key_here',
        );
      }
      await Supabase.initialize(
        url: url,
        // ignore: deprecated_member_use
        anonKey: anonKey,
        debug: kDebugMode,
      );
      _isInitialized = true;
      debugPrint('✓ Supabase successfully connected to: $url');
    } catch (e) {
      debugPrint('⚠️ Supabase initialization warning (running in offline/preview mode): $e');
      _isInitialized = false;
    }
  }
}
