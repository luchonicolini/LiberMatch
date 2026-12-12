import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/logging/app_logger.dart';
import '../../../authentication/presentation/state/access_controller.dart';
import '../../../connections/domain/entities/connection_match.dart';
import '../../../connections/presentation/state/connections_controller.dart';
import '../../../safety/data/supabase_safety_repository.dart';
import '../../data/repositories/mock_discovery_repository.dart';
import '../../data/repositories/supabase_discovery_repository.dart';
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
    this.isLoading = false,
    this.errorMessage,
    this.lastDecision,
    this.lastProfileName,
    this.pendingMatch,
  });

  final List<DiscoveryProfile> profiles;
  final int currentIndex;
  final int currentPhotoIndex;
  final DiscoveryPreferences preferences;
  final bool isLoading;
  final String? errorMessage;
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
    bool? isLoading,
    String? errorMessage,
    DiscoveryDecisionType? lastDecision,
    String? lastProfileName,
    ConnectionMatch? pendingMatch,
    bool clearError = false,
    bool clearFeedback = false,
    bool clearPendingMatch = false,
  }) {
    return DiscoveryState(
      profiles: profiles ?? this.profiles,
      currentIndex: currentIndex ?? this.currentIndex,
      currentPhotoIndex: currentPhotoIndex ?? this.currentPhotoIndex,
      preferences: preferences ?? this.preferences,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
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
    ref.watch(accessControllerProvider.select((s) => s.isAuthenticated));
    final birthDate = ref.watch(
      accessControllerProvider.select((s) => s.birthDate),
    );
    final userAge = birthDate == null ? null : _ageFromBirthDate(birthDate);
    final defaults = DiscoveryPreferences.forUserAge(userAge);
    final supabaseRepo = ref.watch(supabaseDiscoveryRepositoryProvider);
    if (supabaseRepo != null) {
      unawaited(Future.microtask(() => refreshFromBackend(defaults)));
      return DiscoveryState(
        profiles: const [],
        currentIndex: 0,
        currentPhotoIndex: 0,
        preferences: defaults,
        isLoading: true,
      );
    }

    final repository = ref.watch(discoveryRepositoryProvider);
    final blockedIds = ref.watch(localBlockedProfilesProvider);
    final profiles = repository
        .fetchProfiles(defaults)
        .where((p) => !blockedIds.containsKey(p.id))
        .toList(growable: false);

    return DiscoveryState(
      profiles: profiles,
      currentIndex: 0,
      currentPhotoIndex: 0,
      preferences: defaults,
    );
  }

  Future<void> refreshFromBackend([DiscoveryPreferences? prefs]) async {
    final supabaseRepo = ref.read(supabaseDiscoveryRepositoryProvider);
    if (supabaseRepo == null) return;

    final targetPrefs = prefs ?? state.preferences;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final remoteProfiles = await supabaseRepo
          .fetchProfiles(targetPrefs)
          .timeout(const Duration(seconds: 10));
      final blockedIds = ref.read(localBlockedProfilesProvider);
      final profiles = remoteProfiles.isNotEmpty
          ? remoteProfiles
          : ref
                .read(discoveryRepositoryProvider)
                .fetchProfiles(targetPrefs)
                .where((p) => !blockedIds.containsKey(p.id))
                .toList(growable: false);
      state = DiscoveryState(
        profiles: profiles,
        currentIndex: 0,
        currentPhotoIndex: 0,
        preferences: targetPrefs,
        isLoading: false,
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'Failed to load Discovery profiles from Supabase',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        errorMessage:
            'No pudimos encontrar perfiles cerca tuyo en este momento. Revisá tu conexión o ajustá tus preferencias.',
      );
    }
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

    final isDemoProfile = ref
        .read(discoveryRepositoryProvider)
        .fetchProfiles(state.preferences)
        .any((demo) => demo.id == profile.id);

    final supabaseRepo = ref.read(supabaseDiscoveryRepositoryProvider);
    if (supabaseRepo != null && !isDemoProfile) {
      final previousIndex = state.currentIndex;
      unawaited(
        _recordSwipeOnBackend(
          supabaseRepo,
          profile,
          decision,
          previousIndex: previousIndex,
        ),
      );
      state = state.copyWith(
        currentIndex: previousIndex + 1,
        currentPhotoIndex: 0,
        lastDecision: decision,
        lastProfileName: profile.name,
      );
      return;
    }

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

  Future<void> _recordSwipeOnBackend(
    SupabaseDiscoveryRepository repo,
    DiscoveryProfile profile,
    DiscoveryDecisionType decision, {
    required int previousIndex,
  }) async {
    try {
      final matchId = await repo.recordSwipe(
        targetId: profile.id,
        decision: decision,
      );
      if (matchId != null) {
        await ref.read(connectionsControllerProvider.notifier).refresh();
        final match = ConnectionMatch(
          id: matchId,
          profile: profile,
          matchedAtLabel: 'Recién',
          messages: const [],
        );
        state = state.copyWith(pendingMatch: match);
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        'Failed to record swipe on Supabase',
        error: error,
        stackTrace: stackTrace,
      );
      // Roll back optimistic advance so the user can retry.
      if (state.currentIndex > previousIndex) {
        state = state.copyWith(
          currentIndex: previousIndex,
          currentPhotoIndex: 0,
          clearFeedback: true,
        );
      }
    }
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
    final supabaseRepo = ref.read(supabaseDiscoveryRepositoryProvider);
    if (supabaseRepo != null) {
      unawaited(refreshFromBackend(preferences));
      return;
    }

    final repository = ref.read(discoveryRepositoryProvider);
    final blockedIds = ref.read(localBlockedProfilesProvider);
    final filtered = repository
        .fetchProfiles(preferences)
        .where((p) => !blockedIds.containsKey(p.id))
        .toList(growable: false);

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

int _ageFromBirthDate(DateTime birthDate) {
  final now = DateTime.now();
  var age = now.year - birthDate.year;
  final hadBirthday =
      now.month > birthDate.month ||
      (now.month == birthDate.month && now.day >= birthDate.day);
  if (!hadBirthday) age -= 1;
  return age;
}
