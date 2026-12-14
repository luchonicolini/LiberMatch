import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/editorial_pressable.dart';
import '../../discovery/presentation/widgets/discovery_badges.dart';
import '../../messaging/presentation/pages/chat_page.dart';
import '../domain/entities/connection_match.dart';
import 'state/connections_controller.dart';

/// Connections destination displaying mutual matches and quick chat access.
class ConnectionsPage extends ConsumerWidget {
  const ConnectionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final matches = ref.watch(connectionsControllerProvider);
    final newMatches = matches.where((m) => !m.hasMessages).toList();

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      body: SafeArea(
        bottom: false,
        child: matches.isEmpty
            ? _EmptyConnectionsView(
                onExplore: () => context.goNamed(AppRoutes.discoveryName),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.xl,
                ),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Conexiones',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: AppColors.ink,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.ink.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Text(
                          '${matches.length} ${matches.length == 1 ? 'conexión' : 'conexiones'}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontSize: 12,
                            color: AppColors.deepViolet,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (newMatches.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Nuevas conexiones',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      height: 118,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: newMatches.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final match = newMatches[index];
                          return _NewMatchTile(
                            match: match,
                            onTap: () => _openChat(context, match.id),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Todas tus conexiones',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final match in matches) ...[
                    _ConnectionCard(
                      match: match,
                      onTap: () => _openChat(context, match.id),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ),
      ),
    );
  }

  void _openChat(BuildContext context, String matchId) {
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(builder: (_) => ChatPage(matchId: matchId)),
    );
  }
}

class _NewMatchTile extends StatelessWidget {
  const _NewMatchTile({required this.match, required this.onTap});

  final ConnectionMatch match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final profile = match.profile;
    return EditorialPressable(
      haptic: EditorialHaptic.selection,
      onPressed: onTap,
      child: SizedBox(
        width: 78,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.deepViolet, width: 2),
              ),
              child: ClipOval(
                child: SizedBox(
                  width: 68,
                  height: 68,
                  child: EditorialPortraitBackdrop(photo: profile.photos.first),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              profile.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectionCard extends StatelessWidget {
  const _ConnectionCard({required this.match, required this.onTap});

  final ConnectionMatch match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = match.profile;
    final subtitle = match.lastMessage?.text ?? 'Tocá para iniciar la charla';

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
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: 56,
                height: 68,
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
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.ink.withValues(alpha: 0.68),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.ink.withValues(alpha: 0.45),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyConnectionsView extends StatelessWidget {
  const _EmptyConnectionsView({required this.onExplore});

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
              Icons.workspaces_outline,
              size: 40,
              color: AppColors.deepViolet,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Todavía no hay conexiones',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Cuando dos personas se eligen en Descubrir, aparecen acá para empezar a charlar.',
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
