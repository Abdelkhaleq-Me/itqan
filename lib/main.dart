import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/app/app.dart';
import 'package:itqan/core/env/app_env.dart';
import 'package:itqan/core/supabase/timeout_http_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Validate environment configuration passed via --dart-define-from-file=env.json
  AppEnv.validate();

  // Initialize Supabase client with 15s timeout
  await Supabase.initialize(
    url: AppEnv.supabaseUrl,
    publishableKey: AppEnv.supabaseAnonKey,
    httpClient: TimeoutHttpClient(timeout: const Duration(seconds: 15)),
  );

  runApp(const ProviderScope(child: ItqanApp()));
}
