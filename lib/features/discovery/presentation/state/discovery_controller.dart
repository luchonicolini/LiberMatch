import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  });

  final List<DiscoveryProfile> profiles;
  final int currentIndex;
  final int currentPhotoIndex;
  final DiscoveryPreferences preferences;
  final DiscoveryDecisionType? lastDecision;
  final String? lastProfileName;

  bool get hasCurrentProfile => currentIndex < profiles.length;

  DiscoveryProfile? get currentProfile =>
      hasCurrentProfile ? profiles[currentIndex] : null;

  int get totalToday => profiles.length;

  int get displayPosition =>
      profiles.isEmpty ? 0 : (currentIndex + 1).clamp(1, profiles.length);

  String get counterLabel {
    if (profiles.isEmpty) {
      return '0 / 0 hoy';
    }
    final shown = hasCurrentProfile ? displayPosition : profiles.length;
    final shownPadded = shown.toString().padLeft(2, '0');
    final totalPadded = profiles.length.toString().padLeft(2, '0');
    return '$shownPadded / $totalPadded hoy';
  }

  DiscoveryState copyWith({
    List<DiscoveryProfile>? profiles,
    int? currentIndex,
    int? currentPhotoIndex,
    DiscoveryPreferences? preferences,
    DiscoveryDecisionType? lastDecision,
    String? lastProfileName,
    bool clearFeedback = false,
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

  void _advance(DiscoveryDecisionType decision) {
    final profile = state.currentProfile;
    if (profile == null) return;

    state = state.copyWith(
      currentIndex: state.currentIndex + 1,
      currentPhotoIndex: 0,
      lastDecision: decision,
      lastProfileName: profile.name,
    );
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
