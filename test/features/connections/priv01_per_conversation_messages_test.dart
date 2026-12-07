import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/features/connections/domain/entities/connection_match.dart';
import 'package:libermatch/features/discovery/domain/entities/discovery_profile.dart';

DiscoveryProfile _profile(String id, String name) {
  return DiscoveryProfile(
    id: id,
    name: name,
    age: 28,
    city: 'Buenos Aires',
    distanceBand: DistanceBand.values.first,
    shortBio: 'Bio corta',
    fullBio: 'Bio completa',
    intentions: [ConnectionIntention.values.first],
    interests: const ['Lectura'],
    photos: const [],
  );
}

void main() {
  group('PRIV-01 per-conversation message isolation', () {
    test(
      'less-active conversation retains its latest message independently of high-volume conversation',
      () {
        final highVolumeMessages = List.generate(
          50,
          (i) => ChatMessage(
            id: 'hv-$i',
            text: 'High volume #$i',
            isFromMe: i.isEven,
            timeLabel: '12:${i.toString().padLeft(2, '0')}',
          ),
        );
        final quietConversationMessages = [
          const ChatMessage(
            id: 'quiet-1',
            text: 'Hola, seguimos hablando?',
            isFromMe: false,
            timeLabel: 'Ayer',
          ),
        ];

        final highMatch = ConnectionMatch(
          id: 'match-high',
          profile: _profile('other-high', 'Camila'),
          matchedAtLabel: 'Hace 5 d',
          messages: highVolumeMessages,
        );
        final quietMatch = ConnectionMatch(
          id: 'match-quiet',
          profile: _profile('other-quiet', 'Sofía'),
          matchedAtLabel: 'Hace 5 d',
          messages: quietConversationMessages,
          hasUnread: true,
        );

        expect(highMatch.lastMessage?.id, 'hv-49');
        expect(quietMatch.lastMessage?.id, 'quiet-1');
        expect(quietMatch.lastMessage?.text, 'Hola, seguimos hablando?');
        expect(quietMatch.hasUnread, isTrue);
      },
    );
  });
}
