import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/widgets/editorial_pressable.dart';
import '../../../shared/widgets/libermatch_logo.dart';
import '../domain/entities/discovery_profile.dart';
import 'pages/discovery_profile_detail_page.dart';
import 'state/discovery_controller.dart';
import 'widgets/discovery_action_bar.dart';
import 'widgets/discovery_badges.dart';
import 'widgets/discovery_empty_view.dart';
import 'widgets/discovery_preferences_sheet.dart';

/// Main Discovery destination: editorial portrait card, choreographed card and
/// photo transitions, profile detail access, empty state, and preferences.
class DiscoveryPage extends ConsumerWidget {
  const DiscoveryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(discoveryControllerProvider);
    final controller = ref.read(discoveryControllerProvider.notifier);
    final profile = state.currentProfile;
    final cardDuration = AppMotion.resolve(context, AppMotion.cardTransition);

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _DiscoveryHeader(
              hasProfile: profile != null,
              counterLabel: state.counterLabel,
              onOpenPreferences: () =>
                  _openPreferences(context, state, controller),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: cardDuration,
                switchInCurve: AppMotion.editorialCurve,
                switchOutCurve: AppMotion.standardCurve,
                transitionBuilder: (child, animation) =>
                    _buildDeckTransition(child, animation, state.lastDecision),
                child: profile == null
                    ? DiscoveryEmptyView(
                        key: const ValueKey<String>('discovery-empty'),
                        onOpenPreferences: () =>
                            _openPreferences(context, state, controller),
                        onResetDeck: controller.resetPreferences,
                      )
                    : Padding(
                        key: ValueKey<String>('discovery-card-${profile.id}'),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.sm,
                          0,
                          AppSpacing.sm,
                          AppSpacing.sm,
                        ),
                        child: _DiscoveryProfileCard(
                          profile: profile,
                          photoIndex: state.currentPhotoIndex,
                          counterLabel: state.counterLabel,
                          onPreviousPhoto: controller.previousPhoto,
                          onNextPhoto: controller.nextPhoto,
                          onOpenDetail: () => _openDetail(
                            context,
                            profile: profile,
                            photoIndex: state.currentPhotoIndex,
                            counterLabel: state.counterLabel,
                            onPass: controller.passCurrent,
                            onConnect: controller.connectCurrent,
                          ),
                          onPass: controller.passCurrent,
                          onConnect: controller.connectCurrent,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeckTransition(
    Widget child,
    Animation<double> animation,
    DiscoveryDecisionType? lastDecision,
  ) {
    final isOutgoing = animation.status == AnimationStatus.reverse;
    if (isOutgoing) {
      final dx = lastDecision == DiscoveryDecisionType.connect ? 0.08 : -0.08;
      final dy = lastDecision == DiscoveryDecisionType.connect ? -0.02 : 0.01;
      final slideOut = Tween<Offset>(
        begin: Offset(dx, dy),
        end: Offset.zero,
      ).animate(animation);
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(position: slideOut, child: child),
      );
    }

    final slideIn = Tween<Offset>(
      begin: const Offset(0, 0.025),
      end: Offset.zero,
    ).animate(animation);
    final scaleIn = Tween<double>(begin: 0.972, end: 1.0).animate(animation);

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: slideIn,
        child: ScaleTransition(scale: scaleIn, child: child),
      ),
    );
  }

  void _openPreferences(
    BuildContext context,
    DiscoveryState state,
    DiscoveryController controller,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DiscoveryPreferencesSheet(
        initialPreferences: state.preferences,
        onApply: controller.applyPreferences,
        onReset: controller.resetPreferences,
      ),
    );
  }

  void _openDetail(
    BuildContext context, {
    required DiscoveryProfile profile,
    required int photoIndex,
    required String counterLabel,
    required VoidCallback onPass,
    required VoidCallback onConnect,
  }) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        transitionDuration: reduceMotion
            ? Duration.zero
            : AppMotion.pageTransition,
        reverseTransitionDuration: reduceMotion
            ? Duration.zero
            : AppMotion.medium,
        pageBuilder: (context, animation, secondaryAnimation) =>
            DiscoveryProfileDetailPage(
              profile: profile,
              initialPhotoIndex: photoIndex,
              counterLabel: counterLabel,
              onPass: onPass,
              onConnect: onConnect,
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          if (reduceMotion) return child;
          final curved = CurvedAnimation(
            parent: animation,
            curve: AppMotion.editorialCurve,
            reverseCurve: AppMotion.standardCurve,
          );
          final slide = Tween<Offset>(
            begin: const Offset(0, 0.045),
            end: Offset.zero,
          ).animate(curved);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(position: slide, child: child),
          );
        },
      ),
    );
  }
}

class _DiscoveryHeader extends StatelessWidget {
  const _DiscoveryHeader({
    required this.hasProfile,
    required this.counterLabel,
    required this.onOpenPreferences,
  });

  final bool hasProfile;
  final String counterLabel;
  final VoidCallback onOpenPreferences;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LiberMatchLogo(size: 30),
              const SizedBox(width: AppSpacing.sm),
              const Text(
                'LiberMatch',
                style: TextStyle(
                  fontFamily: AppTypography.editorialFamily,
                  fontSize: 28,
                  height: 1.0,
                  color: AppColors.deepViolet,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          if (hasProfile)
            EditorialPressable(
              semanticLabel: 'Preferencias de descubrimiento',
              haptic: EditorialHaptic.selection,
              borderRadius: BorderRadius.circular(999),
              minSize: const Size(48, 48),
              onPressed: onOpenPreferences,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white,
                  border: Border.all(
                    color: AppColors.ink.withValues(alpha: 0.1),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.ink.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Icons.tune, size: 20, color: AppColors.ink),
              ),
            )
          else
            DailyCounterPill(label: counterLabel, lightSurface: true),
        ],
      ),
    );
  }
}

class _DiscoveryProfileCard extends StatelessWidget {
  const _DiscoveryProfileCard({
    required this.profile,
    required this.photoIndex,
    required this.counterLabel,
    required this.onPreviousPhoto,
    required this.onNextPhoto,
    required this.onOpenDetail,
    required this.onPass,
    required this.onConnect,
  });

  final DiscoveryProfile profile;
  final int photoIndex;
  final String counterLabel;
  final VoidCallback onPreviousPhoto;
  final VoidCallback onNextPhoto;
  final VoidCallback onOpenDetail;
  final VoidCallback onPass;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fastDuration = AppMotion.resolve(context, AppMotion.fast);
    final safeIndex = photoIndex.clamp(0, profile.photos.length - 1);
    final activePhoto = profile.photos[safeIndex];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'discovery-portrait-${profile.id}',
              child: AnimatedSwitcher(
                duration: fastDuration,
                switchInCurve: AppMotion.standardCurve,
                switchOutCurve: AppMotion.standardCurve,
                layoutBuilder: (currentChild, previousChildren) {
                  return Stack(
                    fit: StackFit.expand,
                    children: [...previousChildren, ?currentChild],
                  );
                },
                child: EditorialPortraitBackdrop(
                  key: ValueKey<String>('photo-${profile.id}-$safeIndex'),
                  photo: activePhoto,
                ),
              ),
            ),
            // Photo tap zones (left = previous, right = next)
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onPreviousPhoto();
                    },
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onNextPhoto();
                    },
                  ),
                ),
              ],
            ),
            // Bottom editorial gradient scrim
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.38, 0.7, 1.0],
                    colors: [
                      Colors.transparent,
                      AppColors.ink.withValues(alpha: 0.62),
                      AppColors.ink.withValues(alpha: 0.93),
                    ],
                  ),
                ),
              ),
            ),
            // Top photo progress + Founder Gold + daily counter
            Positioned(
              top: AppSpacing.sm,
              left: AppSpacing.md,
              right: AppSpacing.md,
              child: Column(
                children: [
                  Row(
                    children: List.generate(profile.photos.length, (index) {
                      final isCurrent = index == safeIndex;
                      return Expanded(
                        child: AnimatedContainer(
                          duration: fastDuration,
                          curve: AppMotion.standardCurve,
                          height: isCurrent ? 3.5 : 3.0,
                          margin: EdgeInsets.only(
                            right: index == profile.photos.length - 1 ? 0 : 6,
                          ),
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? AppColors.white
                                : AppColors.white.withValues(alpha: 0.34),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (profile.isFounderGold)
                        const FounderGoldBadge()
                      else
                        const SizedBox.shrink(),
                      DailyCounterPill(label: counterLabel),
                    ],
                  ),
                ],
              ),
            ),
            // Bottom profile metadata + actions
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.md,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Flexible(
                                  child: Text(
                                    '${profile.name} ${profile.age}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.displaySmall
                                        ?.copyWith(color: AppColors.white),
                                  ),
                                ),
                                if (profile.isVerified) ...[
                                  const SizedBox(width: 8),
                                  const VerifiedAccountBadge(
                                    onDarkBackground: true,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 15,
                                  color: AppColors.white.withValues(
                                    alpha: 0.88,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    profile.locationLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: AppColors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      EditorialGlassIconButton(
                        icon: Icons.keyboard_arrow_up,
                        semanticLabel: 'Abrir historia completa',
                        onPressed: onOpenDetail,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: profile.intentions.asMap().entries.map((entry) {
                      final isPrimary = entry.key == 0;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isPrimary
                              ? AppColors.lavender
                              : AppColors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: isPrimary
                              ? null
                              : Border.all(
                                  color: AppColors.white.withValues(
                                    alpha: 0.42,
                                  ),
                                ),
                        ),
                        child: Text(
                          entry.value.label,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontSize: 12,
                            color: isPrimary ? AppColors.ink : AppColors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    profile.shortBio,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.94),
                      height: 1.44,
                    ),
                  ),
                  const SizedBox(height: 6),
                  EditorialPressable(
                    haptic: EditorialHaptic.selection,
                    onPressed: onOpenDetail,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Ver historia completa',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: AppColors.white,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.white.withValues(
                                alpha: 0.85,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_outward_rounded,
                            size: 14,
                            color: AppColors.white.withValues(alpha: 0.9),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DiscoveryActionBar(
                    variant: DiscoveryActionBarVariant.onCard,
                    onPass: onPass,
                    onConnect: onConnect,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
