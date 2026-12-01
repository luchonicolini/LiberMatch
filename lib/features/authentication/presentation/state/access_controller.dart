import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/access_state.dart';

/// Manages the client-side access and 18+ eligibility gate state.
///
/// Defaults to [AccessState.unauthenticated] so protected community routes
/// cannot be opened without passing through authentication and age control.
class AccessController extends Notifier<AccessState> {
  @override
  AccessState build() => const AccessState.unauthenticated();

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

  /// Clears session and eligibility state.
  void signOut() {
    state = const AccessState.unauthenticated();
  }
}

final accessControllerProvider =
    NotifierProvider<AccessController, AccessState>(AccessController.new);
