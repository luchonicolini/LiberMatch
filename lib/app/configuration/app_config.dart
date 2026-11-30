import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';

/// Application environments recognized by the foundation.
enum AppEnvironment {
  development('development'),
  production('production');

  const AppEnvironment(this.label);

  final String label;

  static AppEnvironment fromLabel(String value) {
    final normalized = value.trim().toLowerCase();

    for (final environment in values) {
      if (environment.label == normalized) {
        return environment;
      }
    }

    throw ConfigurationException(
      'Unsupported APP_ENV "$value". Expected one of: '
      '${values.map((environment) => environment.label).join(', ')}.',
    );
  }
}

/// Validated, application-wide configuration.
@immutable
class AppConfig {
  const AppConfig({required this.environment});

  /// Reads configuration supplied with `--dart-define`.
  ///
  /// `APP_ENV` defaults to `development` so local runs need no extra setup.
  /// Production builds must set `APP_ENV=production`.
  factory AppConfig.fromEnvironment() {
    const appEnv = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'development',
    );

    return AppConfig.fromValues(appEnv: appEnv);
  }

  /// Builds a configuration from explicit values, which keeps validation
  /// testable without relying on compile-time defines.
  factory AppConfig.fromValues({required String appEnv}) {
    return AppConfig(environment: AppEnvironment.fromLabel(appEnv));
  }

  final AppEnvironment environment;

  bool get isDevelopment => environment == AppEnvironment.development;

  bool get isProduction => environment == AppEnvironment.production;
}
