import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/router/app_router.dart';
import 'package:libermatch/app/router/app_routes.dart';
import 'package:libermatch/features/authentication/data/auth_repository.dart';
import 'package:libermatch/features/authentication/domain/access_state.dart';
import 'package:libermatch/features/authentication/presentation/state/access_controller.dart';
import 'package:libermatch/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeLifecycleAuthRepository implements AuthRepository {
  final _eventsController = StreamController<AuthChangeEvent>.broadcast();
  AccessState sessionState = const AccessState.unauthenticated();
  AccessState fetchedState = const AccessState.unauthenticated();
  AccessState signUpResult = const AccessState.emailConfirmationPending(
    email: 'new@example.com',
  );
  bool cancelGoogle = false;

  @override
  Stream<AuthChangeEvent> get authEvents => _eventsController.stream;

  void emit(AuthChangeEvent event) => _eventsController.add(event);

  @override
  AccessState currentSessionAccessState() => sessionState;

  @override
  Future<AccessState> fetchCurrentUserAccessState() async => fetchedState;

  @override
  Future<OnboardingProfile?> fetchOnboardingProfile() async => null;

  @override
  Future<void> updateDiscoveryEnabled(bool enabled) async {}

  @override
  Future<AccessState> signInWithEmail(String email, String password) async =>
      fetchedState;

  @override
  Future<AccessState> signUpWithEmail(String email, String password) async =>
      signUpResult;

  @override
  Future<void> resendConfirmationEmail(String email) async {}

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<AccessState> updatePassword(String newPassword) async => fetchedState;

  @override
  Future<AccessState> signInWithGoogle() async {
    if (cancelGoogle) throw const AuthCancelledException();
    return fetchedState;
  }

  @override
  Future<void> saveOnboardingProfile(dynamic profile) async {}

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<void> signOut() async {}
}

void main() {
  group('AccessController lifecycle', () {
    test('signUpWithEmail transitions to emailConfirmationPending', () async {
      final repo = _FakeLifecycleAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      await container
          .read(accessControllerProvider.notifier)
          .signUpWithEmail('new@example.com', 'password123');

      final state = container.read(accessControllerProvider);
      expect(state.status, AuthStatus.emailConfirmationPending);
      expect(state.pendingEmail, 'new@example.com');
    });

    test('recovery actions fail when Supabase is not configured', () async {
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(null)],
      );
      addTearDown(container.dispose);

      final controller = container.read(accessControllerProvider.notifier);

      await expectLater(
        controller.sendPasswordResetEmail('person@example.com'),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        controller.resendConfirmationEmail('person@example.com'),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        controller.updatePassword('new-password-123'),
        throwsA(isA<StateError>()),
      );
    });

    test('retryProfileFetch recovers from profileFetchError', () async {
      final repo = _FakeLifecycleAuthRepository()
        ..fetchedState = const AccessState.authenticatedAdult();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      await container
          .read(accessControllerProvider.notifier)
          .retryProfileFetch();

      final state = container.read(accessControllerProvider);
      expect(state.status, AuthStatus.authenticated);
      expect(state.canAccessCommunity, isTrue);
    });
  });

  group('Router auth lifecycle redirects', () {
    testWidgets('redirects passwordRecovery to resetPassword', (tester) async {
      final router = createAppRouter(
        requireAuthGate: true,
        readAccessState: () => const AccessState.passwordRecovery(),
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.resetPassword,
      );
      expect(find.text('Nueva contraseña'), findsWidgets);
    });

    testWidgets('does not allow unauthenticated access to resetPassword', (
      tester,
    ) async {
      final router = createAppRouter(
        requireAuthGate: true,
        initialLocation: AppRoutes.resetPassword,
        readAccessState: () => const AccessState.unauthenticated(),
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, AppRoutes.welcome);
    });
  });
}
