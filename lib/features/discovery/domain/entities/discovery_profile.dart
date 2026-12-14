import 'package:flutter/foundation.dart';

/// Connection intentions documented in `docs/PRODUCT.md`.
enum ConnectionIntention {
  seriousRelationship('Relación seria'),
  casual('Algo casual'),
  friendship('Amistad'),
  meetPeople('Conocer personas'),
  notSureYet('Todavía no lo sé');

  const ConnectionIntention(this.label);

  final String label;
}

/// Coarse distance bands used instead of exact distances for privacy.
enum DistanceBand {
  under5Km(shortLabel: '< 5 km', fullLabel: 'A menos de 5 km', maxKm: 5),
  fiveTo10Km(shortLabel: '5 a 10 km', fullLabel: 'Entre 5 y 10 km', maxKm: 10),
  tenTo25Km(shortLabel: '10 a 25 km', fullLabel: 'Entre 10 y 25 km', maxKm: 25);

  const DistanceBand({
    required this.shortLabel,
    required this.fullLabel,
    required this.maxKm,
  });

  final String shortLabel;
  final String fullLabel;
  final int maxKm;
}

/// Visual representation of a profile photo across Discovery, Connections,
/// and profile previews. Supports in-memory previews, short-lived signed URLs,
/// bundled editorial assets, and the fallback silhouette backdrop.
@immutable
class DiscoveryPhoto {
  const DiscoveryPhoto({
    required this.id,
    required this.semanticLabel,
    required this.toneHexTop,
    required this.toneHexBottom,
    this.assetPath,
    this.networkUrl,
    this.memoryBytes,
  });

  final String id;
  final String semanticLabel;
  final int toneHexTop;
  final int toneHexBottom;
  final String? assetPath;
  final String? networkUrl;
  final Uint8List? memoryBytes;
}

/// Public profile shown in the Discovery experience.
///
/// `isFounderGold` and `isVerified` are intentionally separate concepts,
/// matching the product specification in `README.md`.
@immutable
class DiscoveryProfile {
  const DiscoveryProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.city,
    required this.distanceBand,
    required this.intentions,
    required this.shortBio,
    required this.fullBio,
    required this.interests,
    required this.photos,
    this.promptQuestion,
    this.promptAnswer,
    this.occupation,
    this.education,
    this.heightCm,
    this.lifestyle = const [],
    this.isFounderGold = false,
    this.isVerified = false,
    this.isDemoMatch = false,
    this.isDemoProfile = false,
  });

  final String id;
  final String name;
  final int age;
  final String city;
  final DistanceBand distanceBand;
  final List<ConnectionIntention> intentions;
  final String shortBio;
  final String fullBio;
  final List<String> interests;
  final List<DiscoveryPhoto> photos;
  final String? promptQuestion;
  final String? promptAnswer;
  final String? occupation;
  final String? education;
  final int? heightCm;
  final List<({String label, String value})> lifestyle;
  final bool isFounderGold;
  final bool isVerified;
  final bool isDemoMatch;

  /// Indicates that this profile is local fixture data and is not a member.
  final bool isDemoProfile;

  String get locationLabel => '${distanceBand.fullLabel} · $city';
}
