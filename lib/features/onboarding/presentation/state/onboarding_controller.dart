import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/configuration/app_config_provider.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../authentication/data/auth_repository.dart';
import '../../../authentication/domain/access_state.dart';
import '../../../authentication/presentation/state/access_controller.dart';
import '../../../discovery/domain/entities/discovery_profile.dart';
import '../../../profile/data/supabase_profile_photos_repository.dart';
import '../../domain/entities/onboarding_profile.dart';

@immutable
class OnboardingState {
  const OnboardingState({
    required this.currentStep,
    required this.profile,
    this.isSaving = false,
    this.saveError,
  });

  static const int totalSteps = 12;

  final int currentStep;
  final OnboardingProfile profile;
  final bool isSaving;
  final String? saveError;

  bool get isFirstStep => currentStep == 0;
  bool get isLastStep => currentStep == totalSteps - 1;

  /// Optional steps expose "Omitir" in the top-right bar.
  bool get isCurrentStepSkippable =>
      currentStep == 6 ||
      currentStep == 7 ||
      currentStep == 9 ||
      currentStep == 10;

  bool get canProceed {
    switch (currentStep) {
      case 0: // Community guidelines
        return true;
      case 1: // Name
        return profile.name.trim().length >= 2;
      case 2: // Birthdate (18+)
        final birthDate = profile.birthDate;
        return birthDate != null && AccessState.isAtLeast18(birthDate);
      case 3: // Gender (mandatory)
        return profile.gender != null;
      case 4: // Looking for
        return profile.lookingFor.isNotEmpty;
      case 5: // Intentions
        return profile.intentions.isNotEmpty;
      case 6: // Education / occupation (optional)
      case 7: // Habits (optional)
        return true;
      case 8: // Photos (min 1)
        return profile.photoLabels.isNotEmpty;
      case 9: // Interests (optional)
      case 10: // Bio & featured prompt (optional)
        return true;
      case 11: // City/zone + optional affinity
        return profile.locationDetected && profile.city.trim().length >= 2;
      default:
        return false;
    }
  }

  OnboardingState copyWith({
    int? currentStep,
    OnboardingProfile? profile,
    bool? isSaving,
    String? saveError,
    bool clearSaveError = false,
  }) {
    return OnboardingState(
      currentStep: currentStep ?? this.currentStep,
      profile: profile ?? this.profile,
      isSaving: isSaving ?? this.isSaving,
      saveError: clearSaveError ? null : (saveError ?? this.saveError),
    );
  }
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );

/// Manages the multi-step, resumable local onboarding wizard.
class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() {
    ref.watch(accessControllerProvider.select((s) => s.isAuthenticated));
    final hasSupabase = ref.watch(appConfigProvider).hasSupabaseConfig;
    final authRepo = ref.watch(authRepositoryProvider);
    if (authRepo != null) {
      unawaited(hydrateFromBackend());
    }
    final confirmedBirthDate = ref.watch(
      accessControllerProvider.select((s) => s.birthDate),
    );
    return OnboardingState(
      currentStep: 0,
      profile: OnboardingProfile(
        birthDate: confirmedBirthDate,
        photoLabels: hasSupabase ? const [] : const ['Foto principal'],
      ),
    );
  }

  /// Hydrates the profile from Supabase when an authenticated session exists.
  Future<void> hydrateFromBackend() async {
    final authRepo = ref.read(authRepositoryProvider);
    if (authRepo == null) return;
    try {
      final loaded = await authRepo.fetchOnboardingProfile();
      if (loaded != null) {
        state = state.copyWith(profile: loaded);
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        'Failed to hydrate profile from Supabase',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Persists the current profile edits (bio, interests, privacy, etc.) to
  /// Supabase when configured. Returns `true` on success.
  Future<bool> saveProfileEdits() async {
    final authRepo = ref.read(authRepositoryProvider);
    if (authRepo == null) return true;

    state = state.copyWith(isSaving: true, clearSaveError: true);
    try {
      await authRepo.saveOnboardingProfile(state.profile);
      state = state.copyWith(isSaving: false);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(
        'Failed to save profile edits to Supabase',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isSaving: false,
        saveError: 'No pudimos guardar tus cambios. Intentá de nuevo.',
      );
      return false;
    }
  }

  void acceptRules() {
    state = state.copyWith(
      profile: state.profile.copyWith(acceptedRules: true),
    );
  }

  void updateName(String value) {
    state = state.copyWith(profile: state.profile.copyWith(name: value));
  }

  void updateBirthDate(DateTime value) {
    state = state.copyWith(profile: state.profile.copyWith(birthDate: value));
  }

  void selectGender(GenderOption gender) {
    state = state.copyWith(profile: state.profile.copyWith(gender: gender));
  }

  void toggleShowGenderOnProfile(bool value) {
    state = state.copyWith(
      profile: state.profile.copyWith(showGenderOnProfile: value),
    );
  }

  void toggleLookingFor(LookingForOption option) {
    state = state.copyWith(
      profile: state.profile.copyWith(lookingFor: {option}),
    );
  }

  void toggleIntention(ConnectionIntention intention) {
    final alreadySelected =
        state.profile.intentions.length == 1 &&
        state.profile.intentions.contains(intention);
    final next = alreadySelected ? <ConnectionIntention>{} : {intention};
    state = state.copyWith(profile: state.profile.copyWith(intentions: next));
  }

  void updateEducationOrOccupation(String value) {
    state = state.copyWith(
      profile: state.profile.copyWith(educationOrOccupation: value),
    );
  }

  void setExerciseHabit(String value) {
    final isSame = state.profile.exerciseHabit == value;
    state = state.copyWith(
      profile: state.profile.copyWith(
        exerciseHabit: isSame ? null : value,
        clearExerciseHabit: isSame,
      ),
    );
  }

  void setPetsHabit(String value) {
    final isSame = state.profile.petsHabit == value;
    state = state.copyWith(
      profile: state.profile.copyWith(
        petsHabit: isSame ? null : value,
        clearPetsHabit: isSame,
      ),
    );
  }

  void setDrinkHabit(String value) {
    final isSame = state.profile.drinkHabit == value;
    state = state.copyWith(
      profile: state.profile.copyWith(
        drinkHabit: isSame ? null : value,
        clearDrinkHabit: isSame,
      ),
    );
  }

  void setSmokeHabit(String value) {
    final isSame = state.profile.smokeHabit == value;
    state = state.copyWith(
      profile: state.profile.copyWith(
        smokeHabit: isSame ? null : value,
        clearSmokeHabit: isSame,
      ),
    );
  }

  void setChildrenPreference(String value) {
    final isSame = state.profile.childrenPreference == value;
    state = state.copyWith(
      profile: state.profile.copyWith(
        childrenPreference: isSame ? null : value,
        clearChildrenPreference: isSame,
      ),
    );
  }

  void setZodiacSign(String value) {
    final isSame = state.profile.zodiacSign == value;
    state = state.copyWith(
      profile: state.profile.copyWith(
        zodiacSign: isSame ? null : value,
        clearZodiacSign: isSame,
      ),
    );
  }

  void addDemoPhotoSlot() {
    if (state.profile.photoLabels.length >= 6) return;
    final nextIndex = state.profile.photoLabels.length + 1;
    state = state.copyWith(
      profile: state.profile.copyWith(
        photoLabels: [...state.profile.photoLabels, 'Foto $nextIndex'],
      ),
    );
  }

  void removeDemoPhotoSlot(int index) {
    if (state.profile.photoLabels.length <= 1) return;
    final next = [...state.profile.photoLabels]..removeAt(index);
    state = state.copyWith(profile: state.profile.copyWith(photoLabels: next));
  }

  void addPhotoSlotFromBytes(
    Uint8List bytes, {
    String? mimeType,
    String? remoteId,
    String? signedUrl,
    String moderationStatus = 'pending_review',
    int? position,
  }) {
    if (state.profile.photoSlots.length >= 6) return;
    final resolvedPosition =
        position ?? _nextAvailablePosition(state.profile.photoSlots);
    final nextSlots = [
      ...state.profile.photoSlots,
      ProfilePhotoSlot(
        remoteId: remoteId,
        position: resolvedPosition,
        label: state.profile.photoSlots.isEmpty
            ? 'Foto principal'
            : 'Foto ${state.profile.photoSlots.length + 1}',
        bytes: bytes,
        mimeType: mimeType,
        signedUrl: signedUrl,
        moderationStatus: moderationStatus,
      ),
    ];
    state = state.copyWith(
      profile: state.profile.copyWith(
        photoSlots: _reindexSlotLabels(nextSlots),
        photoLabels: _labelsForCount(nextSlots.length),
      ),
    );
  }

  /// Picks an image from the device gallery when Supabase is configured, or
  /// adds a local placeholder slot in local UI preview mode.
  Future<bool> pickAndAddPhoto({bool uploadImmediately = false}) async {
    final photosRepo = ref.read(profilePhotosRepositoryProvider);
    if (photosRepo == null) {
      addDemoPhotoSlot();
      return true;
    }
    if (state.profile.photoSlots.length >= 6) return false;

    final picked = await photosRepo.pickPhotoFromGallery();
    if (picked == null) return false;

    final nextPosition = _nextAvailablePosition(state.profile.photoSlots);
    if (uploadImmediately) {
      final uploaded = await photosRepo.uploadPhoto(
        position: nextPosition,
        bytes: picked.bytes,
      );
      addPhotoSlotFromBytes(
        picked.bytes,
        mimeType: picked.mimeType,
        remoteId: uploaded.id,
        signedUrl: uploaded.signedUrl,
        moderationStatus: uploaded.moderationStatus,
        position: uploaded.position,
      );
      return true;
    }

    addPhotoSlotFromBytes(
      picked.bytes,
      mimeType: picked.mimeType,
      position: nextPosition,
    );
    return true;
  }

  /// Deletes a photo slot from server Storage (when uploaded) and local state.
  Future<void> reorderPhotoSlot(int fromIndex, int toIndex) async {
    if (fromIndex == toIndex) return;
    final slots = [...state.profile.photoSlots];
    if (fromIndex < 0 ||
        fromIndex >= slots.length ||
        toIndex < 0 ||
        toIndex >= slots.length) {
      return;
    }

    final moved = slots.removeAt(fromIndex);
    slots.insert(toIndex, moved);
    final reindexed = _reindexSlotLabels(slots);

    state = state.copyWith(
      profile: state.profile.copyWith(
        photoSlots: reindexed,
        photoLabels: reindexed.map((s) => s.label).toList(),
      ),
    );
  }

  Future<void> removePhotoSlotAt(int index) async {
    final photosRepo = ref.read(profilePhotosRepositoryProvider);
    if (photosRepo == null || state.profile.photoSlots.isEmpty) {
      removeDemoPhotoSlot(index);
      return;
    }
    if (state.profile.photoSlots.length <= 1) return;
    if (index < 0 || index >= state.profile.photoSlots.length) return;

    final target = state.profile.photoSlots[index];
    if (target.remoteId != null) {
      await photosRepo.deletePhoto(target.remoteId!);
    }

    final remaining = [...state.profile.photoSlots]..removeAt(index);
    final reindexed = _reindexSlotLabels(remaining);
    state = state.copyWith(
      profile: state.profile.copyWith(
        photoSlots: reindexed,
        photoLabels: _labelsForCount(reindexed.length),
      ),
    );
  }

  /// Hydrates the user's own uploaded photos (with fresh short-lived signed URLs)
  /// from the `profile-photos` Edge Function.
  Future<void> refreshOwnRemotePhotos({bool force = false}) async {
    final photosRepo = ref.read(profilePhotosRepositoryProvider);
    if (photosRepo == null) return;

    if (!force &&
        state.profile.photoSlots.isNotEmpty &&
        state.profile.photoSlots.every(
          (s) => s.signedUrl != null && s.signedUrl!.isNotEmpty,
        )) {
      return;
    }

    try {
      final remote = await photosRepo.fetchOwnSignedPhotos();
      if (remote.isEmpty) return;

      final existingByPos = {
        for (final s in state.profile.photoSlots) s.position: s,
      };
      final merged = [
        for (var i = 0; i < remote.length; i++)
          ProfilePhotoSlot(
            remoteId: remote[i].id,
            position: remote[i].position,
            label: i == 0 ? 'Foto principal' : 'Foto ${i + 1}',
            bytes: existingByPos[remote[i].position]?.bytes,
            mimeType: existingByPos[remote[i].position]?.mimeType,
            signedUrl: remote[i].signedUrl,
            moderationStatus: remote[i].moderationStatus,
          ),
      ];
      state = state.copyWith(
        profile: state.profile.copyWith(
          photoSlots: merged,
          photoLabels: _labelsForCount(merged.length),
        ),
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'Failed to hydrate own remote profile photos',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void updateBio(String value) {
    state = state.copyWith(profile: state.profile.copyWith(bio: value));
  }

  void updatePromptQuestion(String value) {
    state = state.copyWith(
      profile: state.profile.copyWith(promptQuestion: value),
    );
  }

  void updatePromptAnswer(String value) {
    state = state.copyWith(
      profile: state.profile.copyWith(promptAnswer: value),
    );
  }

  void toggleInterest(String interest) {
    final next = [...state.profile.interests];
    if (next.contains(interest)) {
      next.remove(interest);
    } else if (next.length < 6) {
      next.add(interest);
    }
    state = state.copyWith(profile: state.profile.copyWith(interests: next));
  }

  void updateCity(String value) {
    state = state.copyWith(
      clearSaveError: true,
      profile: state.profile.copyWith(
        city: value,
        locationDetected: value.trim().length >= 2,
      ),
    );
  }

  void detectDeviceLocation() {
    updateCity('Buenos Aires, CABA');
  }

  void updateDistanceBand(DistanceBand band) {
    state = state.copyWith(
      profile: state.profile.copyWith(
        distanceBand: band,
        maxDistanceKm: band.maxKm,
      ),
    );
  }

  void updateMaxDistanceKm(int km) {
    final clamped = km.clamp(1, 100);
    final band = clamped <= 5
        ? DistanceBand.under5Km
        : clamped <= 10
        ? DistanceBand.fiveTo10Km
        : DistanceBand.tenTo25Km;
    state = state.copyWith(
      profile: state.profile.copyWith(
        maxDistanceKm: clamped,
        distanceBand: band,
      ),
    );
  }

  /// Toggles explicit consent for sensitive affinity data.
  /// Revoking consent clears the stored affinity label immediately.
  void setPoliticalAffinityConsent(bool consented) {
    state = state.copyWith(
      profile: state.profile.copyWith(
        politicalAffinityConsent: consented,
        clearAffinityLabel: !consented,
      ),
    );
  }

  void selectPoliticalAffinity(String label) {
    if (!state.profile.politicalAffinityConsent) return;
    final isSame = state.profile.politicalAffinityLabel == label;
    state = state.copyWith(
      profile: state.profile.copyWith(
        politicalAffinityLabel: isSame ? null : label,
        clearAffinityLabel: isSame,
      ),
    );
  }

  bool get _hasConfirmedAgeGateBirthDate {
    final birthDate = ref.read(accessControllerProvider).birthDate;
    return birthDate != null && AccessState.isAtLeast18(birthDate);
  }

  bool nextStep() {
    if (!state.canProceed || state.isLastStep) return false;
    var next = state.currentStep + 1;
    if (next == 2 && _hasConfirmedAgeGateBirthDate) {
      next = 3;
    }
    state = state.copyWith(currentStep: next);
    return true;
  }

  void skipCurrentStep() {
    if (!state.isCurrentStepSkippable || state.isLastStep) return;
    state = state.copyWith(currentStep: state.currentStep + 1);
  }

  void previousStep() {
    if (state.isFirstStep) return;
    var prev = state.currentStep - 1;
    if (prev == 2 && _hasConfirmedAgeGateBirthDate) {
      prev = 1;
    }
    state = state.copyWith(currentStep: prev);
  }

  Future<bool> completeOnboarding({bool skipAffinity = false}) async {
    if (state.isSaving) return false;

    final completedProfile = state.profile.copyWith(
      politicalAffinityConsent: skipAffinity
          ? false
          : state.profile.politicalAffinityConsent,
      clearAffinityLabel:
          skipAffinity || !state.profile.politicalAffinityConsent,
      isCompleted: true,
    );

    state = state.copyWith(
      isSaving: true,
      clearSaveError: true,
      profile: completedProfile,
    );

    final authRepo = ref.read(authRepositoryProvider);
    if (authRepo != null) {
      try {
        await authRepo.saveOnboardingProfile(completedProfile);
        await refreshOwnRemotePhotos();
      } catch (error, stackTrace) {
        AppLogger.error(
          'Failed to persist onboarding profile to Supabase',
          error: error,
          stackTrace: stackTrace,
        );
        state = state.copyWith(
          isSaving: false,
          saveError:
              'No pudimos guardar tu perfil en el servidor. Revisá tu conexión e intentá nuevamente.',
          profile: completedProfile.copyWith(isCompleted: false),
        );
        return false;
      }
    }

    final birthDate = completedProfile.birthDate;
    if (birthDate != null) {
      ref.read(accessControllerProvider.notifier).confirmBirthDate(birthDate);
    }
    ref.read(accessControllerProvider.notifier).completeOnboarding();
    state = state.copyWith(isSaving: false);
    return true;
  }

  void reset() {
    final hasSupabase = ref.read(appConfigProvider).hasSupabaseConfig;
    state = OnboardingState(
      currentStep: 0,
      profile: OnboardingProfile(
        photoLabels: hasSupabase ? const [] : const ['Foto principal'],
      ),
    );
  }

  static int _nextAvailablePosition(List<ProfilePhotoSlot> slots) {
    final used = slots.map((s) => s.position).toSet();
    for (var pos = 0; pos < 6; pos++) {
      if (!used.contains(pos)) return pos;
    }
    return slots.length;
  }

  static List<ProfilePhotoSlot> _reindexSlotLabels(
    List<ProfilePhotoSlot> slots,
  ) {
    return [
      for (var i = 0; i < slots.length; i++)
        slots[i].copyWith(label: i == 0 ? 'Foto principal' : 'Foto ${i + 1}'),
    ];
  }

  static List<String> _labelsForCount(int count) {
    return [
      for (var i = 0; i < count; i++)
        i == 0 ? 'Foto principal' : 'Foto ${i + 1}',
    ];
  }
}
