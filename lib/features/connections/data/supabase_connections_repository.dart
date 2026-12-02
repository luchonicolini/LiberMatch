import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/configuration/app_config_provider.dart';
import '../../discovery/data/repositories/supabase_discovery_repository.dart';
import '../../profile/data/supabase_profile_photos_repository.dart';
import '../domain/entities/connection_match.dart';

final supabaseConnectionsRepositoryProvider =
    Provider<SupabaseConnectionsRepository?>((ref) {
      final config = ref.watch(appConfigProvider);
      if (!config.hasSupabaseConfig) return null;
      return SupabaseConnectionsRepository(client: Supabase.instance.client);
    });

/// Persists mutual matches, chat messages, read receipts, and Realtime updates.
class SupabaseConnectionsRepository {
  SupabaseConnectionsRepository({required this._client});

  final SupabaseClient _client;

  Future<List<ConnectionMatch>> fetchMatches() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return const [];

    final matchRows = await _client
        .from('matches')
        .select('id, user_a, user_b, created_at')
        .order('created_at', ascending: false);

    if (matchRows.isEmpty) return const [];

    final partnerIds = <String>{};
    for (final row in matchRows) {
      final userA = row['user_a'] as String;
      final userB = row['user_b'] as String;
      partnerIds.add(userA == uid ? userB : userA);
    }

    final profileRows = await _client
        .from('profiles')
        .select(
          'id, display_name, birth_date, city, distance_band, bio, '
          'occupation, exercise_habit, pets_habit, drink_habit, smoke_habit, '
          'prompt_question, prompt_answer, '
          'intentions, interests, is_verified, is_founder_gold, founder_gold_visible',
        )
        .inFilter('id', partnerIds.toList());

    final profilesById = <String, Map<String, dynamic>>{
      for (final p in profileRows) p['id'] as String: p,
    };

    final photosRepo = SupabaseProfilePhotosRepository(client: _client);
    final signedByUser = partnerIds.isEmpty
        ? const <String, List<SignedProfilePhoto>>{}
        : await photosRepo.fetchSignedPhotosForUsers(partnerIds.toList());

    final matchIds = matchRows.map((m) => m['id'] as String).toList();
    final messageRows = await _client
        .from('messages')
        .select('id, match_id, sender_id, body, read_at, created_at')
        .inFilter('match_id', matchIds)
        .order('created_at', ascending: true);

    final messagesByMatch = <String, List<ChatMessage>>{};
    final unreadMatches = <String>{};

    for (final msg in messageRows) {
      final matchId = msg['match_id'] as String;
      final senderId = msg['sender_id'] as String;
      final isFromMe = senderId == uid;
      if (!isFromMe && msg['read_at'] == null) {
        unreadMatches.add(matchId);
      }

      final createdAt = DateTime.tryParse(msg['created_at'] as String? ?? '');
      final timeLabel = createdAt != null
          ? '${createdAt.toLocal().hour.toString().padLeft(2, '0')}:'
                '${createdAt.toLocal().minute.toString().padLeft(2, '0')}'
          : '';

      messagesByMatch
          .putIfAbsent(matchId, () => [])
          .add(
            ChatMessage(
              id: msg['id'] as String,
              text: msg['body'] as String,
              isFromMe: isFromMe,
              timeLabel: timeLabel,
            ),
          );
    }

    final result = <ConnectionMatch>[];
    for (final row in matchRows) {
      final matchId = row['id'] as String;
      final userA = row['user_a'] as String;
      final userB = row['user_b'] as String;
      final partnerId = userA == uid ? userB : userA;
      final profileRow = profilesById[partnerId];
      if (profileRow == null) continue;

      final profile = SupabaseDiscoveryRepository.mapRowToDiscoveryProfile(
        profileRow,
        signedPhotos: signedByUser[partnerId],
      );
      if (profile == null) continue;

      result.add(
        ConnectionMatch(
          id: matchId,
          profile: profile,
          matchedAtLabel: 'Recién',
          messages: messagesByMatch[matchId] ?? const [],
          hasUnread: unreadMatches.contains(matchId),
        ),
      );
    }

    return result;
  }

  Future<void> sendMessage({
    required String matchId,
    required String text,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return;

    await _client.from('messages').insert({
      'match_id': matchId,
      'sender_id': uid,
      'body': text.trim(),
    });
  }

  Future<void> markAsRead(String matchId) async {
    await _client.rpc('mark_messages_read', params: {'p_match_id': matchId});
  }

  Future<void> removeConnection(String matchId) async {
    await _client.from('matches').delete().eq('id', matchId);
  }

  RealtimeChannel subscribeToMessages(void Function() onMessageInserted) {
    return _client
        .channel('public:messages')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (_) => onMessageInserted(),
        )
        .subscribe();
  }
}
