import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/domain/access_state.dart';
import '../../features/authentication/presentation/age_gate_page.dart';
import '../../features/authentication/presentation/login_page.dart';
import '../../features/authentication/presentation/state/access_controller.dart';
import '../../features/discovery/presentation/discovery_page.dart';
import '../../features/likes/presentation/likes_page.dart';
import '../../features/messaging/presentation/messaging_page.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../configuration/app_config_provider.dart';
import 'app_routes.dart';
import 'app_shell.dart';

/// Temporarily disabled so the main UI (`/discovery`, `/connections`,
/// `/messaging`, `/profile`) can be reviewed directly before wiring auth.
/// Set to `true` when enabling the login + 18+ age gate flow.
final requireAuthGateProvider = Provider<bool>((ref) => false);

/// Application router, kept in a provider so features and tests can replace or
/// inspect it without rebuilding global state.
final appRouterProvider = Provider<GoRouter>((ref) {
  final config = ref.watch(appConfigProvider);
  final requireAuthGate = ref.watch(requireAuthGateProvider);
  final refreshNotifier = ValueNotifier<AccessState>(
    ref.read(accessControllerProvider),
  );

  ref.listen<AccessState>(accessControllerProvider, (_, next) {
    refreshNotifier.value = next;
  });

  final router = createAppRouter(
    debugLogDiagnostics: config.isDevelopment,
    requireAuthGate: requireAuthGate,
    readAccessState: () => ref.read(accessControllerProvider),
    refreshListenable: refreshNotifier,
    onLocalSignIn: () {
      ref.read(accessControllerProvider.notifier).signInLocally();
    },
    onConfirmBirthDate: (birthDate) {
      return ref
          .read(accessControllerProvider.notifier)
          .confirmBirthDate(birthDate);
    },
    onSignOut: () {
      ref.read(accessControllerProvider.notifier).signOut();
    },
  );

  ref.onDispose(() {
    router.dispose();
    refreshNotifier.dispose();
  });
  return router;
});

/// Builds the application router with optional authentication and 18+
/// eligibility guards.
///
/// Security note: this client-side redirect only protects navigation UX. Real
/// authorization and 18+ eligibility must be enforced on the backend via
/// Supabase Auth and Row Level Security (`docs/SECURITY.md`).
GoRouter createAppRouter({
  bool debugLogDiagnostics = false,
  bool requireAuthGate = false,
  AccessState Function()? readAccessState,
  Listenable? refreshListenable,
  VoidCallback? onLocalSignIn,
  bool Function(DateTime birthDate)? onConfirmBirthDate,
  VoidCallback? onSignOut,
}) {
  final getAccessState =
      readAccessState ?? () => const AccessState.unauthenticated();

  return GoRouter(
    initialLocation: requireAuthGate ? AppRoutes.login : AppRoutes.discovery,
    debugLogDiagnostics: debugLogDiagnostics,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      if (!requireAuthGate) return null;

      final access = getAccessState();
      final location = state.matchedLocation;

      if (!access.isAuthenticated) {
        return location == AppRoutes.login ? null : AppRoutes.login;
      }

      if (!access.isAgeVerified18Plus) {
        return location == AppRoutes.ageGate ? null : AppRoutes.ageGate;
      }

      if (!access.isOnboardingComplete) {
        return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }

      if (location == AppRoutes.login ||
          location == AppRoutes.ageGate ||
          location == AppRoutes.onboarding) {
        return AppRoutes.discovery;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) => LoginPage(
          onSubmit: onLocalSignIn == null
              ? null
              : (_, _) async {
                  onLocalSignIn();
                },
        ),
      ),
      GoRoute(
        path: AppRoutes.ageGate,
        name: AppRoutes.ageGateName,
        builder: (context, state) => AgeGatePage(
          onConfirmBirthDate: onConfirmBirthDate ?? (_) => false,
          onSignOut: onSignOut,
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: AppRoutes.onboardingName,
        builder: (context, state) => const OnboardingPage(),
      ),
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
                path: AppRoutes.likes,
                name: AppRoutes.likesName,
                builder: (context, state) => const LikesPage(),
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
