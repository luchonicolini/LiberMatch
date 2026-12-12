import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/configuration/app_config_provider.dart';
import '../../../core/logging/app_logger.dart';
import '../../discovery/domain/entities/discovery_profile.dart';
import '../../onboarding/domain/entities/onboarding_profile.dart';
import '../../profile/data/supabase_profile_photos_repository.dart';
import '../domain/access_state.dart';

/// Thrown when the user intentionally cancels an external OAuth flow.
class AuthCancelledException implements Exception {
  const AuthCancelledException();
}

/// Thrown when email login fails because the account email is not confirmed.
class EmailNotConfirmedException implements Exception {
  const EmailNotConfirmedException(this.email);
  final String email;
}

/// Contract for authentication and server-side eligibility hydration.
abstract interface class AuthRepository {
  AccessState currentSessionAccessState();
  Future<AccessState> fetchCurrentUserAccessState();
  Future<bool> refreshSession();
  Future<AccessState> signInWithEmail(String email, String password);
  Future<AccessState> signUpWithEmail(String email, String password);
  Future<void> resendConfirmationEmail(String email);
  Future<void> sendPasswordResetEmail(String email);
  Future<AccessState> updatePassword(String newPassword);
  Future<AccessState> signInWithGoogle();
  Future<void> saveOnboardingProfile(OnboardingProfile profile);
  Future<OnboardingProfile?> fetchOnboardingProfile();
  Future<void> updateDiscoveryEnabled(bool enabled);
  Future<void> deleteAccount();
  Future<void> signOut();
  Stream<AuthChangeEvent> get authEvents;
}

/// Provides [SupabaseAuthRepository] when `SUPABASE_URL` and
/// `SUPABASE_ANON_KEY` are supplied via `--dart-define`; otherwise returns
/// `null` so local UI preview and unit tests run without network dependencies.
final authRepositoryProvider = Provider<AuthRepository?>((ref) {
  final config = ref.watch(appConfigProvider);
  if (!config.hasSupabaseConfig) return null;

  return SupabaseAuthRepository(
    client: Supabase.instance.client,
    googleWebClientId: config.googleWebClientId,
  );
});

class SupabaseAuthRepository implements AuthRepository {
  static const String authCallbackUrl = 'libermatch://login-callback';

  SupabaseAuthRepository({
    required this._client,
    required this._googleWebClientId,
  });

  final SupabaseClient _client;
  final String _googleWebClientId;
  bool _googleInitialized = false;

  @override
  Stream<AuthChangeEvent> get authEvents =>
      _client.auth.onAuthStateChange.map((state) => state.event);

  @override
  Future<bool> refreshSession() async {
    try {
      final response = await _client.auth.refreshSession();
      final user = response.user ?? _client.auth.currentUser;
      return user != null && user.emailConfirmedAt != null;
    } catch (_) {
      return false;
    }
  }

  @override
  AccessState currentSessionAccessState() {
    final user = _client.auth.currentUser;
    if (user == null) {
      return const AccessState.unauthenticated();
    }
    return const AccessState.initializing();
  }

  @override
  Future<AccessState> fetchCurrentUserAccessState() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return const AccessState.unauthenticated();
    }

    try {
      final row = await _client
          .from('profiles')
          .select('birth_date, is_onboarding_complete')
          .eq('id', user.id)
          .maybeSingle();

      if (row == null) {
        return const AccessState(
          isAuthenticated: true,
          isAgeVerified18Plus: false,
          isOnboardingComplete: false,
        );
      }

      final rawBirthDate = row['birth_date'] as String?;
      final birthDate = rawBirthDate != null
          ? DateTime.tryParse(rawBirthDate)
          : null;
      final isAdult = birthDate != null && AccessState.isAtLeast18(birthDate);
      final isOnboardingComplete =
          (row['is_onboarding_complete'] as bool?) ?? false;

      return AccessState(
        isAuthenticated: true,
        isAgeVerified18Plus: isAdult,
        isOnboardingComplete: isOnboardingComplete,
        birthDate: birthDate,
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'Failed to fetch user profile access state',
        error: error,
        stackTrace: stackTrace,
      );
      return const AccessState.profileFetchError(
        message:
            'No pudimos verificar tu perfil. Revisá tu conexión e intentá de nuevo.',
      );
    }
  }

  @override
  Future<AccessState> signInWithEmail(String email, String password) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
      return fetchCurrentUserAccessState();
    } on AuthException catch (error) {
      if (error.code == 'email_not_confirmed' ||
          error.message.toLowerCase().contains('email not confirmed')) {
        throw EmailNotConfirmedException(email);
      }
      rethrow;
    }
  }

  @override
  Future<AccessState> signUpWithEmail(String email, String password) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      emailRedirectTo: authCallbackUrl,
    );
    if (response.session == null) {
      return AccessState.emailConfirmationPending(email: email);
    }
    return fetchCurrentUserAccessState();
  }

  @override
  Future<void> resendConfirmationEmail(String email) async {
    await _client.auth.resend(
      type: OtpType.signup,
      email: email,
      emailRedirectTo: authCallbackUrl,
    );
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await _client.auth.resetPasswordForEmail(
      email,
      redirectTo: authCallbackUrl,
    );
  }

  @override
  Future<AccessState> updatePassword(String newPassword) async {
    await _client.auth.updateUser(UserAttributes(password: newPassword));
    return fetchCurrentUserAccessState();
  }

  @override
  Future<AccessState> signInWithGoogle() async {
    if (_googleWebClientId.isEmpty) {
      throw StateError(
        'Missing GOOGLE_WEB_CLIENT_ID --dart-define for Google Sign-In.',
      );
    }

    if (!_googleInitialized) {
      await GoogleSignIn.instance.initialize(
        serverClientId: _googleWebClientId,
      );
      _googleInitialized = true;
    }

    try {
      final googleAccount = await GoogleSignIn.instance.authenticate();
      final idToken = googleAccount.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw StateError('Google Sign-In did not return an ID token.');
      }

      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
      );

      return fetchCurrentUserAccessState();
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthCancelledException();
      }
      rethrow;
    }
  }

  @override
  Future<void> saveOnboardingProfile(OnboardingProfile profile) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    final birthDate = profile.birthDate;
    if (birthDate == null) {
      throw StateError('Birth date is required before saving profile.');
    }

    final formattedBirthDate =
        '${birthDate.year.toString().padLeft(4, '0')}-'
        '${birthDate.month.toString().padLeft(2, '0')}-'
        '${birthDate.day.toString().padLeft(2, '0')}';

    final occupation = profile.educationOrOccupation.trim();
    final promptQuestion = profile.promptQuestion.trim();
    final promptAnswer = profile.promptAnswer.trim();

    await _client.from('profiles').upsert({
      'id': user.id,
      'display_name': profile.name.trim(),
      'birth_date': formattedBirthDate,
      'gender': profile.gender?.name,
      'show_gender_on_profile': profile.showGenderOnProfile,
      'looking_for': profile.lookingFor.map((e) => e.name).toList(),
      'occupation': occupation.isEmpty ? null : occupation,
      'exercise_habit': profile.exerciseHabit,
      'pets_habit': profile.petsHabit,
      'drink_habit': profile.drinkHabit,
      'smoke_habit': profile.smokeHabit,
      'children_preference': profile.childrenPreference,
      'zodiac_sign': profile.zodiacSign,
      'prompt_question': promptQuestion.isEmpty ? null : promptQuestion,
      'prompt_answer': promptAnswer.isEmpty ? null : promptAnswer,
      'city': profile.city.trim(),
      'distance_band': _mapDistanceBand(profile.distanceBand),
      'bio': profile.bio.trim(),
      'intentions': profile.intentions.map((i) => i.name).toList(),
      'interests': profile.interests,
      'is_onboarding_complete': profile.isCompleted,
    });

    await _client.from('profile_political_affinity').upsert({
      'user_id': user.id,
      'consent_granted': profile.politicalAffinityConsent,
      'affinity_label': profile.politicalAffinityConsent
          ? profile.politicalAffinityLabel
          : null,
      'is_visible':
          profile.politicalAffinityConsent &&
          profile.politicalAffinityLabel != null,
    });

    if (profile.photoSlots.isNotEmpty) {
      final photosRepo = SupabaseProfilePhotosRepository(client: _client);
      for (var i = 0; i < profile.photoSlots.length; i++) {
        final slot = profile.photoSlots[i];
        final bytes = slot.bytes;
        if (bytes != null && bytes.isNotEmpty && slot.remoteId == null) {
          await photosRepo.uploadPhoto(position: i, bytes: bytes);
        }
      }
    }
  }

  @override
  Future<OnboardingProfile?> fetchOnboardingProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final row = await _client
        .from('profiles')
        .select(
          'display_name, birth_date, gender, show_gender_on_profile, '
          'looking_for, occupation, exercise_habit, pets_habit, drink_habit, '
          'smoke_habit, children_preference, zodiac_sign, prompt_question, prompt_answer, city, distance_band, '
          'bio, intentions, interests, is_onboarding_complete',
        )
        .eq('id', user.id)
        .maybeSingle();

    if (row == null) return null;

    final affinityRow = await _client
        .from('profile_political_affinity')
        .select('consent_granted, affinity_label, is_visible')
        .eq('user_id', user.id)
        .maybeSingle();

    final photosRepo = SupabaseProfilePhotosRepository(client: _client);
    List<SignedProfilePhoto> signedPhotos = const [];
    try {
      signedPhotos = await photosRepo.fetchOwnSignedPhotos();
    } catch (error, stackTrace) {
      AppLogger.error(
        'Failed to fetch own signed photos during profile hydration',
        error: error,
        stackTrace: stackTrace,
      );
    }

    final birthDateRaw = row['birth_date'] as String?;
    final birthDate = birthDateRaw != null
        ? DateTime.tryParse(birthDateRaw)
        : null;

    final genderName = row['gender'] as String?;
    final gender = genderName == null
        ? null
        : GenderOption.values.where((g) => g.name == genderName).firstOrNull;

    final lookingForRaw = (row['looking_for'] as List<dynamic>?) ?? const [];
    final lookingFor = lookingForRaw
        .map(
          (item) => LookingForOption.values
              .where((o) => o.name == item.toString())
              .firstOrNull,
        )
        .whereType<LookingForOption>()
        .toSet();

    final intentionsRaw = (row['intentions'] as List<dynamic>?) ?? const [];
    final intentions = intentionsRaw
        .map(
          (item) => ConnectionIntention.values
              .where((i) => i.name == item.toString())
              .firstOrNull,
        )
        .whereType<ConnectionIntention>()
        .toSet();

    final interestsRaw = (row['interests'] as List<dynamic>?) ?? const [];
    final interests = interestsRaw.map((e) => e.toString()).toList();

    final distanceBandRaw = row['distance_band'] as String?;
    final distanceBand = switch (distanceBandRaw) {
      'under_5_km' => DistanceBand.under5Km,
      'five_to_10_km' => DistanceBand.fiveTo10Km,
      'ten_to_25_km' => DistanceBand.tenTo25Km,
      _ => DistanceBand.fiveTo10Km,
    };

    final consentGranted = (affinityRow?['consent_granted'] as bool?) ?? false;
    final affinityLabel = affinityRow?['affinity_label'] as String?;

    final photoSlots = signedPhotos
        .map(
          (p) => ProfilePhotoSlot(
            position: p.position,
            label: 'Foto ${p.position + 1}',
            remoteId: p.id,
            signedUrl: p.signedUrl,
            moderationStatus: p.moderationStatus,
          ),
        )
        .toList();

    return OnboardingProfile(
      acceptedRules: true,
      name: (row['display_name'] as String?) ?? '',
      birthDate: birthDate,
      gender: gender,
      showGenderOnProfile: (row['show_gender_on_profile'] as bool?) ?? true,
      lookingFor: lookingFor,
      educationOrOccupation: (row['occupation'] as String?) ?? '',
      exerciseHabit: row['exercise_habit'] as String?,
      petsHabit: row['pets_habit'] as String?,
      drinkHabit: row['drink_habit'] as String?,
      smokeHabit: row['smoke_habit'] as String?,
      childrenPreference: row['children_preference'] as String?,
      zodiacSign: row['zodiac_sign'] as String?,
      promptQuestion: (row['prompt_question'] as String?) ?? '',
      promptAnswer: (row['prompt_answer'] as String?) ?? '',
      city: (row['city'] as String?) ?? '',
      distanceBand: distanceBand,
      bio: (row['bio'] as String?) ?? '',
      intentions: intentions,
      interests: interests,
      politicalAffinityConsent: consentGranted,
      politicalAffinityLabel: consentGranted ? affinityLabel : null,
      photoLabels: photoSlots.map((s) => s.label).toList(),
      photoSlots: photoSlots,
      isCompleted: (row['is_onboarding_complete'] as bool?) ?? false,
    );
  }

  @override
  Future<void> updateDiscoveryEnabled(bool enabled) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    await _client
        .from('profiles')
        .update({'is_discovery_enabled': enabled})
        .eq('id', user.id);
  }

  @override
  Future<void> deleteAccount() async {
    final response = await _client.functions.invoke('delete-account');
    if (response.status >= 400) {
      throw StateError(
        'No pudimos eliminar la cuenta en este momento. Intentá nuevamente.',
      );
    }
    await signOut();
  }

  @override
  Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Ignore if Google Sign-In was not initialized for this session.
    }
    await _client.auth.signOut();
  }

  static String _mapDistanceBand(DistanceBand band) {
    return switch (band) {
      DistanceBand.under5Km => 'under_5_km',
      DistanceBand.fiveTo10Km => 'five_to_10_km',
      DistanceBand.tenTo25Km => 'ten_to_25_km',
    };
  }
}
