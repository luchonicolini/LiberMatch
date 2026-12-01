import 'package:flutter/foundation.dart';

import '../../../discovery/domain/entities/discovery_profile.dart';

enum GenderOption {
  woman('Mujer'),
  man('Hombre'),
  trans('Trans'),
  gay('Gay'),
  nonBinary('No binario');

  const GenderOption(this.label);

  final String label;
}

enum LookingForOption {
  women('Mujeres'),
  men('Hombres'),
  everyone('Todas las personas');

  const LookingForOption(this.label);

  final String label;
}

/// Complete onboarding draft matching `docs/UX_ONBOARDING_PROFILE.md`,
/// `docs/PRODUCT.md`, and `docs/SECURITY.md`.
@immutable
class OnboardingProfile {
  const OnboardingProfile({
    this.acceptedRules = false,
    this.name = '',
    this.birthDate,
    this.gender,
    this.showGenderOnProfile = false,
    this.lookingFor = const {},
    this.intentions = const {},
    this.educationOrOccupation = '',
    this.exerciseHabit,
    this.petsHabit,
    this.drinkHabit,
    this.smokeHabit,
    this.photoLabels = const ['Foto principal'],
    this.bio = '',
    this.promptQuestion = 'Mi fin de semana ideal incluye...',
    this.promptAnswer = '',
    this.interests = const [],
    this.locationDetected = false,
    this.city = 'Buenos Aires, CABA',
    this.distanceBand = DistanceBand.fiveTo10Km,
    this.politicalAffinityConsent = false,
    this.politicalAffinityLabel,
    this.isCompleted = false,
  });

  final bool acceptedRules;
  final String name;
  final DateTime? birthDate;
  final GenderOption? gender;
  final bool showGenderOnProfile;
  final Set<LookingForOption> lookingFor;
  final Set<ConnectionIntention> intentions;
  final String educationOrOccupation;
  final String? exerciseHabit;
  final String? petsHabit;
  final String? drinkHabit;
  final String? smokeHabit;
  final List<String> photoLabels;
  final String bio;
  final String promptQuestion;
  final String promptAnswer;
  final List<String> interests;
  final bool locationDetected;
  final String city;
  final DistanceBand distanceBand;

  /// Explicit, un-prechecked opt-in for sensitive affinity data.
  final bool politicalAffinityConsent;
  final String? politicalAffinityLabel;
  final bool isCompleted;

  int get habitsAnsweredCount {
    var count = 0;
    if (exerciseHabit != null) count++;
    if (petsHabit != null) count++;
    if (drinkHabit != null) count++;
    if (smokeHabit != null) count++;
    return count;
  }

  OnboardingProfile copyWith({
    bool? acceptedRules,
    String? name,
    DateTime? birthDate,
    GenderOption? gender,
    bool? showGenderOnProfile,
    Set<LookingForOption>? lookingFor,
    Set<ConnectionIntention>? intentions,
    String? educationOrOccupation,
    String? exerciseHabit,
    String? petsHabit,
    String? drinkHabit,
    String? smokeHabit,
    List<String>? photoLabels,
    String? bio,
    String? promptQuestion,
    String? promptAnswer,
    List<String>? interests,
    bool? locationDetected,
    String? city,
    DistanceBand? distanceBand,
    bool? politicalAffinityConsent,
    String? politicalAffinityLabel,
    bool clearAffinityLabel = false,
    bool? isCompleted,
  }) {
    return OnboardingProfile(
      acceptedRules: acceptedRules ?? this.acceptedRules,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      showGenderOnProfile: showGenderOnProfile ?? this.showGenderOnProfile,
      lookingFor: lookingFor ?? this.lookingFor,
      intentions: intentions ?? this.intentions,
      educationOrOccupation:
          educationOrOccupation ?? this.educationOrOccupation,
      exerciseHabit: exerciseHabit ?? this.exerciseHabit,
      petsHabit: petsHabit ?? this.petsHabit,
      drinkHabit: drinkHabit ?? this.drinkHabit,
      smokeHabit: smokeHabit ?? this.smokeHabit,
      photoLabels: photoLabels ?? this.photoLabels,
      bio: bio ?? this.bio,
      promptQuestion: promptQuestion ?? this.promptQuestion,
      promptAnswer: promptAnswer ?? this.promptAnswer,
      interests: interests ?? this.interests,
      locationDetected: locationDetected ?? this.locationDetected,
      city: city ?? this.city,
      distanceBand: distanceBand ?? this.distanceBand,
      politicalAffinityConsent:
          politicalAffinityConsent ?? this.politicalAffinityConsent,
      politicalAffinityLabel: clearAffinityLabel
          ? null
          : (politicalAffinityLabel ?? this.politicalAffinityLabel),
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
