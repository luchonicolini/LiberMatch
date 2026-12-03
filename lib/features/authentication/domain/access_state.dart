import 'package:flutter/foundation.dart';

/// Explicit authentication lifecycle states for LiberMatch.
enum AuthStatus {
  initializing,
  unauthenticated,
  emailConfirmationPending,
  authenticated,
  profileFetchError,
  passwordRecovery,
}

/// Client-side representation of session and 18+ eligibility state.
///
/// Security note: this state only drives navigation UX in Flutter. Real access
/// control and age eligibility must be enforced server-side (Supabase Auth +
/// RLS + server-validated eligibility).
@immutable
class AccessState {
  const AccessState({
    required this.isAuthenticated,
    required this.isAgeVerified18Plus,
    this.isOnboardingComplete = false,
    this.birthDate,
    AuthStatus? status,
    this.pendingEmail,
    this.errorMessage,
  }) : status =
           status ??
           (isAuthenticated
               ? AuthStatus.authenticated
               : AuthStatus.unauthenticated);

  const AccessState.initializing()
    : status = AuthStatus.initializing,
      isAuthenticated = false,
      isAgeVerified18Plus = false,
      isOnboardingComplete = false,
      birthDate = null,
      pendingEmail = null,
      errorMessage = null;

  const AccessState.unauthenticated()
    : status = AuthStatus.unauthenticated,
      isAuthenticated = false,
      isAgeVerified18Plus = false,
      isOnboardingComplete = false,
      birthDate = null,
      pendingEmail = null,
      errorMessage = null;

  const AccessState.emailConfirmationPending({required String email})
    : status = AuthStatus.emailConfirmationPending,
      isAuthenticated = false,
      isAgeVerified18Plus = false,
      isOnboardingComplete = false,
      birthDate = null,
      pendingEmail = email,
      errorMessage = null;

  const AccessState.profileFetchError({String? message})
    : status = AuthStatus.profileFetchError,
      isAuthenticated = true,
      isAgeVerified18Plus = false,
      isOnboardingComplete = false,
      birthDate = null,
      pendingEmail = null,
      errorMessage = message;

  const AccessState.passwordRecovery()
    : status = AuthStatus.passwordRecovery,
      isAuthenticated = true,
      isAgeVerified18Plus = false,
      isOnboardingComplete = false,
      birthDate = null,
      pendingEmail = null,
      errorMessage = null;

  const AccessState.authenticatedAdult({
    this.birthDate,
    this.isOnboardingComplete = true,
  }) : status = AuthStatus.authenticated,
       isAuthenticated = true,
       isAgeVerified18Plus = true,
       pendingEmail = null,
       errorMessage = null;

  final AuthStatus status;
  final bool isAuthenticated;
  final bool isAgeVerified18Plus;
  final bool isOnboardingComplete;
  final DateTime? birthDate;
  final String? pendingEmail;
  final String? errorMessage;

  /// Whether the user may enter community routes (`/discovery`, `/likes`,
  /// `/messaging`, `/profile`).
  bool get canAccessCommunity =>
      status == AuthStatus.authenticated &&
      isAuthenticated &&
      isAgeVerified18Plus &&
      isOnboardingComplete;

  /// Evaluates whether [birthDate] corresponds to at least 18 completed years
  /// on [referenceDate] (defaults to `DateTime.now()`).
  static bool isAtLeast18(DateTime birthDate, {DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();
    var age = now.year - birthDate.year;
    final hasHadBirthdayThisYear =
        now.month > birthDate.month ||
        (now.month == birthDate.month && now.day >= birthDate.day);
    if (!hasHadBirthdayThisYear) {
      age -= 1;
    }
    return age >= 18;
  }

  AccessState copyWith({
    AuthStatus? status,
    bool? isAuthenticated,
    bool? isAgeVerified18Plus,
    bool? isOnboardingComplete,
    DateTime? birthDate,
    bool clearBirthDate = false,
    String? pendingEmail,
    bool clearPendingEmail = false,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    final nextAuthenticated = isAuthenticated ?? this.isAuthenticated;
    return AccessState(
      status: status ?? this.status,
      isAuthenticated: nextAuthenticated,
      isAgeVerified18Plus: isAgeVerified18Plus ?? this.isAgeVerified18Plus,
      isOnboardingComplete: isOnboardingComplete ?? this.isOnboardingComplete,
      birthDate: clearBirthDate ? null : (birthDate ?? this.birthDate),
      pendingEmail: clearPendingEmail
          ? null
          : (pendingEmail ?? this.pendingEmail),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AccessState &&
        other.status == status &&
        other.isAuthenticated == isAuthenticated &&
        other.isAgeVerified18Plus == isAgeVerified18Plus &&
        other.isOnboardingComplete == isOnboardingComplete &&
        other.birthDate == birthDate &&
        other.pendingEmail == pendingEmail &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(
    status,
    isAuthenticated,
    isAgeVerified18Plus,
    isOnboardingComplete,
    birthDate,
    pendingEmail,
    errorMessage,
  );
}
