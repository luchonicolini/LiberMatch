import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:libermatch/app/app.dart';
import 'package:libermatch/app/configuration/app_config.dart';
import 'package:libermatch/app/configuration/app_config_provider.dart';

Widget buildTestApp({AppEnvironment environment = AppEnvironment.development}) {
  return ProviderScope(
    overrides: [
      appConfigProvider.overrideWithValue(AppConfig(environment: environment)),
    ],
    child: const LiberMatchApp(),
  );
}
