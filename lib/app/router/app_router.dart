import 'package:flutter/material.dart';
import 'package:libermatch/app/theme/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/domain/access_state.dart';
import '../../features/authentication/presentation/age_gate_page.dart';
import '../../features/authentication/presentation/email_confirmation_page.dart';
import '../../features/authentication/presentation/forgot_password_page.dart';
import '../../features/authentication/presentation/login_page.dart';
import '../../features/authentication/presentation/profile_error_page.dart';
import '../../features/authentication/presentation/register_page.dart';
import '../../features/authentication/presentation/reset_password_page.dart';
import '../../features/authentication/presentation/state/access_controller.dart';
import '../../features/authentication/presentation/welcome_page.dart';
import '../../features/discovery/presentation/discovery_page.dart';
import '../../features/likes/presentation/likes_page.dart';
import '../../features/messaging/presentation/messaging_page.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../configuration/app_config_provider.dart';
import 'app_routes.dart';
import 'app_shell.dart';

/// Automatically enabled in production builds and whenever Supabase
/// configuration is provided via `--dart-define`. Disabled only in local
/// development preview mode without backend keys.
final requireAuthGateProvider = Provider<bool>((ref) {
  final config = ref.watch(appConfigProvider);
  return config.isProduction || config.hasSupabaseConfig;
});

/// Initial route for the application router (defaults to `/welcome`).
final initialLocationProvider = Provider<String>((ref) => AppRoutes.welcome);

/// Application router, kept in a provider so features and tests can replace or
/// inspect it without rebuilding global state.
final appRouterProvider = Provider<GoRouter>((ref) {
  final config = ref.watch(appConfigProvider);
  final requireAuthGate = ref.watch(requireAuthGateProvider);
  final initialLocation = ref.watch(initialLocationProvider);
  final refreshNotifier = ValueNotifier<AccessState>(
    ref.read(accessControllerProvider),
  );

  ref.listen<AccessState>(accessControllerProvider, (_, next) {
    refreshNotifier.value = next;
  });

  final router = createAppRouter(
    debugLogDiagnostics: config.isDevelopment,
    requireAuthGate: requireAuthGate,
    initialLocation: initialLocation,
    readAccessState: () => ref.read(accessControllerProvider),
    refreshListenable: refreshNotifier,
    onEmailSignIn: (email, password) => ref
        .read(accessControllerProvider.notifier)
        .signInWithEmail(email, password),
    onEmailSignUp: (email, password) => ref
        .read(accessControllerProvider.notifier)
        .signUpWithEmail(email, password),
    onGoogleSignIn: () =>
        ref.read(accessControllerProvider.notifier).signInWithGoogle(),
    onConfirmBirthDate: (birthDate) {
      return ref
          .read(accessControllerProvider.notifier)
          .confirmBirthDate(birthDate);
    },
    onSignOut: () => ref.read(accessControllerProvider.notifier).signOut(),
    onResendConfirmation: (email) => ref
        .read(accessControllerProvider.notifier)
        .resendConfirmationEmail(email),
    onCheckEmailConfirmation: () =>
        ref.read(accessControllerProvider.notifier).checkEmailConfirmation(),
    onRetryProfileFetch: () =>
        ref.read(accessControllerProvider.notifier).retryProfileFetch(),
    onSendPasswordResetEmail: (email) => ref
        .read(accessControllerProvider.notifier)
        .sendPasswordResetEmail(email),
    onUpdatePassword: (newPassword) =>
        ref.read(accessControllerProvider.notifier).updatePassword(newPassword),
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
  String initialLocation = AppRoutes.welcome,
  AccessState Function()? readAccessState,
  Listenable? refreshListenable,
  Future<void> Function(String email, String password)? onEmailSignIn,
  Future<void> Function(String email, String password)? onEmailSignUp,
  Future<void> Function()? onGoogleSignIn,
  bool Function(DateTime birthDate)? onConfirmBirthDate,
  Future<void> Function()? onSignOut,
  Future<void> Function(String email)? onResendConfirmation,
  Future<bool> Function()? onCheckEmailConfirmation,
  VoidCallback? onRetryProfileFetch,
  Future<void> Function(String email)? onSendPasswordResetEmail,
  Future<void> Function(String newPassword)? onUpdatePassword,
}) {
  final getAccessState =
      readAccessState ?? () => const AccessState.unauthenticated();

  return GoRouter(
    initialLocation: initialLocation,
    debugLogDiagnostics: debugLogDiagnostics,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      if (!requireAuthGate) return null;

      final access = getAccessState();
      final location = state.matchedLocation;

      if (access.status == AuthStatus.initializing) {
        return location == AppRoutes.initializing
            ? null
            : AppRoutes.initializing;
      }

      if (access.status == AuthStatus.emailConfirmationPending) {
        return location == AppRoutes.emailConfirmation
            ? null
            : AppRoutes.emailConfirmation;
      }

      if (access.status == AuthStatus.profileFetchError) {
        return location == AppRoutes.profileError
            ? null
            : AppRoutes.profileError;
      }

      if (access.status == AuthStatus.passwordRecovery) {
        return location == AppRoutes.resetPassword
            ? null
            : AppRoutes.resetPassword;
      }

      if (!access.isAuthenticated) {
        final isAuthRoute =
            location == AppRoutes.welcome ||
            location == AppRoutes.login ||
            location == AppRoutes.register ||
            location == AppRoutes.forgotPassword;
        return isAuthRoute ? null : AppRoutes.welcome;
      }

      if (!access.isAgeVerified18Plus) {
        return location == AppRoutes.ageGate ? null : AppRoutes.ageGate;
      }

      if (!access.isOnboardingComplete) {
        return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }

      if (location == AppRoutes.initializing ||
          location == AppRoutes.profileError ||
          location == AppRoutes.emailConfirmation ||
          location == AppRoutes.welcome ||
          location == AppRoutes.login ||
          location == AppRoutes.register ||
          location == AppRoutes.ageGate ||
          location == AppRoutes.onboarding) {
        return AppRoutes.discovery;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.initializing,
        name: AppRoutes.initializingName,
        builder: (context, state) => const _EditorialInitializingView(),
      ),
      GoRoute(
        path: AppRoutes.emailConfirmation,
        name: AppRoutes.emailConfirmationName,
        builder: (context, state) {
          final email = getAccessState().pendingEmail ?? '';

          Future<void> leaveTo(String routeName, {Object? extra}) async {
            final signOut = onSignOut?.call() ?? Future<void>.value();
            if (context.mounted) {
              context.goNamed(routeName, extra: extra);
            }
            await signOut;
          }

          return EmailConfirmationPage(
            email: email,
            onResendEmail: () =>
                onResendConfirmation?.call(email) ?? Future.value(),
            onCheckConfirmation: () =>
                onCheckEmailConfirmation?.call() ?? Future.value(false),
            onBackToLogin: () => leaveTo(AppRoutes.loginName),
            onUseAnotherEmail: () =>
                leaveTo(AppRoutes.registerName, extra: email),
            onBack: () => leaveTo(AppRoutes.loginName),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.profileError,
        name: AppRoutes.profileErrorName,
        builder: (context, state) {
          final message =
              getAccessState().errorMessage ??
              'No pudimos verificar tu perfil. Revisá tu conexión e intentá de nuevo.';
          return ProfileErrorPage(
            message: message,
            onRetry: () => onRetryProfileFetch?.call(),
            onSignOut: () => onSignOut?.call(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        name: AppRoutes.resetPasswordName,
        builder: (context, state) => ResetPasswordPage(
          onUpdatePassword: (newPassword) =>
              onUpdatePassword?.call(newPassword) ?? Future.value(),
          onCancel: () => onSignOut?.call(),
        ),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        name: AppRoutes.welcomeName,
        builder: (context, state) => WelcomePage(
          onSignIn: () => context.goNamed(AppRoutes.loginName),
          onCreateAccount: () => context.goNamed(AppRoutes.registerName),
          onGoogleSignIn: () async {
            await onGoogleSignIn?.call();
            if (!requireAuthGate && context.mounted) {
              context.goNamed(AppRoutes.onboardingName);
            }
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) => LoginPage(
          onBack: () => context.goNamed(AppRoutes.welcomeName),
          onSubmit: (email, password) async {
            await onEmailSignIn?.call(email, password);
            if (!requireAuthGate && context.mounted) {
              context.goNamed(AppRoutes.onboardingName);
            }
          },
          onGoogleSignIn: () async {
            await onGoogleSignIn?.call();
            if (!requireAuthGate && context.mounted) {
              context.goNamed(AppRoutes.onboardingName);
            }
          },
          onCreateAccount: () => context.goNamed(AppRoutes.registerName),
          onForgotPassword: () =>
              context.pushNamed(AppRoutes.forgotPasswordName),
          onResendConfirmation: onResendConfirmation,
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: AppRoutes.registerName,
        builder: (context, state) => RegisterPage(
          initialEmail: state.extra is String ? state.extra as String : null,
          onSubmit: (email, password) async {
            await onEmailSignUp?.call(email, password);
            if (!requireAuthGate && context.mounted) {
              context.goNamed(AppRoutes.onboardingName);
            }
          },
          onGoogleSignIn: () async {
            await onGoogleSignIn?.call();
            if (!requireAuthGate && context.mounted) {
              context.goNamed(AppRoutes.onboardingName);
            }
          },
          onSignIn: () => context.goNamed(AppRoutes.loginName),
          onBack: () => context.goNamed(AppRoutes.welcomeName),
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
      GoRoute(
        path: AppRoutes.settings,
        name: AppRoutes.settingsName,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: AppRoutes.forgotPasswordName,
        builder: (context, state) => ForgotPasswordPage(
          onSubmit: onSendPasswordResetEmail,
          onBack: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.goNamed(AppRoutes.loginName);
            }
          },
        ),
      ),
    ],
  );
}

class _EditorialInitializingView extends StatelessWidget {
  const _EditorialInitializingView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 140,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      minHeight: 4,
                      color: AppColors.deepViolet,
                      backgroundColor: AppColors.lavender.withValues(
                        alpha: 0.28,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Preparando tu espacio...',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.68),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
