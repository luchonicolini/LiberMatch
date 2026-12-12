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
    this.maxDistanceKm = 10,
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

  factory DiscoveryPreferences.forUserAge(int? userAge) {
    if (userAge == null) return DiscoveryPreferences.defaults();
    final minAge = (userAge - 5).clamp(absoluteMinAge, absoluteMaxAge);
    final maxAge = (userAge + 6).clamp(minAge, absoluteMaxAge);
    return DiscoveryPreferences(
      minAge: minAge,
      maxAge: maxAge,
      selectedIntentions: const {ConnectionIntention.seriousRelationship},
      distanceBand: DistanceBand.fiveTo10Km,
    );
  }

  static const int absoluteMinAge = 18;
  static const int absoluteMaxAge = 65;

  final int minAge;
  final int maxAge;
  final Set<ConnectionIntention> selectedIntentions;
  final DistanceBand distanceBand;
  final int maxDistanceKm;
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
    int? maxDistanceKm,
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
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      expandDistanceIfEmpty:
          expandDistanceIfEmpty ?? this.expandDistanceIfEmpty,
      expandAgeIfEmpty: expandAgeIfEmpty ?? this.expandAgeIfEmpty,
      discoveryEnabled: discoveryEnabled ?? this.discoveryEnabled,
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }
}
