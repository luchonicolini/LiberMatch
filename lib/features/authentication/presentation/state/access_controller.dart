import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/logging/app_logger.dart';
import '../../../connections/presentation/state/connections_controller.dart';
import '../../../discovery/presentation/state/discovery_controller.dart';
import '../../../likes/presentation/state/likes_controller.dart';
import '../../data/auth_repository.dart';
import '../../domain/access_state.dart';

/// Manages the client-side access, 18+ eligibility, and onboarding gate state.
///
/// When [authRepositoryProvider] is configured (`SUPABASE_URL` +
/// `SUPABASE_ANON_KEY`), authenticates against Supabase Auth and hydrates
/// eligibility from `public.profiles`. Otherwise operates in local preview mode.
class AccessController extends Notifier<AccessState> {
  StreamSubscription<AuthChangeEvent>? _authSubscription;
  bool _checkingConfirmation = false;

  @override
  AccessState build() {
    final repo = ref.watch(authRepositoryProvider);
    _authSubscription?.cancel();

    if (repo != null) {
      _authSubscription = repo.authEvents.listen((event) {
        if (event == AuthChangeEvent.signedOut) {
          state = const AccessState.unauthenticated();
        } else if (event == AuthChangeEvent.passwordRecovery) {
          state = const AccessState.passwordRecovery();
        } else if (event == AuthChangeEvent.signedIn ||
            event == AuthChangeEvent.initialSession) {
          unawaited(hydrateFromBackend());
        }
      });
      ref.onDispose(() => _authSubscription?.cancel());
      unawaited(hydrateFromBackend());
      return repo.currentSessionAccessState();
    }

    return const AccessState.unauthenticated();
  }

  Future<void> hydrateFromBackend() async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) return;
    try {
      state = await repo.fetchCurrentUserAccessState().timeout(
        const Duration(seconds: 8),
      );
    } catch (_) {
      state = state.copyWith(
        status: AuthStatus.profileFetchError,
        errorMessage:
            'No pudimos cargar tu perfil. Revisá tu conexión e intentá nuevamente.',
      );
    }
  }

  Future<void> signInWithEmail(String email, String password) async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) {
      signInLocally();
      return;
    }
    state = await repo.signInWithEmail(email, password);
  }

  Future<void> signUpWithEmail(String email, String password) async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) {
      signInLocally();
      return;
    }
    state = await repo.signUpWithEmail(email, password);
  }

  Future<void> signInWithGoogle() async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) {
      signInLocally();
      return;
    }
    state = await repo.signInWithGoogle();
  }

  Future<void> resendConfirmationEmail(String email) async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) {
      throw StateError('Supabase Auth is not configured.');
    }
    await repo.resendConfirmationEmail(email);
  }

  Future<void> sendPasswordResetEmail(String email) async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) {
      throw StateError('Supabase Auth is not configured.');
    }
    await repo.sendPasswordResetEmail(email);
  }

  Future<void> updatePassword(String newPassword) async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) {
      throw StateError('Supabase Auth is not configured.');
    }
    state = await repo.updatePassword(newPassword);
  }

  Future<void> retryProfileFetch() async {
    state = const AccessState.initializing();
    await hydrateFromBackend();
  }

  /// Marks the local session as authenticated, keeping age verification false
  /// until the 18+ gate is passed.
  void signInLocally() {
    state = state.copyWith(isAuthenticated: true, isAgeVerified18Plus: false);
  }

  /// Validates [birthDate] against the 18+ requirement and updates state.
  ///
  /// Returns `true` if the user meets the 18+ requirement, `false` otherwise.
  bool confirmBirthDate(DateTime birthDate, {DateTime? referenceDate}) {
    final eligible = AccessState.isAtLeast18(
      birthDate,
      referenceDate: referenceDate,
    );
    state = state.copyWith(isAgeVerified18Plus: eligible, birthDate: birthDate);
    return eligible;
  }

  /// Marks onboarding as completed so the user can enter community routes.
  void completeOnboarding() {
    state = state.copyWith(isOnboardingComplete: true);
  }

  /// Permanently deletes the authenticated account and associated server data
  /// when Supabase is configured, then clears local state.
  Future<void> deleteAccount() async {
    final repo = ref.read(authRepositoryProvider);
    if (repo != null) {
      await repo.deleteAccount();
    }
    _invalidateUserScopedProviders();
    state = const AccessState.unauthenticated();
  }

  /// Checks whether a pending email confirmation already produced a session.
  ///
  /// Refreshes the session first so confirmations completed on another device
  /// or browser are detected, while guarding against concurrent checks.
  Future<bool> checkEmailConfirmation() async {
    if (_checkingConfirmation) return false;
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) return false;
    _checkingConfirmation = true;
    try {
      await repo.refreshSession();
      final session = repo.currentSessionAccessState();
      if (session.status == AuthStatus.unauthenticated) return false;
      await hydrateFromBackend();
      return true;
    } finally {
      _checkingConfirmation = false;
    }
  }

  /// Clears session, user-scoped providers, and eligibility state.
  Future<void> signOut() async {
    final repo = ref.read(authRepositoryProvider);
    _invalidateUserScopedProviders();
    state = const AccessState.unauthenticated();
    if (repo == null) return;

    try {
      await repo.signOut();
    } catch (error, stackTrace) {
      AppLogger.error(
        'Failed to sign out from Supabase',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _invalidateUserScopedProviders() {
    ref.invalidate(discoveryControllerProvider);
    ref.invalidate(connectionsControllerProvider);
    ref.invalidate(likesControllerProvider);
  }
}

final accessControllerProvider =
    NotifierProvider<AccessController, AccessState>(AccessController.new);
