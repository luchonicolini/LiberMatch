import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/editorial_pressable.dart';
import '../../connections/domain/entities/connection_match.dart';
import '../../discovery/domain/entities/discovery_profile.dart';
import '../../discovery/presentation/pages/discovery_profile_detail_page.dart';
import '../../discovery/presentation/widgets/discovery_badges.dart';
import '../../discovery/presentation/widgets/match_celebration_dialog.dart';
import '../../messaging/presentation/pages/chat_page.dart';
import '../../safety/data/supabase_safety_repository.dart';
import 'state/likes_controller.dart';

enum _LikesTab { likedYou, viewedYou }

/// Likes destination with two views: "Les gustaste" (incoming likes) and
/// "Vieron tu perfil" (recent profile visits in demo mode).
class LikesPage extends ConsumerStatefulWidget {
  const LikesPage({super.key});

  @override
  ConsumerState<LikesPage> createState() => _LikesPageState();
}

class _LikesPageState extends ConsumerState<LikesPage> {
  _LikesTab _activeTab = _LikesTab.likedYou;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final likesState = ref.watch(likesControllerProvider);
    final controller = ref.read(likesControllerProvider.notifier);
    final incomingLikes = likesState.incomingLikes;
    final profileViews = likesState.profileViews;
    final activeCount = _activeTab == _LikesTab.likedYou
        ? incomingLikes.length
        : profileViews.length;

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Likes',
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
                      '$activeCount ${activeCount == 1 ? 'persona' : 'personas'}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 12,
                        color: AppColors.deepViolet,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _LikesSegmentedControl(
                activeTab: _activeTab,
                likedCount: incomingLikes.length,
                viewedCount: profileViews.length,
                onChanged: (tab) => setState(() => _activeTab = tab),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                _activeTab == _LikesTab.likedYou
                    ? 'Personas que ya mostraron interés en vos. Elegí si querés conectar o entrá para conocerlas mejor.'
                    : 'Personas que visitaron tu perfil recientemente.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.ink.withValues(alpha: 0.68),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: likesState.isLoading && activeCount == 0
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.deepViolet,
                        ),
                      )
                    : PageTransitionSwitcher(
                        duration: AppMotion.resolve(context, AppMotion.medium),
                        reverse: _activeTab == _LikesTab.likedYou,
                        transitionBuilder:
                            (child, primaryAnimation, secondaryAnimation) {
                              return SharedAxisTransition(
                                animation: primaryAnimation,
                                secondaryAnimation: secondaryAnimation,
                                transitionType:
                                    SharedAxisTransitionType.horizontal,
                                fillColor: Colors.transparent,
                                child: child,
                              );
                            },
                        child: KeyedSubtree(
                          key: ValueKey<_LikesTab>(_activeTab),
                          child: _activeTab == _LikesTab.likedYou
                              ? (incomingLikes.isEmpty
                                    ? _EmptyLikesView(
                                        icon: Icons.favorite_outline_rounded,
                                        title: 'Sin likes pendientes',
                                        subtitle:
                                            'Cuando alguien muestre interés en tu perfil, va a aparecer acá para que entres y elijas si querés conectar.',
                                        onExplore: () => context.goNamed(
                                          AppRoutes.discoveryName,
                                        ),
                                      )
                                    : GridView.builder(
                                        padding: const EdgeInsets.only(
                                          bottom: AppSpacing.xl,
                                        ),
                                        gridDelegate:
                                            const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 2,
                                              childAspectRatio: 0.82,
                                              crossAxisSpacing: AppSpacing.sm,
                                              mainAxisSpacing: AppSpacing.sm,
                                            ),
                                        itemCount: incomingLikes.length,
                                        itemBuilder: (context, index) {
                                          final profile = incomingLikes[index];
                                          return _buildOpenContainerCard(
                                            context,
                                            cardKey: ValueKey<String>(
                                              'like-card-${profile.id}',
                                            ),
                                            profile: profile,
                                            onPass: () =>
                                                controller.passLike(profile.id),
                                            onConnect: () =>
                                                _acceptAndCelebrate(
                                                  context,
                                                  controller,
                                                  profile.id,
                                                ),
                                            showCardActions: true,
                                          );
                                        },
                                      ))
                              : (profileViews.isEmpty
                                    ? _EmptyLikesView(
                                        icon: Icons.visibility_outlined,
                                        title: 'Sin visitas recientes',
                                        subtitle:
                                            'Cuando alguien visite tu perfil desde Descubrir, va a aparecer en esta sección.',
                                        onExplore: () => context.goNamed(
                                          AppRoutes.discoveryName,
                                        ),
                                      )
                                    : GridView.builder(
                                        padding: const EdgeInsets.only(
                                          bottom: AppSpacing.xl,
                                        ),
                                        gridDelegate:
                                            const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 2,
                                              childAspectRatio: 0.82,
                                              crossAxisSpacing: AppSpacing.sm,
                                              mainAxisSpacing: AppSpacing.sm,
                                            ),
                                        itemCount: profileViews.length,
                                        itemBuilder: (context, index) {
                                          final entry = profileViews[index];
                                          return _buildOpenContainerCard(
                                            context,
                                            cardKey: ValueKey<String>(
                                              'view-card-${entry.profile.id}',
                                            ),
                                            profile: entry.profile,
                                            topBadgeLabel: entry.viewedAtLabel,
                                            onPass: () =>
                                                controller.dismissProfileView(
                                                  entry.profile.id,
                                                ),
                                            onConnect: () {
                                              controller.dismissProfileView(
                                                entry.profile.id,
                                              );
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Mostraste interés en ${entry.profile.name}.',
                                                  ),
                                                ),
                                              );
                                            },
                                            showCardActions: false,
                                          );
                                        },
                                      )),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _acceptAndCelebrate(
    BuildContext context,
    LikesController controller,
    String profileId,
  ) {
    final match = controller.acceptLike(profileId);
    if (match == null || !context.mounted) return;
    _showMatchDialog(context, match);
  }

  void _showMatchDialog(BuildContext context, ConnectionMatch match) {
    showModal<void>(
      context: context,
      configuration: FadeScaleTransitionConfiguration(
        transitionDuration: AppMotion.resolve(context, AppMotion.medium),
        reverseTransitionDuration: AppMotion.resolve(context, AppMotion.fast),
      ),
      builder: (dialogContext) => MatchCelebrationDialog(
        match: match,
        onSendMessage: () {
          Navigator.of(dialogContext).pop();
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => ChatPage(matchId: match.id),
            ),
          );
        },
        onKeepDiscovering: () => Navigator.of(dialogContext).pop(),
      ),
    );
  }

  Widget _buildOpenContainerCard(
    BuildContext context, {
    required Key cardKey,
    required DiscoveryProfile profile,
    required VoidCallback onPass,
    required VoidCallback onConnect,
    required bool showCardActions,
    String? topBadgeLabel,
  }) {
    final safetyRepo = ref.read(supabaseSafetyRepositoryProvider);
    return OpenContainer(
      transitionDuration: AppMotion.resolve(context, AppMotion.medium),
      transitionType: ContainerTransitionType.fadeThrough,
      closedElevation: 0,
      openElevation: 0,
      closedColor: Colors.transparent,
      openColor: AppColors.warmPaper,
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      openBuilder: (_, _) => DiscoveryProfileDetailPage(
        profile: profile,
        onPass: onPass,
        onConnect: onConnect,
        onBlock: () async {
          if (!SupabaseSafetyRepository.isUuid(profile.id)) {
            ref
                .read(localBlockedProfilesProvider.notifier)
                .block(profile.id, profile.name);
            return;
          }
          await safetyRepo?.blockUser(profile.id);
        },
        onReport: (submission) async {
          if (submission.alsoBlock &&
              !SupabaseSafetyRepository.isUuid(profile.id)) {
            ref
                .read(localBlockedProfilesProvider.notifier)
                .block(profile.id, profile.name);
            return;
          }
          await safetyRepo?.submitReport(
            targetUserId: profile.id,
            reason: submission.reason,
            details: submission.details,
            alsoBlock: submission.alsoBlock,
          );
        },
      ),
      closedBuilder: (_, openContainer) => _ProfileGridCard(
        cardKey: cardKey,
        profile: profile,
        topBadgeLabel: topBadgeLabel,
        onPass: showCardActions ? onPass : null,
        onConnect: showCardActions ? onConnect : null,
        onTap: openContainer,
      ),
    );
  }
}

class _LikesSegmentedControl extends StatelessWidget {
  const _LikesSegmentedControl({
    required this.activeTab,
    required this.likedCount,
    required this.viewedCount,
    required this.onChanged,
  });

  final _LikesTab activeTab;
  final int likedCount;
  final int viewedCount;
  final ValueChanged<_LikesTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.resolve(context, AppMotion.medium);
    final isFirst = activeTab == _LikesTab.likedYou;

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.ink.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final pillWidth = constraints.maxWidth / 2;
          return Stack(
            children: [
              AnimatedAlign(
                duration: duration,
                curve: AppMotion.editorialCurve,
                alignment: isFirst
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: Container(
                  width: pillWidth,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _SegmentButton(
                      label: 'Les gustaste ($likedCount)',
                      selected: isFirst,
                      onTap: () => onChanged(_LikesTab.likedYou),
                    ),
                  ),
                  Expanded(
                    child: _SegmentButton(
                      label: 'Vieron tu perfil ($viewedCount)',
                      selected: !isFirst,
                      onTap: () => onChanged(_LikesTab.viewedYou),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EditorialPressable(
      haptic: EditorialHaptic.selection,
      selected: selected,
      borderRadius: BorderRadius.circular(999),
      minSize: const Size(48, 40),
      onPressed: onTap,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 13,
              color: selected
                  ? AppColors.deepViolet
                  : AppColors.ink.withValues(alpha: 0.65),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileGridCard extends StatelessWidget {
  const _ProfileGridCard({
    required this.cardKey,
    required this.profile,
    required this.onTap,
    this.onPass,
    this.onConnect,
    this.topBadgeLabel,
  });

  final Key cardKey;
  final DiscoveryProfile profile;
  final VoidCallback onTap;
  final VoidCallback? onPass;
  final VoidCallback? onConnect;
  final String? topBadgeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return EditorialPressable(
      key: cardKey,
      semanticLabel: 'Ver perfil de ${profile.name}, ${profile.age} años',
      haptic: EditorialHaptic.selection,
      borderRadius: BorderRadius.circular(22),
      onPressed: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            EditorialPortraitBackdrop(photo: profile.photos.first),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.48, 1.0],
                    colors: [
                      Colors.transparent,
                      AppColors.ink.withValues(alpha: 0.88),
                    ],
                  ),
                ),
              ),
            ),
            if (topBadgeLabel != null)
              Positioned(
                top: AppSpacing.sm,
                left: AppSpacing.sm,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.ink.withValues(alpha: 0.62),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Text(
                    topBadgeLabel!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 11,
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            Positioned(
              left: AppSpacing.sm,
              right: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${profile.name}, ${profile.age}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    profile.city,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  if (onPass != null && onConnect != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Expanded(
                          child: EditorialPressable(
                            key: ValueKey<String>('like-pass-${profile.id}'),
                            semanticLabel: 'Pasar a ${profile.name}',
                            haptic: EditorialHaptic.selection,
                            borderRadius: BorderRadius.circular(999),
                            minSize: const Size(0, 44),
                            onPressed: onPass,
                            child: Container(
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.white.withValues(
                                    alpha: 0.32,
                                  ),
                                ),
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: EditorialPressable(
                            key: ValueKey<String>('like-connect-${profile.id}'),
                            semanticLabel: 'Conectar con ${profile.name}',
                            haptic: EditorialHaptic.medium,
                            borderRadius: BorderRadius.circular(999),
                            minSize: const Size(0, 44),
                            onPressed: onConnect,
                            child: Container(
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.deepViolet,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyLikesView extends StatelessWidget {
  const _EmptyLikesView({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onExplore,
  });

  final IconData icon;
  final String title;
  final String subtitle;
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
            Icon(icon, size: 40, color: AppColors.deepViolet),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              subtitle,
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
