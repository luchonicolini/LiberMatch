import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_config.dart';

/// Application-wide configuration.
///
/// `bootstrap` overrides this provider with a validated instance. The default
/// keeps tests and local runs working without a container override.
final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.fromEnvironment();
});
