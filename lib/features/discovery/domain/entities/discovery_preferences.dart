import 'package:flutter/foundation.dart';

import 'discovery_profile.dart';

/// User-selected discovery filters and experience preferences.
@immutable
class DiscoveryPreferences {
  const DiscoveryPreferences({
    required this.minAge,
    required this.maxAge,
    required this.selectedIntentions,
    required this.distanceBand,
    this.expandDistanceIfEmpty = false,
    this.expandAgeIfEmpty = false,
    this.discoveryEnabled = true,
    this.verifiedOnly = false,
    this.hapticsEnabled = true,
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
  final bool expandDistanceIfEmpty;
  final bool expandAgeIfEmpty;
  final bool discoveryEnabled;
  final bool verifiedOnly;
  final bool hapticsEnabled;

  DiscoveryPreferences copyWith({
    int? minAge,
    int? maxAge,
    Set<ConnectionIntention>? selectedIntentions,
    DistanceBand? distanceBand,
    bool? expandDistanceIfEmpty,
    bool? expandAgeIfEmpty,
    bool? discoveryEnabled,
    bool? verifiedOnly,
    bool? hapticsEnabled,
  }) {
    return DiscoveryPreferences(
      minAge: minAge ?? this.minAge,
      maxAge: maxAge ?? this.maxAge,
      selectedIntentions: selectedIntentions ?? this.selectedIntentions,
      distanceBand: distanceBand ?? this.distanceBand,
      expandDistanceIfEmpty:
          expandDistanceIfEmpty ?? this.expandDistanceIfEmpty,
      expandAgeIfEmpty: expandAgeIfEmpty ?? this.expandAgeIfEmpty,
      discoveryEnabled: discoveryEnabled ?? this.discoveryEnabled,
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }
}
