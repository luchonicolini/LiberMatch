import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/editorial_pressable.dart';
import '../../connections/domain/entities/connection_match.dart';
import '../../connections/presentation/state/connections_controller.dart';
import '../../discovery/presentation/widgets/discovery_badges.dart';
import '../../safety/data/supabase_safety_repository.dart';
import '../../safety/presentation/widgets/block_profile_dialog.dart';
import 'pages/chat_page.dart';

/// Messages destination showing active mutual-match conversations.
class MessagingPage extends ConsumerWidget {
  const MessagingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final matches = ref.watch(connectionsControllerProvider);
    final activeChats = matches.where((m) => m.hasMessages).toList();
    final topMatches = matches;

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      body: SafeArea(
        bottom: false,
        child: matches.isEmpty
            ? _EmptyMessagingView(
                onExplore: () => context.goNamed(AppRoutes.discoveryName),
              )
            : SlidableAutoCloseBehavior(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.xl,
                  ),
                  children: [
                    Text(
                      'Mensajes',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                    if (topMatches.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Tus matches',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.ink.withValues(alpha: 0.65),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        height: 168,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: topMatches.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: AppSpacing.sm),
                          itemBuilder: (context, index) {
                            final match = topMatches[index];
                            return EditorialPressable(
                              haptic: EditorialHaptic.selection,
                              borderRadius: BorderRadius.circular(18),
                              onPressed: () => _openChat(context, match.id),
                              child: Container(
                                width: 118,
                                height: 168,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: AppColors.ink.withValues(
                                      alpha: 0.08,
                                    ),
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    EditorialPortraitBackdrop(
                                      photo: match.profile.photos.first,
                                    ),
                                    Positioned.fill(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.black.withValues(
                                                alpha: 0.08,
                                              ),
                                              Colors.transparent,
                                              Colors.black.withValues(
                                                alpha: 0.72,
                                              ),
                                            ],
                                            stops: const [0.0, 0.45, 1.0],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      right: 6,
                                      child: GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => _confirmDeleteChat(
                                          context,
                                          ref,
                                          match,
                                        ),
                                        child: Semantics(
                                          button: true,
                                          label:
                                              'Eliminar a ${match.profile.name}',
                                          child: Container(
                                            padding: const EdgeInsets.all(5),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withValues(
                                                alpha: 0.42,
                                              ),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.close_rounded,
                                              size: 14,
                                              color: AppColors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: 10,
                                      right: 10,
                                      bottom: 10,
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              match.profile.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.labelLarge
                                                  ?.copyWith(
                                                    color: AppColors.white,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                          if (match.profile.isVerified) ...[
                                            const SizedBox(width: 4),
                                            const Icon(
                                              Icons.verified_rounded,
                                              size: 15,
                                              color: AppColors.verifiedBlue,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Conversaciones',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (activeChats.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.ink.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Column(
                          children: [
                            TweenAnimationBuilder<double>(
                              tween: Tween<double>(
                                begin: MediaQuery.disableAnimationsOf(context)
                                    ? 1.0
                                    : 0.0,
                                end: 1.0,
                              ),
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, child) {
                                return Opacity(
                                  opacity: value,
                                  child: Transform.scale(
                                    scale: 0.92 + (0.08 * value),
                                    child: child,
                                  ),
                                );
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.asset(
                                  'assets/branding/match_empty_state_illustration.jpg',
                                  width: 140,
                                  height: 140,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const SizedBox(
                                        width: 80,
                                        height: 80,
                                        child: Icon(
                                          Icons.chat_bubble_outline_rounded,
                                          size: 40,
                                          color: AppColors.deepViolet,
                                        ),
                                      ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.lavender.withValues(
                                  alpha: 0.22,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'NUEVA CONEXIÓN',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.deepViolet,
                                  letterSpacing: 1.0,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Rompé el hielo',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Ya conectaron. Enviá un primer mensaje para empezar la conversación.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.ink.withValues(alpha: 0.72),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      for (final match in activeChats) ...[
                        Slidable(
                          key: ValueKey<String>('chat_slidable_${match.id}'),
                          groupTag: 'messaging_chats',
                          startActionPane: match.hasUnread
                              ? ActionPane(
                                  motion: const DrawerMotion(),
                                  extentRatio: 0.28,
                                  children: [
                                    SlidableAction(
                                      onPressed: (_) {
                                        ref
                                            .read(
                                              connectionsControllerProvider
                                                  .notifier,
                                            )
                                            .markAsRead(match.id);
                                      },
                                      backgroundColor: AppColors.deepViolet,
                                      foregroundColor: AppColors.white,
                                      icon: Icons.mark_chat_read_outlined,
                                      label: 'Leído',
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ],
                                )
                              : null,
                          endActionPane: ActionPane(
                            motion: const DrawerMotion(),
                            extentRatio: 0.48,
                            children: [
                              SlidableAction(
                                onPressed: (_) =>
                                    _confirmBlock(context, ref, match),
                                backgroundColor: AppColors.ink,
                                foregroundColor: AppColors.white,
                                icon: Icons.block_rounded,
                                label: 'Bloquear',
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(20),
                                ),
                              ),
                              SlidableAction(
                                onPressed: (_) =>
                                    _confirmDeleteChat(context, ref, match),
                                backgroundColor: AppColors.passCoral,
                                foregroundColor: AppColors.white,
                                icon: Icons.delete_outline_rounded,
                                label: 'Borrar',
                                borderRadius: const BorderRadius.horizontal(
                                  right: Radius.circular(20),
                                ),
                              ),
                            ],
                          ),
                          child: _ConversationRow(
                            match: match,
                            onTap: () => _openChat(context, match.id),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                  ],
                ),
              ),
      ),
    );
  }

  void _openChat(BuildContext context, String matchId) {
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(builder: (_) => ChatPage(matchId: matchId)),
    );
  }

  Future<void> _confirmDeleteChat(
    BuildContext context,
    WidgetRef ref,
    ConnectionMatch match,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('¿Borrar chat con ${match.profile.name}?'),
        content: const Text(
          'Se eliminará la conversación y el match de tu lista.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.passCoral,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    ref.read(connectionsControllerProvider.notifier).removeConnection(match.id);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text('Se borró la conversación con ${match.profile.name}.'),
      ),
    );
  }

  Future<void> _confirmBlock(
    BuildContext context,
    WidgetRef ref,
    ConnectionMatch match,
  ) async {
    final confirmed = await showBlockProfileDialog(
      context,
      profileName: match.profile.name,
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final safetyRepo = ref.read(supabaseSafetyRepositoryProvider);
    if (!SupabaseSafetyRepository.isUuid(match.profile.id)) {
      ref
          .read(localBlockedProfilesProvider.notifier)
          .block(match.profile.id, match.profile.name);
    } else if (safetyRepo != null) {
      try {
        await safetyRepo.blockUser(match.profile.id);
      } catch (_) {
        if (!context.mounted) return;
        messenger
          ?..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'No pudimos bloquear a ${match.profile.name}. Intentá de nuevo.',
              ),
            ),
          );
        return;
      }
    }
    if (!context.mounted) return;
    ref.read(connectionsControllerProvider.notifier).removeConnection(match.id);
    messenger
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text('Bloqueaste a ${match.profile.name}.')),
      );
  }
}

class _ConversationRow extends StatelessWidget {
  const _ConversationRow({required this.match, required this.onTap});

  final ConnectionMatch match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = match.profile;
    final last = match.lastMessage!;

    return EditorialPressable(
      haptic: EditorialHaptic.selection,
      borderRadius: BorderRadius.circular(20),
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.ink.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            ClipOval(
              child: SizedBox(
                width: 54,
                height: 54,
                child: EditorialPortraitBackdrop(photo: profile.photos.first),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          profile.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (profile.isVerified) ...[
                        const SizedBox(width: 6),
                        const VerifiedAccountBadge(),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    last.isFromMe ? 'Vos: ${last.text}' : last.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: match.hasUnread
                          ? AppColors.ink
                          : AppColors.ink.withValues(alpha: 0.68),
                      fontWeight: match.hasUnread
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  last.timeLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                    color: AppColors.ink.withValues(alpha: 0.52),
                  ),
                ),
                const SizedBox(height: 6),
                if (match.hasUnread)
                  Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: AppColors.deepViolet,
                      shape: BoxShape.circle,
                    ),
                  )
                else
                  const SizedBox(height: 9),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyMessagingView extends StatelessWidget {
  const _EmptyMessagingView({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.chat_bubble_outline,
              size: 40,
              color: AppColors.deepViolet,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Sin mensajes todavía',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Las conversaciones se habilitan después de una conexión mutua.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.ink.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            EditorialPressable(
              haptic: EditorialHaptic.medium,
              borderRadius: BorderRadius.circular(999),
              onPressed: onExplore,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.deepViolet,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Ir a Descubrir',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
