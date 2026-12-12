import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/editorial_network_image.dart';
import '../../../../shared/widgets/editorial_pressable.dart';
import '../../../connections/domain/entities/connection_match.dart';
import '../../../connections/presentation/state/connections_controller.dart';
import '../../../discovery/presentation/widgets/discovery_badges.dart';
import '../../../safety/data/supabase_safety_repository.dart';
import '../../../safety/presentation/widgets/block_profile_dialog.dart';
import '../../../safety/presentation/widgets/report_profile_sheet.dart';

/// Conversation view for a mutual connection.
class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({required this.matchId, super.key});

  final String matchId;

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  RealtimeChannel? _presenceChannel;
  bool _peerOnline = false;

  @override
  void initState() {
    super.initState();
    _initPresence();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(connectionsControllerProvider.notifier)
            .markAsRead(widget.matchId);
      }
    });
  }

  void _initPresence() {
    try {
      final client = Supabase.instance.client;
      final uid = client.auth.currentUser?.id;
      if (uid == null) return;

      final channel = client.channel('chat_presence:${widget.matchId}');
      channel
          .onPresenceSync((_) {
            final state = channel.presenceState();
            final otherOnline = state.any(
              (presence) => presence.presences.any(
                (item) => item.payload['user_id'] != uid,
              ),
            );
            if (mounted && otherOnline != _peerOnline) {
              setState(() => _peerOnline = otherOnline);
            }
          })
          .subscribe((status, _) async {
            if (status == RealtimeSubscribeStatus.subscribed) {
              await channel.track({'user_id': uid});
            }
          });
      _presenceChannel = channel;
    } catch (_) {
      // Offline/test mode: keep _peerOnline = false.
    }
  }

  @override
  void dispose() {
    final channel = _presenceChannel;
    if (channel != null) {
      try {
        Supabase.instance.client.removeChannel(channel);
      } catch (_) {}
    }
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;

      final client = Supabase.instance.client;
      final uid = client.auth.currentUser?.id;
      if (uid == null) return;

      final bytes = await picked.readAsBytes();
      final path =
          '${widget.matchId}/$uid/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await client.storage
          .from('chat-attachments')
          .uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );
      final signedUrl = await client.storage
          .from('chat-attachments')
          .createSignedUrl(path, 60 * 60 * 24 * 7);

      ref
          .read(connectionsControllerProvider.notifier)
          .sendMessage(widget.matchId, '[img:$signedUrl]');
      _scrollToBottom();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No pudimos enviar la imagen. Intentá de nuevo.'),
        ),
      );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    ref
        .read(connectionsControllerProvider.notifier)
        .sendMessage(widget.matchId, text);
    _messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final matches = ref.watch(connectionsControllerProvider);
    final matchIndex = matches.indexWhere((m) => m.id == widget.matchId);

    if (matchIndex == -1) {
      return Scaffold(
        backgroundColor: AppColors.warmPaper,
        appBar: AppBar(
          backgroundColor: AppColors.warmPaper,
          surfaceTintColor: Colors.transparent,
        ),
        body: Center(
          child: Text(
            'Esta conversación ya no está disponible.',
            style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.ink),
          ),
        ),
      );
    }

    final match = matches[matchIndex];
    final profile = match.profile;

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      appBar: AppBar(
        backgroundColor: AppColors.warmPaper,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipOval(
                  child: SizedBox(
                    width: 38,
                    height: 38,
                    child: EditorialPortraitBackdrop(
                      photo: profile.photos.first,
                    ),
                  ),
                ),
                if (_peerOnline)
                  Positioned(
                    right: -1,
                    bottom: -1,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.warmPaper,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${profile.name} ${profile.age}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    children: [
                      if (_peerOnline) ...[
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Color(0xFF22C55E),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        _peerOnline ? 'En línea' : 'Desconectado',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: _peerOnline
                              ? const Color(0xFF15803D)
                              : AppColors.ink.withValues(alpha: 0.56),
                          fontWeight: _peerOnline
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (profile.isVerified) ...[
              const SizedBox(width: 6),
              const VerifiedAccountBadge(),
            ],
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            key: const Key('chat_safety_menu'),
            icon: const Icon(Icons.more_horiz, color: AppColors.ink),
            color: AppColors.white,
            onSelected: (value) async {
              if (value == 'unmatch') {
                ref
                    .read(connectionsControllerProvider.notifier)
                    .removeConnection(match.id);
                Navigator.of(context).pop();
                return;
              }

              if (value == 'block') {
                final confirmed = await showBlockProfileDialog(
                  context,
                  profileName: profile.name,
                );
                if (confirmed != true || !context.mounted) return;
                final messenger = ScaffoldMessenger.maybeOf(context);
                final safetyRepo = ref.read(supabaseSafetyRepositoryProvider);
                if (!SupabaseSafetyRepository.isUuid(profile.id)) {
                  ref
                      .read(localBlockedProfilesProvider.notifier)
                      .block(profile.id, profile.name);
                } else if (safetyRepo != null) {
                  try {
                    await safetyRepo.blockUser(profile.id);
                  } catch (_) {
                    if (!context.mounted) return;
                    messenger
                      ?..clearSnackBars()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            'No pudimos bloquear a ${profile.name}. Intentá de nuevo.',
                          ),
                        ),
                      );
                    return;
                  }
                }
                if (!context.mounted) return;
                ref
                    .read(connectionsControllerProvider.notifier)
                    .removeConnection(match.id);
                Navigator.of(context).pop();
                messenger
                  ?..clearSnackBars()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        '${profile.name} fue bloqueado/a. Se cerró la conversación.',
                      ),
                    ),
                  );
                return;
              }

              if (value == 'report') {
                final submission = await showReportProfileSheet(
                  context,
                  profileName: profile.name,
                );
                if (submission == null || !context.mounted) return;
                final messenger = ScaffoldMessenger.maybeOf(context);
                final safetyRepo = ref.read(supabaseSafetyRepositoryProvider);
                if (submission.alsoBlock &&
                    !SupabaseSafetyRepository.isUuid(profile.id)) {
                  ref
                      .read(localBlockedProfilesProvider.notifier)
                      .block(profile.id, profile.name);
                } else if (safetyRepo != null) {
                  try {
                    await safetyRepo.submitReport(
                      targetUserId: profile.id,
                      reason: submission.reason,
                      details: submission.details,
                      alsoBlock: submission.alsoBlock,
                    );
                  } catch (_) {
                    if (!context.mounted) return;
                    messenger
                      ?..clearSnackBars()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            'No pudimos enviar el reporte sobre ${profile.name}. Intentá de nuevo.',
                          ),
                        ),
                      );
                    return;
                  }
                }
                if (!context.mounted) return;
                if (submission.alsoBlock) {
                  ref
                      .read(connectionsControllerProvider.notifier)
                      .removeConnection(match.id);
                  Navigator.of(context).pop();
                }
                messenger
                  ?..clearSnackBars()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        submission.alsoBlock
                            ? 'Reportamos y bloqueamos a ${profile.name}.'
                            : 'Gracias por avisarnos. Revisaremos tu reporte sobre ${profile.name}.',
                      ),
                    ),
                  );
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem<String>(
                value: 'unmatch',
                child: Text('Deshacer conexión'),
              ),
              PopupMenuItem<String>(
                value: 'block',
                child: Text('Bloquear a ${profile.name}'),
              ),
              PopupMenuItem<String>(
                value: 'report',
                child: Text(
                  'Reportar a ${profile.name}',
                  style: const TextStyle(color: AppColors.passCoral),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.ink.withValues(alpha: 0.08),
          ),
          Expanded(
            child: match.messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: SizedBox(
                              width: 88,
                              height: 112,
                              child: EditorialPortraitBackdrop(
                                photo: profile.photos.first,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Conectaron ${match.matchedAtLabel.toLowerCase()}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Saludá a ${profile.name} para iniciar la conversación.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.ink.withValues(alpha: 0.68),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: match.messages.length,
                    itemBuilder: (context, index) {
                      return _MessageBubble(message: match.messages[index]);
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border(
                  top: BorderSide(color: AppColors.ink.withValues(alpha: 0.08)),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('chat_attach_image_button'),
                    tooltip: 'Enviar imagen',
                    onPressed: _pickImage,
                    icon: const Icon(
                      Icons.photo_library_outlined,
                      color: AppColors.deepViolet,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Escribí un mensaje...',
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.ink.withValues(alpha: 0.45),
                        ),
                        filled: true,
                        fillColor: AppColors.warmPaper,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  EditorialPressable(
                    semanticLabel: 'Enviar mensaje',
                    haptic: EditorialHaptic.light,
                    borderRadius: BorderRadius.circular(999),
                    minSize: const Size(48, 48),
                    onPressed: _send,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: AppColors.deepViolet,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        size: 20,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMine = message.isFromMe;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.74,
        ),
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMine ? AppColors.deepViolet : AppColors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMine ? 18 : 4),
            bottomRight: Radius.circular(isMine ? 4 : 18),
          ),
          border: isMine
              ? null
              : Border.all(color: AppColors.ink.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: isMine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (message.text.startsWith('[img:') &&
                message.text.endsWith(']')) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: EditorialNetworkImage(
                  url: message.text.substring(5, message.text.length - 1),
                  width: 220,
                  alignment: Alignment.center,
                  errorWidget: Icon(
                    Icons.broken_image_outlined,
                    size: 40,
                    color: isMine ? AppColors.white : AppColors.ink,
                  ),
                ),
              ),
            ] else
              Text(
                message.text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isMine ? AppColors.white : AppColors.ink,
                  height: 1.4,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              message.timeLabel,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 11,
                color: isMine
                    ? AppColors.white.withValues(alpha: 0.72)
                    : AppColors.ink.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
