import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/connections/presentation/connections_page.dart';
import '../../features/discovery/presentation/discovery_page.dart';
import '../../features/messaging/presentation/messaging_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../configuration/app_config_provider.dart';
import 'app_routes.dart';
import 'app_shell.dart';

/// Application router, kept in a provider so features and tests can replace or
/// inspect it without rebuilding global state.
final appRouterProvider = Provider<GoRouter>((ref) {
  final config = ref.watch(appConfigProvider);
  final router = createAppRouter(debugLogDiagnostics: config.isDevelopment);

  ref.onDispose(router.dispose);
  return router;
});

/// Builds the foundation router.
///
/// The shell preserves a separate navigation stack per destination so future
/// nested routes can be added inside each branch.
GoRouter createAppRouter({bool debugLogDiagnostics = false}) {
  return GoRouter(
    initialLocation: AppRoutes.discovery,
    debugLogDiagnostics: debugLogDiagnostics,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.discovery,
                name: AppRoutes.discoveryName,
                builder: (context, state) => const DiscoveryPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.connections,
                name: AppRoutes.connectionsName,
                builder: (context, state) => const ConnectionsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.messaging,
                name: AppRoutes.messagingName,
                builder: (context, state) => const MessagingPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: AppRoutes.profileName,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
