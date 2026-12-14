import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(connectionsControllerProvider.notifier)
            .markAsRead(widget.matchId);
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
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
            ClipOval(
              child: SizedBox(
                width: 38,
                height: 38,
                child: EditorialPortraitBackdrop(photo: profile.photos.first),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                '${profile.name} ${profile.age}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (profile.isDemoProfile)
              const Padding(
                padding: EdgeInsets.only(left: 6),
                child: DemoProfileBadge(),
              )
            else if (profile.isVerified) ...[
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
                final safetyRepo = ref.read(supabaseSafetyRepositoryProvider);
                if (safetyRepo != null) {
                  await safetyRepo.blockUser(profile.id);
                }
                if (!context.mounted) return;
                final messenger = ScaffoldMessenger.maybeOf(context);
                ref
                    .read(connectionsControllerProvider.notifier)
                    .removeConnection(match.id);
                Navigator.of(context).pop();
                messenger?.showSnackBar(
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
                final safetyRepo = ref.read(supabaseSafetyRepositoryProvider);
                if (safetyRepo != null) {
                  await safetyRepo.submitReport(
                    targetUserId: profile.id,
                    reason: submission.reason,
                    details: submission.details,
                    alsoBlock: submission.alsoBlock,
                  );
                }
                if (!context.mounted) return;
                if (submission.alsoBlock) {
                  ref
                      .read(connectionsControllerProvider.notifier)
                      .removeConnection(match.id);
                  Navigator.of(context).pop();
                }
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
