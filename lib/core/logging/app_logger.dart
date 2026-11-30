import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Minimal debug logger for the foundation.
///
/// Never pass passwords, tokens, profile data or other sensitive values to
/// these methods. A production observability strategy is still pending.
abstract final class AppLogger {
  static const _name = 'LiberMatch';

  static void debug(String message) {
    if (kDebugMode) {
      developer.log(message, name: _name);
    }
  }

  static void error(String message, {Object? error, StackTrace? stackTrace}) {
    if (kDebugMode) {
      developer.log(message, name: _name, error: error, stackTrace: stackTrace);
    }
  }
}
