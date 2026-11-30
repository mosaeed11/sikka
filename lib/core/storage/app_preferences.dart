import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/auth/data/user_model.dart';

/// Centralized local persistent storage for Sikka (Onboarding, User Session, Settings)
class AppPreferences {
  static const String _keyOnboardingCompleted = 'sikka_onboarding_completed';
  static const String _keySavedUser = 'sikka_saved_user_session';
  static const String _keySeason = 'sikka_pricing_season';

  static SharedPreferences? _prefs;

  /// Initialize SharedPreferences instance
  static Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      // In offline/test environments where SharedPreferences isn't mocked yet
    }
  }

  /// Optional injector for testing
  static void setMockPreferences(SharedPreferences prefs) {
    _prefs = prefs;
  }

  /// Whether onboarding has been completed
  static bool get isOnboardingCompleted {
    try {
      return _prefs?.getBool(_keyOnboardingCompleted) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Mark onboarding as completed
  static Future<bool> setOnboardingCompleted(bool value) async {
    try {
      if (_prefs == null) await init();
      return await _prefs?.setBool(_keyOnboardingCompleted, value) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Get currently saved user session
  static UserModel? get savedUser {
    try {
      final rawJson = _prefs?.getString(_keySavedUser);
      if (rawJson == null || rawJson.isEmpty) return null;
      final map = jsonDecode(rawJson) as Map<String, dynamic>;
      return UserModel.fromMap(map);
    } catch (_) {
      return null;
    }
  }

  /// Alias for savedUser
  static UserModel? getUser() => savedUser;

  /// Check whether user is logged in
  static bool get isLoggedIn => savedUser != null;

  /// Save or update user session
  static Future<bool> saveUser(UserModel user) async {
    try {
      if (_prefs == null) await init();
      final jsonStr = jsonEncode(user.toMap());
      return await _prefs?.setString(_keySavedUser, jsonStr) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Clear user session upon logout (onboarding status remains preserved)
  static Future<bool> clearUser() async {
    try {
      if (_prefs == null) await init();
      return await _prefs?.remove(_keySavedUser) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Preferred season for pricing (defaults to 'winter' or 'summer')
  static String get season {
    try {
      return _prefs?.getString(_keySeason) ?? 'winter';
    } catch (_) {
      return 'winter';
    }
  }

  /// Set preferred season
  static Future<bool> setSeason(String season) async {
    try {
      if (_prefs == null) await init();
      return await _prefs?.setString(_keySeason, season) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Reset all preferences (useful for testing or full app wipe)
  static Future<void> resetAll() async {
    try {
      if (_prefs == null) await init();
      await _prefs?.clear();
    } catch (_) {}
  }
}
