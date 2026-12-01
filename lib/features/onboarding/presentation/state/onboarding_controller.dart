import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authentication/domain/access_state.dart';
import '../../../authentication/presentation/state/access_controller.dart';
import '../../../discovery/domain/entities/discovery_profile.dart';
import '../../domain/entities/onboarding_profile.dart';

@immutable
class OnboardingState {
  const OnboardingState({required this.currentStep, required this.profile});

  static const int totalSteps = 11;

  final int currentStep;
  final OnboardingProfile profile;

  bool get isFirstStep => currentStep == 0;
  bool get isLastStep => currentStep == totalSteps - 1;

  /// Optional steps expose "Omitir" in the top-right bar.
  bool get isCurrentStepSkippable =>
      currentStep == 6 || currentStep == 7 || currentStep == 9;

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
      case 9: // Bio, prompt & interests (optional or min bio)
        return true;
      case 10: // Device location + optional affinity
        return profile.locationDetected;
      default:
        return false;
    }
  }

  OnboardingState copyWith({int? currentStep, OnboardingProfile? profile}) {
    return OnboardingState(
      currentStep: currentStep ?? this.currentStep,
      profile: profile ?? this.profile,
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
    return const OnboardingState(currentStep: 0, profile: OnboardingProfile());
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
    final next = {...state.profile.lookingFor};
    if (next.contains(option)) {
      next.remove(option);
    } else {
      next.add(option);
    }
    state = state.copyWith(profile: state.profile.copyWith(lookingFor: next));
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
    state = state.copyWith(
      profile: state.profile.copyWith(exerciseHabit: value),
    );
  }

  void setPetsHabit(String value) {
    state = state.copyWith(profile: state.profile.copyWith(petsHabit: value));
  }

  void setDrinkHabit(String value) {
    state = state.copyWith(profile: state.profile.copyWith(drinkHabit: value));
  }

  void setSmokeHabit(String value) {
    state = state.copyWith(profile: state.profile.copyWith(smokeHabit: value));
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

  void detectDeviceLocation() {
    state = state.copyWith(
      profile: state.profile.copyWith(
        locationDetected: true,
        city: 'Buenos Aires, CABA',
      ),
    );
  }

  void updateDistanceBand(DistanceBand band) {
    state = state.copyWith(profile: state.profile.copyWith(distanceBand: band));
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
    state = state.copyWith(
      profile: state.profile.copyWith(politicalAffinityLabel: label),
    );
  }

  bool nextStep() {
    if (!state.canProceed || state.isLastStep) return false;
    state = state.copyWith(currentStep: state.currentStep + 1);
    return true;
  }

  void skipCurrentStep() {
    if (!state.isCurrentStepSkippable || state.isLastStep) return;
    state = state.copyWith(currentStep: state.currentStep + 1);
  }

  void previousStep() {
    if (state.isFirstStep) return;
    state = state.copyWith(currentStep: state.currentStep - 1);
  }

  void completeOnboarding({bool skipAffinity = false}) {
    final completedProfile = state.profile.copyWith(
      politicalAffinityConsent: skipAffinity
          ? false
          : state.profile.politicalAffinityConsent,
      clearAffinityLabel:
          skipAffinity || !state.profile.politicalAffinityConsent,
      isCompleted: true,
    );
    state = state.copyWith(profile: completedProfile);

    final birthDate = completedProfile.birthDate;
    if (birthDate != null) {
      ref.read(accessControllerProvider.notifier).confirmBirthDate(birthDate);
    }
    ref.read(accessControllerProvider.notifier).completeOnboarding();
  }

  void reset() {
    state = const OnboardingState(currentStep: 0, profile: OnboardingProfile());
  }
}
