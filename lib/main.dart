import 'package:flutter/material.dart';
import 'app.dart';
import 'core/config/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase backend connection
  await SupabaseConfig.initialize();

  runApp(const SikkaApp());
}
