import 'package:flutter/foundation.dart';

import 'discovery_profile.dart';

/// User-selected discovery filters.
@immutable
class DiscoveryPreferences {
  const DiscoveryPreferences({
    required this.minAge,
    required this.maxAge,
    required this.selectedIntentions,
    required this.distanceBand,
  });

  factory DiscoveryPreferences.defaults() {
    return const DiscoveryPreferences(
      minAge: 24,
      maxAge: 36,
      selectedIntentions: {
        ConnectionIntention.seriousRelationship,
        ConnectionIntention.meetPeople,
      },
      distanceBand: DistanceBand.fiveTo10Km,
    );
  }

  static const int absoluteMinAge = 18;
  static const int absoluteMaxAge = 65;

  final int minAge;
  final int maxAge;
  final Set<ConnectionIntention> selectedIntentions;
  final DistanceBand distanceBand;

  DiscoveryPreferences copyWith({
    int? minAge,
    int? maxAge,
    Set<ConnectionIntention>? selectedIntentions,
    DistanceBand? distanceBand,
  }) {
    return DiscoveryPreferences(
      minAge: minAge ?? this.minAge,
      maxAge: maxAge ?? this.maxAge,
      selectedIntentions: selectedIntentions ?? this.selectedIntentions,
      distanceBand: distanceBand ?? this.distanceBand,
    );
  }
}
