import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:libermatch/app/app.dart';
import 'package:libermatch/app/configuration/app_config.dart';
import 'package:libermatch/app/configuration/app_config_provider.dart';
import 'package:libermatch/app/router/app_router.dart';
import 'package:libermatch/app/router/app_routes.dart';
import 'package:libermatch/features/authentication/domain/access_state.dart';
import 'package:libermatch/features/authentication/presentation/state/access_controller.dart';

class _FixedAccessController extends AccessController {
  _FixedAccessController(this._initialState);

  final AccessState _initialState;

  @override
  AccessState build() => _initialState;
}

Widget buildTestApp({
  AppEnvironment environment = AppEnvironment.development,
  AccessState accessState = const AccessState.authenticatedAdult(),
  bool requireAuthGate = false,
  String? initialLocation,
}) {
  return ProviderScope(
    overrides: [
      appConfigProvider.overrideWithValue(AppConfig(environment: environment)),
      requireAuthGateProvider.overrideWithValue(requireAuthGate),
      initialLocationProvider.overrideWithValue(
        initialLocation ??
            (requireAuthGate ? AppRoutes.login : AppRoutes.discovery),
      ),
      accessControllerProvider.overrideWith(
        () => _FixedAccessController(accessState),
      ),
    ],
    child: const LiberMatchApp(),
  );
}
