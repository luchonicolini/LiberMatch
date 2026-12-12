import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/logging/app_logger.dart';
import '../../../authentication/presentation/state/access_controller.dart';
import '../../../discovery/domain/entities/discovery_profile.dart';
import '../../data/supabase_connections_repository.dart';
import '../../domain/entities/connection_match.dart';

final connectionsControllerProvider =
    NotifierProvider<ConnectionsController, List<ConnectionMatch>>(
      ConnectionsController.new,
    );

/// Manages mutual matches and conversations, backed by Supabase + Realtime
/// when configured or an in-memory demo store for local UI preview/tests.
class ConnectionsController extends Notifier<List<ConnectionMatch>> {
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static bool _isRemoteMatchId(String matchId) =>
      _uuidPattern.hasMatch(matchId);

  RealtimeChannel? _messagesChannel;

  @override
  List<ConnectionMatch> build() {
    ref.watch(accessControllerProvider.select((s) => s.isAuthenticated));
    final supabaseRepo = ref.watch(supabaseConnectionsRepositoryProvider);
    _messagesChannel?.unsubscribe();
    _messagesChannel = null;

    if (supabaseRepo != null) {
      _messagesChannel = supabaseRepo.subscribeToMessages((newRecord) {
        _applyRealtimeMessage(
          newRecord,
          currentUserId: supabaseRepo.currentUserId,
        );
      });
      ref.onDispose(() {
        _messagesChannel?.unsubscribe();
      });
      unawaited(refresh());
      return const [];
    }

    return const [
      ConnectionMatch(
        id: 'match-sofia',
        matchedAtLabel: 'Ayer',
        hasUnread: true,
        profile: DiscoveryProfile(
          id: 'profile-sofia',
          name: 'Sofía',
          age: 27,
          city: 'CABA',
          distanceBand: DistanceBand.under5Km,
          intentions: [
            ConnectionIntention.seriousRelationship,
            ConnectionIntention.meetPeople,
          ],
          shortBio:
              'Economista, fan del café filtrado y las caminatas por Palermo.',
          fullBio:
              'Economista y lectora curiosa. Disfruto las charlas largas sobre libros, proyectos personales y buena comida.',
          interests: ['Economía', 'Café', 'Lectura', 'Viajes'],
          isVerified: true,
          photos: [
            DiscoveryPhoto(
              id: 'sof-1',
              semanticLabel: 'Retrato de Sofía',
              assetPath: 'assets/demo/sofia_1.jpg',
              toneHexTop: 0xFFE6C8B6,
              toneHexBottom: 0xFF3E3147,
            ),
            DiscoveryPhoto(
              id: 'sof-2',
              semanticLabel: 'Sofía tomando café filtrado con un libro',
              assetPath: 'assets/demo/sofia_2.jpg',
              toneHexTop: 0xFFE0C3B0,
              toneHexBottom: 0xFF33283B,
            ),
            DiscoveryPhoto(
              id: 'sof-3',
              semanticLabel: 'Sofía caminando por un parque en Palermo',
              assetPath: 'assets/demo/sofia_3.jpg',
              toneHexTop: 0xFFE8CEBC,
              toneHexBottom: 0xFF42344C,
            ),
          ],
        ),
        messages: [
          ChatMessage(
            id: 'msg-1',
            text: '¡Hola! Qué bueno coincidir por acá.',
            isFromMe: false,
            timeLabel: '19:40',
          ),
          ChatMessage(
            id: 'msg-2',
            text: '¿Cómo arrancaste la semana?',
            isFromMe: false,
            timeLabel: '19:41',
          ),
        ],
      ),
    ];
  }

  Future<void> refresh() async {
    final supabaseRepo = ref.read(supabaseConnectionsRepositoryProvider);
    if (supabaseRepo == null) return;

    try {
      state = await supabaseRepo.fetchMatches();
    } catch (error, stackTrace) {
      AppLogger.error(
        'Failed to load matches from Supabase',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Registers a mutual match from Discovery if not already present.
  ConnectionMatch addMatchFromProfile(DiscoveryProfile profile) {
    final existingIndex = state.indexWhere((m) => m.profile.id == profile.id);
    if (existingIndex != -1) {
      return state[existingIndex];
    }

    final created = ConnectionMatch(
      id: 'match-${profile.id}',
      profile: profile,
      matchedAtLabel: 'Recién',
      messages: const [],
    );
    state = [created, ...state];
    return created;
  }

  void sendMessage(String matchId, String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) return;

    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');

    final optimisticId = 'msg-${now.microsecondsSinceEpoch}';
    state = [
      for (final match in state)
        if (match.id == matchId)
          match.copyWith(
            hasUnread: false,
            messages: [
              ...match.messages,
              ChatMessage(
                id: optimisticId,
                text: text,
                isFromMe: true,
                timeLabel: '$hour:$minute',
              ),
            ],
          )
        else
          match,
    ];

    final supabaseRepo = ref.read(supabaseConnectionsRepositoryProvider);
    if (supabaseRepo != null && _isRemoteMatchId(matchId)) {
      unawaited(
        supabaseRepo.sendMessage(matchId: matchId, text: text).catchError((
          Object error,
          StackTrace stackTrace,
        ) {
          AppLogger.error(
            'Failed to send message to Supabase',
            error: error,
            stackTrace: stackTrace,
          );
          // Roll back optimistic message so UI never shows an unsent message.
          state = [
            for (final match in state)
              if (match.id == matchId)
                match.copyWith(
                  messages: match.messages
                      .where((m) => m.id != optimisticId)
                      .toList(),
                )
              else
                match,
          ];
        }),
      );
    }
  }

  void markAsRead(String matchId) {
    state = [
      for (final match in state)
        if (match.id == matchId && match.hasUnread)
          match.copyWith(hasUnread: false)
        else
          match,
    ];

    final supabaseRepo = ref.read(supabaseConnectionsRepositoryProvider);
    if (supabaseRepo != null && _isRemoteMatchId(matchId)) {
      unawaited(
        supabaseRepo.markAsRead(matchId).catchError((
          Object error,
          StackTrace stackTrace,
        ) {
          AppLogger.error(
            'Failed to mark messages read on Supabase',
            error: error,
            stackTrace: stackTrace,
          );
        }),
      );
    }
  }

  void removeConnection(String matchId) {
    state = state.where((m) => m.id != matchId).toList(growable: false);

    final supabaseRepo = ref.read(supabaseConnectionsRepositoryProvider);
    if (supabaseRepo != null && _isRemoteMatchId(matchId)) {
      unawaited(
        supabaseRepo.removeConnection(matchId).catchError((
          Object error,
          StackTrace stackTrace,
        ) {
          AppLogger.error(
            'Failed to remove connection on Supabase',
            error: error,
            stackTrace: stackTrace,
          );
        }),
      );
    }
  }

  void _applyRealtimeMessage(
    Map<String, dynamic> record, {
    required String? currentUserId,
  }) {
    final matchId = record['match_id'] as String?;
    final msgId = record['id'] as String?;
    final senderId = record['sender_id'] as String?;
    final body = record['body'] as String?;
    if (matchId == null || msgId == null || body == null) return;

    final isFromMe = currentUserId != null && senderId == currentUserId;
    final createdAt = DateTime.tryParse(record['created_at'] as String? ?? '');
    final timeLabel = createdAt != null
        ? '${createdAt.toLocal().hour.toString().padLeft(2, '0')}:'
              '${createdAt.toLocal().minute.toString().padLeft(2, '0')}'
        : '';

    state = [
      for (final match in state)
        if (match.id == matchId && !match.messages.any((m) => m.id == msgId))
          match.copyWith(
            hasUnread: isFromMe ? match.hasUnread : true,
            messages: [
              ...match.messages,
              ChatMessage(
                id: msgId,
                text: body,
                isFromMe: isFromMe,
                timeLabel: timeLabel,
              ),
            ],
          )
        else
          match,
    ];
  }
}
