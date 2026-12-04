import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/features/authentication/domain/access_state.dart';

void main() {
  group('AccessState', () {
    test(
      'initializing state is not authenticated and cannot access community',
      () {
        const state = AccessState.initializing();
        expect(state.status, AuthStatus.initializing);
        expect(state.isAuthenticated, isFalse);
        expect(state.canAccessCommunity, isFalse);
      },
    );

    test(
      'emailConfirmationPending stores pendingEmail and is not authenticated',
      () {
        const state = AccessState.emailConfirmationPending(
          email: 'user@example.com',
        );
        expect(state.status, AuthStatus.emailConfirmationPending);
        expect(state.pendingEmail, 'user@example.com');
        expect(state.isAuthenticated, isFalse);
        expect(state.canAccessCommunity, isFalse);
      },
    );

    test('profileFetchError is authenticated but cannot access community', () {
      const state = AccessState.profileFetchError(message: 'Network timeout');
      expect(state.status, AuthStatus.profileFetchError);
      expect(state.isAuthenticated, isTrue);
      expect(state.errorMessage, 'Network timeout');
      expect(state.canAccessCommunity, isFalse);
    });

    test('passwordRecovery state is authenticated and distinct', () {
      const state = AccessState.passwordRecovery();
      expect(state.status, AuthStatus.passwordRecovery);
      expect(state.isAuthenticated, isTrue);
      expect(state.canAccessCommunity, isFalse);
    });

    test('authenticatedAdult preserves backward compatibility', () {
      const state = AccessState.authenticatedAdult();
      expect(state.status, AuthStatus.authenticated);
      expect(state.isAuthenticated, isTrue);
      expect(state.isAgeVerified18Plus, isTrue);
      expect(state.isOnboardingComplete, isTrue);
      expect(state.canAccessCommunity, isTrue);
    });
  });
}
