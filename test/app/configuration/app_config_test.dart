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

    test('detects Supabase and Google Sign-In configuration from values', () {
      final empty = AppConfig.fromValues(appEnv: 'development');
      expect(empty.hasSupabaseConfig, isFalse);
      expect(empty.hasGoogleSignInConfig, isFalse);

      final configured = AppConfig.fromValues(
        appEnv: 'development',
        supabaseUrl: ' https://example.supabase.co ',
        supabaseAnonKey: ' sb_publishable_test ',
        googleWebClientId: ' 12345.apps.googleusercontent.com ',
      );
      expect(configured.hasSupabaseConfig, isTrue);
      expect(configured.hasGoogleSignInConfig, isTrue);
      expect(configured.supabaseUrl, 'https://example.supabase.co');
      expect(configured.supabaseAnonKey, 'sb_publishable_test');
      expect(configured.googleWebClientId, '12345.apps.googleusercontent.com');
    });
  });
}
