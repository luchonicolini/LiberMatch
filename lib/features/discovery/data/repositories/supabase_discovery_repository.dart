import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/configuration/app_config_provider.dart';
import '../../../authentication/domain/access_state.dart';
import '../../../profile/data/supabase_profile_photos_repository.dart';
import '../../domain/entities/discovery_preferences.dart';
import '../../domain/entities/discovery_profile.dart';
import '../../presentation/state/discovery_controller.dart';

final supabaseDiscoveryRepositoryProvider =
    Provider<SupabaseDiscoveryRepository?>((ref) {
      final config = ref.watch(appConfigProvider);
      if (!config.hasSupabaseConfig) return null;
      return SupabaseDiscoveryRepository(client: Supabase.instance.client);
    });

/// Reads eligible Discovery profiles and records swipes via Supabase RPC.
class SupabaseDiscoveryRepository {
  SupabaseDiscoveryRepository({required this._client});

  final SupabaseClient _client;

  Future<DateTime?> upsertMyLocation({
    required double latitude,
    required double longitude,
    double? accuracyMeters,
  }) async {
    final result = await _client.rpc(
      'upsert_my_location',
      params: {
        'p_lat': latitude,
        'p_lng': longitude,
        'p_accuracy_meters': ?accuracyMeters,
      },
    );
    return result is String ? DateTime.tryParse(result) : null;
  }

  Future<void> updateDiscoveryRadiusKm(int radiusKm) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return;
    final clamped = radiusKm.clamp(1, 100);
    await _client
        .from('profiles')
        .update({'discovery_radius_km': clamped})
        .eq('id', uid);
  }

  Future<List<DiscoveryProfile>> fetchProfiles(
    DiscoveryPreferences preferences, {
    double? afterDistanceM,
    String? afterId,
    DateTime? locationUpdatedAt,
    int? radiusKm,
  }) async {
    if (!preferences.discoveryEnabled) return const [];

    final uid = _client.auth.currentUser?.id;
    if (uid == null) return const [];

    final rawRows = await _client.rpc(
      'get_discovery_profiles',
      params: {
        'p_verified_only': preferences.verifiedOnly,
        'p_limit': 40,
        'p_after_distance_m': ?afterDistanceM,
        'p_after_id': ?afterId,
        if (locationUpdatedAt != null)
          'p_location_updated_at': locationUpdatedAt.toUtc().toIso8601String(),
        'p_radius_km': ?radiusKm,
      },
    );
    final candidateRows = (rawRows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .toList();
    final candidateIds = candidateRows
        .map((row) => row['id'] as String)
        .toList();

    final photosRepo = SupabaseProfilePhotosRepository(client: _client);
    final signedByUser = candidateIds.isEmpty
        ? const <String, List<SignedProfilePhoto>>{}
        : await photosRepo.fetchSignedPhotosForUsers(candidateIds);

    final profiles = <DiscoveryProfile>[];

    for (final row in candidateRows) {
      final id = row['id'] as String;
      final mapped = mapRowToDiscoveryProfile(
        row,
        signedPhotos: signedByUser[id],
      );
      if (mapped == null) continue;

      if (mapped.age < preferences.minAge || mapped.age > preferences.maxAge) {
        if (!preferences.expandAgeIfEmpty) continue;
      }
      if (mapped.distanceBand.maxKm > preferences.maxDistanceKm) {
        if (!preferences.expandDistanceIfEmpty) continue;
      }
      if (preferences.selectedIntentions.isNotEmpty &&
          mapped.intentions.isNotEmpty &&
          !mapped.intentions.any(preferences.selectedIntentions.contains)) {
        continue;
      }

      profiles.add(mapped);
    }

    return profiles;
  }

  /// Calls `public.record_swipe` RPC; returns the `match_id` if a mutual match
  /// was created, or `null` otherwise.
  Future<String?> recordSwipe({
    required String targetId,
    required DiscoveryDecisionType decision,
  }) async {
    final result = await _client.rpc(
      'record_swipe',
      params: {
        'p_target_id': targetId,
        'p_decision': decision == DiscoveryDecisionType.connect
            ? 'like'
            : 'pass',
      },
    );
    return result as String?;
  }

  static DiscoveryProfile? mapRowToDiscoveryProfile(
    Map<String, dynamic> row, {
    List<SignedProfilePhoto>? signedPhotos,
  }) {
    final id = row['id'] as String?;
    final name = row['display_name'] as String?;
    final ageYears = row['age_years'] as int?;
    int? resolvedAge = ageYears;
    if (resolvedAge == null) {
      final rawBirthDate = row['birth_date'] as String?;
      final birthDate = rawBirthDate != null
          ? DateTime.tryParse(rawBirthDate)
          : null;
      if (birthDate != null && AccessState.isAtLeast18(birthDate)) {
        resolvedAge = _ageYears(birthDate);
      }
    }
    if (id == null || name == null || resolvedAge == null || resolvedAge < 18) {
      return null;
    }

    final age = resolvedAge;

    final distanceBand = _parseDistanceBand(row['distance_band'] as String?);
    final intentionsRaw = (row['intentions'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList();
    final intentions = intentionsRaw
        .map(_parseIntention)
        .whereType<ConnectionIntention>()
        .toList();
    final interests = (row['interests'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList();

    final bio = (row['bio'] as String?) ?? '';
    final occupation = (row['occupation'] as String?)?.trim();
    final promptQuestion = (row['prompt_question'] as String?)?.trim();
    final promptAnswer = (row['prompt_answer'] as String?)?.trim();
    final lifestyle = <({String label, String value})>[
      if (row['exercise_habit'] is String &&
          (row['exercise_habit'] as String).isNotEmpty)
        (label: 'Entreno', value: row['exercise_habit'] as String),
      if (row['pets_habit'] is String &&
          (row['pets_habit'] as String).isNotEmpty)
        (label: 'Mascotas', value: row['pets_habit'] as String),
      if (row['drink_habit'] is String &&
          (row['drink_habit'] as String).isNotEmpty)
        (label: 'Bebida', value: row['drink_habit'] as String),
      if (row['smoke_habit'] is String &&
          (row['smoke_habit'] as String).isNotEmpty)
        (label: 'Tabaco', value: row['smoke_habit'] as String),
      if (row['children_preference'] is String &&
          (row['children_preference'] as String).isNotEmpty)
        (label: 'Hijos', value: row['children_preference'] as String),
      if (row['zodiac_sign'] is String &&
          (row['zodiac_sign'] as String).isNotEmpty)
        (label: 'Signo', value: row['zodiac_sign'] as String),
    ];
    final isFounderGold = (row['is_founder_gold'] as bool?) ?? false;
    final founderVisible = (row['founder_gold_visible'] as bool?) ?? false;

    final validSigned = (signedPhotos ?? const [])
        .where((p) => p.signedUrl != null && p.signedUrl!.isNotEmpty)
        .toList();

    final resolvedPhotos = validSigned.isNotEmpty
        ? [
            for (var i = 0; i < validSigned.length; i++)
              DiscoveryPhoto(
                id: validSigned[i].id,
                semanticLabel: i == 0
                    ? 'Retrato principal de $name'
                    : 'Foto ${i + 1} de $name',
                toneHexTop: 0xFFE8CCB3,
                toneHexBottom: 0xFF3E3548,
                networkUrl: validSigned[i].signedUrl,
              ),
          ]
        : [
            DiscoveryPhoto(
              id: 'photo-$id-0',
              semanticLabel: 'Retrato de $name',
              toneHexTop: 0xFFE8CCB3,
              toneHexBottom: 0xFF3E3548,
            ),
          ];

    return DiscoveryProfile(
      id: id,
      name: name,
      age: age,
      city: (row['city'] as String?) ?? '',
      distanceBand: distanceBand,
      intentions: intentions.isEmpty
          ? const [ConnectionIntention.meetPeople]
          : intentions,
      shortBio: bio,
      fullBio: bio,
      interests: interests,
      occupation: occupation == null || occupation.isEmpty ? null : occupation,
      promptQuestion: promptQuestion == null || promptQuestion.isEmpty
          ? null
          : promptQuestion,
      promptAnswer: promptAnswer == null || promptAnswer.isEmpty
          ? null
          : promptAnswer,
      lifestyle: lifestyle,
      isVerified: (row['is_verified'] as bool?) ?? false,
      isFounderGold: isFounderGold && founderVisible,
      photos: resolvedPhotos,
    );
  }

  static int _ageYears(DateTime birthDate) {
    final now = DateTime.now();
    var age = now.year - birthDate.year;
    final hadBirthday =
        now.month > birthDate.month ||
        (now.month == birthDate.month && now.day >= birthDate.day);
    if (!hadBirthday) age -= 1;
    return age;
  }

  static DistanceBand _parseDistanceBand(String? raw) {
    return switch (raw) {
      'under_5_km' => DistanceBand.under5Km,
      'ten_to_25_km' => DistanceBand.tenTo25Km,
      _ => DistanceBand.fiveTo10Km,
    };
  }

  static ConnectionIntention? _parseIntention(String raw) {
    for (final value in ConnectionIntention.values) {
      if (value.name == raw || value.label == raw) return value;
    }
    return null;
  }
}
