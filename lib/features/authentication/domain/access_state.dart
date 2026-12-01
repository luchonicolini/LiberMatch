import 'package:flutter/foundation.dart';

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
  });

  const AccessState.unauthenticated()
    : isAuthenticated = false,
      isAgeVerified18Plus = false,
      isOnboardingComplete = false,
      birthDate = null;

  const AccessState.authenticatedAdult({
    this.birthDate,
    this.isOnboardingComplete = true,
  }) : isAuthenticated = true,
       isAgeVerified18Plus = true;

  final bool isAuthenticated;
  final bool isAgeVerified18Plus;
  final bool isOnboardingComplete;
  final DateTime? birthDate;

  /// Whether the user may enter community routes (`/discovery`, `/likes`,
  /// `/messaging`, `/profile`).
  bool get canAccessCommunity =>
      isAuthenticated && isAgeVerified18Plus && isOnboardingComplete;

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
    bool? isAuthenticated,
    bool? isAgeVerified18Plus,
    bool? isOnboardingComplete,
    DateTime? birthDate,
    bool clearBirthDate = false,
  }) {
    return AccessState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isAgeVerified18Plus: isAgeVerified18Plus ?? this.isAgeVerified18Plus,
      isOnboardingComplete: isOnboardingComplete ?? this.isOnboardingComplete,
      birthDate: clearBirthDate ? null : (birthDate ?? this.birthDate),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AccessState &&
        other.isAuthenticated == isAuthenticated &&
        other.isAgeVerified18Plus == isAgeVerified18Plus &&
        other.isOnboardingComplete == isOnboardingComplete &&
        other.birthDate == birthDate;
  }

  @override
  int get hashCode => Object.hash(
    isAuthenticated,
    isAgeVerified18Plus,
    isOnboardingComplete,
    birthDate,
  );
}
