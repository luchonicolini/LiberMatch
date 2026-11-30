import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/configuration/app_config.dart';
import 'package:libermatch/core/errors/app_exception.dart';

void main() {
  group('AppConfig', () {
    test('accepts supported environments', () {
      expect(
        AppConfig.fromValues(appEnv: 'development').environment,
        AppEnvironment.development,
      );
      expect(
        AppConfig.fromValues(appEnv: ' production ').environment,
        AppEnvironment.production,
      );
    });

    test('rejects unsupported environment values', () {
      expect(
        () => AppConfig.fromValues(appEnv: 'staging'),
        throwsA(isA<ConfigurationException>()),
      );
    });

    test('rejects an empty environment value', () {
      expect(
        () => AppConfig.fromValues(appEnv: ''),
        throwsA(isA<ConfigurationException>()),
      );
    });
  });
}
