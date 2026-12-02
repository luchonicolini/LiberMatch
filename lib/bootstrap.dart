import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/bootstrap_failure_app.dart';
import 'app/configuration/app_config.dart';
import 'app/configuration/app_config_provider.dart';
import 'core/errors/app_exception.dart';
import 'core/logging/app_logger.dart';

/// Starts LiberMatch.
///
/// Configuration is validated before the app is mounted. Everything runs inside
/// a guarded zone so uncaught asynchronous errors are logged instead of being
/// silently ignored.
Future<void> bootstrap() async {
  await runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (details) {
        AppLogger.error(
          'Flutter framework error',
          error: details.exception,
          stackTrace: details.stack,
        );
        FlutterError.presentError(details);
      };

      try {
        final config = await initializeApp();

        runApp(
          ProviderScope(
            overrides: [appConfigProvider.overrideWithValue(config)],
            child: const LiberMatchApp(),
          ),
        );
      } catch (error, stackTrace) {
        AppLogger.error(
          'Application bootstrap failed',
          error: error,
          stackTrace: stackTrace,
        );
        runApp(const BootstrapFailureApp());
      }
    },
    (error, stackTrace) {
      AppLogger.error(
        'Uncaught asynchronous error',
        error: error,
        stackTrace: stackTrace,
      );
    },
  );
}

/// Validates and returns the application configuration.
///
/// Exposed separately from [bootstrap] so startup configuration can be tested
/// without calling `runApp`.
Future<AppConfig> initializeApp() async {
  final config = AppConfig.fromEnvironment();
  AppLogger.debug('Starting LiberMatch (${config.environment.label}).');

  if (config.isProduction && !config.hasSupabaseConfig) {
    throw const ConfigurationException(
      'Production builds require SUPABASE_URL and SUPABASE_ANON_KEY.',
    );
  }

  if (config.hasSupabaseConfig) {
    await Supabase.initialize(
      url: config.supabaseUrl,
      publishableKey: config.supabaseAnonKey,
    );
    AppLogger.debug('Supabase client initialized.');
  }

  return config;
}
