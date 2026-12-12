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

/// Picked or uploaded user profile photo slot (`0..5`).
@immutable
class ProfilePhotoSlot {
  const ProfilePhotoSlot({
    required this.position,
    required this.label,
    this.remoteId,
    this.bytes,
    this.mimeType,
    this.signedUrl,
    this.moderationStatus = 'pending_review',
  });

  final String? remoteId;
  final int position;
  final String label;
  final Uint8List? bytes;
  final String? mimeType;
  final String? signedUrl;
  final String moderationStatus;

  bool get isPendingReview => moderationStatus == 'pending_review';

  bool get hasVisualMedia =>
      (bytes != null && bytes!.isNotEmpty) ||
      (signedUrl != null && signedUrl!.isNotEmpty);

  ProfilePhotoSlot copyWith({
    String? remoteId,
    int? position,
    String? label,
    Uint8List? bytes,
    String? mimeType,
    String? signedUrl,
    String? moderationStatus,
  }) {
    return ProfilePhotoSlot(
      remoteId: remoteId ?? this.remoteId,
      position: position ?? this.position,
      label: label ?? this.label,
      bytes: bytes ?? this.bytes,
      mimeType: mimeType ?? this.mimeType,
      signedUrl: signedUrl ?? this.signedUrl,
      moderationStatus: moderationStatus ?? this.moderationStatus,
    );
  }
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
    this.childrenPreference,
    this.zodiacSign,
    this.photoLabels = const ['Foto principal'],
    this.photoSlots = const [],
    this.bio = '',
    this.promptQuestion = 'Mi fin de semana ideal incluye...',
    this.promptAnswer = '',
    this.interests = const [],
    this.locationDetected = false,
    this.city = 'Buenos Aires, CABA',
    this.distanceBand = DistanceBand.fiveTo10Km,
    this.maxDistanceKm = 10,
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
  final String? childrenPreference;
  final String? zodiacSign;
  final List<String> photoLabels;
  final List<ProfilePhotoSlot> photoSlots;
  final String bio;
  final String promptQuestion;
  final String promptAnswer;
  final List<String> interests;
  final bool locationDetected;
  final String city;
  final DistanceBand distanceBand;
  final int maxDistanceKm;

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
    bool clearExerciseHabit = false,
    String? petsHabit,
    bool clearPetsHabit = false,
    String? drinkHabit,
    bool clearDrinkHabit = false,
    String? smokeHabit,
    bool clearSmokeHabit = false,
    String? childrenPreference,
    bool clearChildrenPreference = false,
    String? zodiacSign,
    bool clearZodiacSign = false,
    List<String>? photoLabels,
    List<ProfilePhotoSlot>? photoSlots,
    String? bio,
    String? promptQuestion,
    String? promptAnswer,
    List<String>? interests,
    bool? locationDetected,
    String? city,
    DistanceBand? distanceBand,
    int? maxDistanceKm,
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
      exerciseHabit: clearExerciseHabit
          ? null
          : (exerciseHabit ?? this.exerciseHabit),
      petsHabit: clearPetsHabit ? null : (petsHabit ?? this.petsHabit),
      drinkHabit: clearDrinkHabit ? null : (drinkHabit ?? this.drinkHabit),
      smokeHabit: clearSmokeHabit ? null : (smokeHabit ?? this.smokeHabit),
      childrenPreference: clearChildrenPreference
          ? null
          : (childrenPreference ?? this.childrenPreference),
      zodiacSign: clearZodiacSign ? null : (zodiacSign ?? this.zodiacSign),
      photoLabels: photoLabels ?? this.photoLabels,
      photoSlots: photoSlots ?? this.photoSlots,
      bio: bio ?? this.bio,
      promptQuestion: promptQuestion ?? this.promptQuestion,
      promptAnswer: promptAnswer ?? this.promptAnswer,
      interests: interests ?? this.interests,
      locationDetected: locationDetected ?? this.locationDetected,
      city: city ?? this.city,
      distanceBand: distanceBand ?? this.distanceBand,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      politicalAffinityConsent:
          politicalAffinityConsent ?? this.politicalAffinityConsent,
      politicalAffinityLabel: clearAffinityLabel
          ? null
          : (politicalAffinityLabel ?? this.politicalAffinityLabel),
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
