/// Base type for expected application errors.
class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'AppException: $message';
}

/// Raised when the application configuration is missing or invalid.
class ConfigurationException extends AppException {
  const ConfigurationException(super.message, {super.cause});

  @override
  String toString() => 'ConfigurationException: $message';
}
