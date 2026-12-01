import 'package:flutter/foundation.dart';

import '../../../discovery/domain/entities/discovery_profile.dart';

/// Single chat message inside a mutual connection conversation.
@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isFromMe,
    required this.timeLabel,
  });

  final String id;
  final String text;
  final bool isFromMe;
  final String timeLabel;
}

/// Mutual connection created after both people express interest.
@immutable
class ConnectionMatch {
  const ConnectionMatch({
    required this.id,
    required this.profile,
    required this.matchedAtLabel,
    required this.messages,
    this.hasUnread = false,
  });

  final String id;
  final DiscoveryProfile profile;
  final String matchedAtLabel;
  final List<ChatMessage> messages;
  final bool hasUnread;

  bool get hasMessages => messages.isNotEmpty;

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  ConnectionMatch copyWith({List<ChatMessage>? messages, bool? hasUnread}) {
    return ConnectionMatch(
      id: id,
      profile: profile,
      matchedAtLabel: matchedAtLabel,
      messages: messages ?? this.messages,
      hasUnread: hasUnread ?? this.hasUnread,
    );
  }
}
