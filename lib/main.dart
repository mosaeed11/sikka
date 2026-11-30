import 'package:flutter/material.dart';
import 'app.dart';
import 'core/config/supabase_config.dart';
import 'core/storage/app_preferences.dart';
import 'features/auth/logic/auth_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Local Storage & Preferences
  await AppPreferences.init();
  if (AppPreferences.savedUser != null) {
    AuthCubit.currentUserSession = AppPreferences.savedUser;
  }

  // Initialize Supabase backend connection
  await SupabaseConfig.initialize();

  runApp(const SikkaApp());
}
