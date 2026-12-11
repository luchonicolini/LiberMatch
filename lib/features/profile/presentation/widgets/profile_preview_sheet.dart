import 'package:flutter/material.dart';

import '../../../discovery/domain/entities/discovery_profile.dart';
import '../../../discovery/presentation/pages/discovery_profile_detail_page.dart';
import '../../../onboarding/domain/entities/onboarding_profile.dart';

/// Editorial preview of how other community members see the user's profile,
/// reusing [DiscoveryProfileDetailPage] for 1:1 visual fidelity.
class ProfilePreviewSheet extends StatelessWidget {
  const ProfilePreviewSheet({super.key, required this.profile});

  final OnboardingProfile profile;

  @override
  Widget build(BuildContext context) {
    final discoveryProfile = _toDiscoveryProfile(profile);
    return DiscoveryProfileDetailPage(
      profile: discoveryProfile,
      isPreview: true,
      onPass: () {},
      onConnect: () {},
    );
  }

  DiscoveryProfile _toDiscoveryProfile(OnboardingProfile source) {
    final displayName = source.name.trim().isNotEmpty
        ? source.name.trim()
        : 'Valentina';
    final displayAge = _computeAge(source.birthDate) ?? 29;
    final displayCity = source.city.trim().isNotEmpty
        ? source.city.trim()
        : 'Palermo, CABA';
    final bioText = source.bio.trim().isNotEmpty
        ? source.bio.trim()
        : 'Diseño, café de especialidad y charlas largas sin apuro.';
    final intentions = source.intentions.isNotEmpty
        ? source.intentions.toList()
        : const [ConnectionIntention.seriousRelationship];

    final photos = source.photoLabels.isNotEmpty
        ? source.photoLabels
              .asMap()
              .entries
              .map(
                (entry) => DiscoveryPhoto(
                  id: 'preview_${entry.key}',
                  semanticLabel: entry.value,
                  networkUrl: entry.value.startsWith('http')
                      ? entry.value
                      : null,
                  toneHexTop: 0xFF4A2545,
                  toneHexBottom: 0xFF2B1628,
                ),
              )
              .toList()
        : const [
            DiscoveryPhoto(
              id: 'preview_0',
              semanticLabel: 'Retrato principal',
              toneHexTop: 0xFF4A2545,
              toneHexBottom: 0xFF2B1628,
            ),
          ];

    final lifestyle = <({String label, String value})>[
      if (source.exerciseHabit != null)
        (label: 'Entreno', value: source.exerciseHabit!),
      if (source.petsHabit != null)
        (label: 'Mascotas', value: source.petsHabit!),
      if (source.drinkHabit != null)
        (label: 'Bebida', value: source.drinkHabit!),
      if (source.smokeHabit != null)
        (label: 'Tabaco', value: source.smokeHabit!),
    ];

    return DiscoveryProfile(
      id: 'self_preview',
      name: displayName,
      age: displayAge,
      city: displayCity,
      distanceBand: DistanceBand.under5Km,
      intentions: intentions,
      shortBio: bioText,
      fullBio: bioText,
      interests: source.interests,
      photos: photos,
      promptQuestion: source.promptQuestion,
      promptAnswer: source.promptAnswer,
      occupation: source.educationOrOccupation.trim().isNotEmpty
          ? source.educationOrOccupation.trim()
          : null,
      lifestyle: lifestyle,
    );
  }

  int? _computeAge(DateTime? birthDate) {
    if (birthDate == null) return null;
    final now = DateTime.now();
    var age = now.year - birthDate.year;
    final hadBirthday =
        now.month > birthDate.month ||
        (now.month == birthDate.month && now.day >= birthDate.day);
    if (!hadBirthday) age--;
    return age;
  }
}
