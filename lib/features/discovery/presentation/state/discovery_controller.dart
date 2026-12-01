import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../connections/domain/entities/connection_match.dart';
import '../../../connections/presentation/state/connections_controller.dart';
import '../../data/repositories/mock_discovery_repository.dart';
import '../../domain/entities/discovery_preferences.dart';
import '../../domain/entities/discovery_profile.dart';

enum DiscoveryDecisionType { pass, connect }

@immutable
class DiscoveryState {
  const DiscoveryState({
    required this.profiles,
    required this.currentIndex,
    required this.currentPhotoIndex,
    required this.preferences,
    this.lastDecision,
    this.lastProfileName,
    this.pendingMatch,
  });

  final List<DiscoveryProfile> profiles;
  final int currentIndex;
  final int currentPhotoIndex;
  final DiscoveryPreferences preferences;
  final DiscoveryDecisionType? lastDecision;
  final String? lastProfileName;
  final ConnectionMatch? pendingMatch;

  bool get hasCurrentProfile => currentIndex < profiles.length;

  bool get canRewind => currentIndex > 0;

  DiscoveryProfile? get currentProfile =>
      hasCurrentProfile ? profiles[currentIndex] : null;

  DiscoveryProfile? get nextProfile =>
      currentIndex + 1 < profiles.length ? profiles[currentIndex + 1] : null;

  DiscoveryState copyWith({
    List<DiscoveryProfile>? profiles,
    int? currentIndex,
    int? currentPhotoIndex,
    DiscoveryPreferences? preferences,
    DiscoveryDecisionType? lastDecision,
    String? lastProfileName,
    ConnectionMatch? pendingMatch,
    bool clearFeedback = false,
    bool clearPendingMatch = false,
  }) {
    return DiscoveryState(
      profiles: profiles ?? this.profiles,
      currentIndex: currentIndex ?? this.currentIndex,
      currentPhotoIndex: currentPhotoIndex ?? this.currentPhotoIndex,
      preferences: preferences ?? this.preferences,
      lastDecision: clearFeedback ? null : (lastDecision ?? this.lastDecision),
      lastProfileName: clearFeedback
          ? null
          : (lastProfileName ?? this.lastProfileName),
      pendingMatch: clearPendingMatch
          ? null
          : (pendingMatch ?? this.pendingMatch),
    );
  }
}

final discoveryRepositoryProvider = Provider<MockDiscoveryRepository>((ref) {
  return const MockDiscoveryRepository();
});

final discoveryControllerProvider =
    NotifierProvider<DiscoveryController, DiscoveryState>(
      DiscoveryController.new,
    );

class DiscoveryController extends Notifier<DiscoveryState> {
  @override
  DiscoveryState build() {
    final defaults = DiscoveryPreferences.defaults();
    final repository = ref.watch(discoveryRepositoryProvider);
    final profiles = repository.fetchProfiles(defaults);

    return DiscoveryState(
      profiles: profiles,
      currentIndex: 0,
      currentPhotoIndex: 0,
      preferences: defaults,
    );
  }

  void passCurrent() => _advance(DiscoveryDecisionType.pass);

  void connectCurrent() => _advance(DiscoveryDecisionType.connect);

  void rewindLast() {
    if (!state.canRewind) return;

    state = state.copyWith(
      currentIndex: state.currentIndex - 1,
      currentPhotoIndex: 0,
      clearFeedback: true,
    );
  }

  void _advance(DiscoveryDecisionType decision) {
    final profile = state.currentProfile;
    if (profile == null) return;

    ConnectionMatch? matched;
    if (decision == DiscoveryDecisionType.connect && profile.isDemoMatch) {
      matched = ref
          .read(connectionsControllerProvider.notifier)
          .addMatchFromProfile(profile);
    }

    state = state.copyWith(
      currentIndex: state.currentIndex + 1,
      currentPhotoIndex: 0,
      lastDecision: decision,
      lastProfileName: profile.name,
      pendingMatch: matched,
    );
  }

  void clearPendingMatch() {
    if (state.pendingMatch == null) return;
    state = state.copyWith(clearPendingMatch: true);
  }

  void nextPhoto() {
    final profile = state.currentProfile;
    if (profile == null || profile.photos.isEmpty) return;

    final next = (state.currentPhotoIndex + 1) % profile.photos.length;
    state = state.copyWith(currentPhotoIndex: next, clearFeedback: true);
  }

  void previousPhoto() {
    final profile = state.currentProfile;
    if (profile == null || profile.photos.isEmpty) return;

    final previous = state.currentPhotoIndex == 0
        ? profile.photos.length - 1
        : state.currentPhotoIndex - 1;
    state = state.copyWith(currentPhotoIndex: previous, clearFeedback: true);
  }

  void applyPreferences(DiscoveryPreferences preferences) {
    final repository = ref.read(discoveryRepositoryProvider);
    final filtered = repository.fetchProfiles(preferences);

    state = DiscoveryState(
      profiles: filtered,
      currentIndex: 0,
      currentPhotoIndex: 0,
      preferences: preferences,
    );
  }

  void resetPreferences() {
    applyPreferences(DiscoveryPreferences.defaults());
  }
}
