import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../discovery/domain/entities/discovery_profile.dart';
import '../../domain/entities/connection_match.dart';

final connectionsControllerProvider =
    NotifierProvider<ConnectionsController, List<ConnectionMatch>>(
      ConnectionsController.new,
    );

/// In-memory demo store for mutual matches and conversations until backend
/// persistence and RLS are connected.
class ConnectionsController extends Notifier<List<ConnectionMatch>> {
  @override
  List<ConnectionMatch> build() {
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
              toneHexTop: 0xFFE6C8B6,
              toneHexBottom: 0xFF3E3147,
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

    state = [
      for (final match in state)
        if (match.id == matchId)
          match.copyWith(
            hasUnread: false,
            messages: [
              ...match.messages,
              ChatMessage(
                id: 'msg-${now.microsecondsSinceEpoch}',
                text: text,
                isFromMe: true,
                timeLabel: '$hour:$minute',
              ),
            ],
          )
        else
          match,
    ];
  }

  void markAsRead(String matchId) {
    state = [
      for (final match in state)
        if (match.id == matchId && match.hasUnread)
          match.copyWith(hasUnread: false)
        else
          match,
    ];
  }

  void removeConnection(String matchId) {
    state = state.where((m) => m.id != matchId).toList(growable: false);
  }
}
