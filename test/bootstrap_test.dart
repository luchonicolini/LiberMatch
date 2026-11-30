import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/configuration/app_config.dart';
import 'package:libermatch/bootstrap.dart';

void main() {
  test('initializeApp returns the default development configuration', () async {
    final config = await initializeApp();

    expect(config.environment, AppEnvironment.development);
    expect(config.isDevelopment, isTrue);
    expect(config.isProduction, isFalse);
  });
}
