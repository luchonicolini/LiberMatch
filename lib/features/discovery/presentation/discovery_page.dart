import 'dart:ui' show ImageFilter;

import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../connections/domain/entities/connection_match.dart';
import '../../messaging/presentation/pages/chat_page.dart';
import '../../safety/data/supabase_safety_repository.dart';
import '../domain/entities/discovery_profile.dart';
import 'pages/discovery_profile_detail_page.dart';
import '../data/repositories/supabase_discovery_repository.dart';
import 'state/discovery_controller.dart';
import 'widgets/discovery_action_bar.dart';
import 'widgets/discovery_badges.dart';
import 'widgets/discovery_empty_view.dart';
import 'widgets/discovery_loading_view.dart';
import 'widgets/discovery_not_found_view.dart';
import 'widgets/discovery_preferences_sheet.dart';
import 'widgets/match_celebration_dialog.dart';

/// Main Discovery destination: editorial portrait card, choreographed card and
/// photo transitions, profile detail access, empty state, and preferences.
class DiscoveryPage extends ConsumerWidget {
  const DiscoveryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<DiscoveryState>(discoveryControllerProvider, (previous, next) {
      final match = next.pendingMatch;
      if (match != null && previous?.pendingMatch?.id != match.id) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted) return;
          ref.read(discoveryControllerProvider.notifier).clearPendingMatch();
          _showMatchDialog(context, match);
        });
      }
    });

    final state = ref.watch(discoveryControllerProvider);
    final controller = ref.read(discoveryControllerProvider.notifier);
    final profile = state.currentProfile;
    final cardDuration = AppMotion.resolve(context, AppMotion.cardTransition);

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      body: profile == null
          ? SafeArea(
              bottom: false,
              child: AnimatedSwitcher(
                duration: cardDuration,
                switchInCurve: AppMotion.editorialCurve,
                switchOutCurve: AppMotion.standardCurve,
                child: state.isLoading
                    ? const DiscoveryLoadingView(
                        key: ValueKey<String>('discovery-loading'),
                      )
                    : state.errorMessage != null
                    ? DiscoveryNotFoundView(
                        key: const ValueKey<String>('discovery-error'),
                        message: state.errorMessage!,
                        onRetry: () => controller.refreshFromBackend(),
                        onOpenPreferences: () =>
                            _openPreferences(context, state, controller),
                      )
                    : DiscoveryEmptyView(
                        key: const ValueKey<String>('discovery-empty'),
                        onOpenPreferences: () =>
                            _openPreferences(context, state, controller),
                        onResetDeck:
                            ref.watch(supabaseDiscoveryRepositoryProvider) !=
                                null
                            ? null
                            : controller.resetPreferences,
                      ),
              ),
            )
          : _DiscoverySwipeDeck(
              profile: profile,
              nextProfile: state.nextProfile,
              photoIndex: state.currentPhotoIndex,
              hapticsEnabled: state.preferences.hapticsEnabled,
              onPreviousPhoto: controller.previousPhoto,
              onNextPhoto: controller.nextPhoto,
              onOpenPreferences: () =>
                  _openPreferences(context, state, controller),
              onOpenDetail: () => _openDetail(
                context,
                ref: ref,
                profile: profile,
                photoIndex: state.currentPhotoIndex,
                onPass: controller.passCurrent,
                onConnect: controller.connectCurrent,
              ),
              onPass: controller.passCurrent,
              onConnect: controller.connectCurrent,
              onRewind: state.canRewind ? controller.rewindLast : null,
            ),
    );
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
    required WidgetRef ref,
    required DiscoveryProfile profile,
    required int photoIndex,
    required VoidCallback onPass,
    required VoidCallback onConnect,
  }) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final safetyRepo = ref.read(supabaseSafetyRepositoryProvider);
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

class _DiscoverySwipeDeck extends StatefulWidget {
  const _DiscoverySwipeDeck({
    required this.profile,
    required this.nextProfile,
    required this.photoIndex,
    required this.hapticsEnabled,
    required this.onPreviousPhoto,
    required this.onNextPhoto,
    required this.onOpenPreferences,
    required this.onOpenDetail,
    required this.onPass,
    required this.onConnect,
    this.onRewind,
  });

  final DiscoveryProfile profile;
  final DiscoveryProfile? nextProfile;
  final int photoIndex;
  final bool hapticsEnabled;
  final VoidCallback onPreviousPhoto;
  final VoidCallback onNextPhoto;
  final VoidCallback onOpenPreferences;
  final VoidCallback onOpenDetail;
  final VoidCallback onPass;
  final VoidCallback onConnect;
  final VoidCallback? onRewind;

  @override
  State<_DiscoverySwipeDeck> createState() => _DiscoverySwipeDeckState();
}

class _DiscoverySwipeDeckState extends State<_DiscoverySwipeDeck> {
  double _dragProgress = 0;

  @override
  void didUpdateWidget(covariant _DiscoverySwipeDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile.id != widget.profile.id) {
      _dragProgress = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final next = widget.nextProfile;
    final backScale = 0.955 + (0.045 * _dragProgress);
    final backOffsetY = 10.0 * (1.0 - _dragProgress);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (next != null)
            IgnorePointer(
              child: ExcludeSemantics(
                child: Transform.translate(
                  offset: Offset(0, backOffsetY),
                  child: Transform.scale(
                    scale: backScale,
                    child: _DiscoveryBackgroundCard(
                      key: ValueKey<String>('discovery-next-${next.id}'),
                      profile: next,
                      blurFactor: 1.0,
                    ),
                  ),
                ),
              ),
            ),
          TweenAnimationBuilder<double>(
            key: ValueKey<String>('discovery-reveal-${widget.profile.id}'),
            tween: Tween<double>(begin: 1.0, end: 0.0),
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            builder: (context, revealBlur, child) {
              if (revealBlur <= 0.01) return child!;
              final sigma = 18.0 * revealBlur;
              return ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                  child: child,
                ),
              );
            },
            child: _DiscoveryProfileCard(
              key: ValueKey<String>('discovery-card-${widget.profile.id}'),
              profile: widget.profile,
              photoIndex: widget.photoIndex,
              hapticsEnabled: widget.hapticsEnabled,
              onPreviousPhoto: widget.onPreviousPhoto,
              onNextPhoto: widget.onNextPhoto,
              onOpenPreferences: widget.onOpenPreferences,
              onOpenDetail: widget.onOpenDetail,
              onPass: widget.onPass,
              onConnect: widget.onConnect,
              onRewind: widget.onRewind,
              onDragProgressChanged: (progress) {
                if ((_dragProgress - progress).abs() > 0.01) {
                  setState(() => _dragProgress = progress);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscoveryBackgroundCard extends StatelessWidget {
  const _DiscoveryBackgroundCard({
    required this.profile,
    required this.blurFactor,
    super.key,
  });

  final DiscoveryProfile profile;
  final double blurFactor;

  @override
  Widget build(BuildContext context) {
    final photo = profile.photos.first;
    final sigma = 26.0 * blurFactor;
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: EditorialPortraitBackdrop(photo: photo),
            ),
            if (blurFactor > 0.01)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.ink.withValues(alpha: 0.24 * blurFactor),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DiscoveryProfileCard extends StatefulWidget {
  const _DiscoveryProfileCard({
    required this.profile,
    required this.photoIndex,
    required this.hapticsEnabled,
    required this.onPreviousPhoto,
    required this.onNextPhoto,
    required this.onOpenPreferences,
    required this.onOpenDetail,
    required this.onPass,
    required this.onConnect,
    this.onRewind,
    this.onDragProgressChanged,
    super.key,
  });

  final DiscoveryProfile profile;
  final int photoIndex;
  final bool hapticsEnabled;
  final VoidCallback onPreviousPhoto;
  final VoidCallback onNextPhoto;
  final VoidCallback onOpenPreferences;
  final VoidCallback onOpenDetail;
  final VoidCallback onPass;
  final VoidCallback onConnect;
  final VoidCallback? onRewind;
  final ValueChanged<double>? onDragProgressChanged;

  @override
  State<_DiscoveryProfileCard> createState() => _DiscoveryProfileCardState();
}

class _DiscoveryProfileCardState extends State<_DiscoveryProfileCard>
    with SingleTickerProviderStateMixin {
  static const double _swipeDistanceThreshold = 105;
  static const double _swipeVelocityThreshold = 620;

  late final AnimationController _controller;
  Animation<Offset>? _offsetAnimation;
  Offset _dragOffset = Offset.zero;
  bool _isCommitting = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(_handleAnimationTick);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleAnimationTick)
      ..dispose();
    super.dispose();
  }

  void _handleAnimationTick() {
    final animation = _offsetAnimation;
    if (animation == null) return;
    setState(() {
      _dragOffset = animation.value;
    });
    _notifyProgress();
  }

  void _notifyProgress() {
    final progress = (_dragOffset.dx.abs() / 140).clamp(0.0, 1.0);
    widget.onDragProgressChanged?.call(progress);
  }

  void _handleDragStart(DragStartDetails details) {
    if (_isCommitting) return;
    _controller.stop();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (_isCommitting) return;
    setState(() {
      _dragOffset += Offset(details.delta.dx, details.delta.dy * 0.35);
    });
    _notifyProgress();
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_isCommitting) return;
    final velocity = details.primaryVelocity ?? 0;
    final shouldSwipeRight =
        _dragOffset.dx > _swipeDistanceThreshold ||
        velocity > _swipeVelocityThreshold;
    final shouldSwipeLeft =
        _dragOffset.dx < -_swipeDistanceThreshold ||
        velocity < -_swipeVelocityThreshold;

    if (shouldSwipeRight) {
      _commitSwipe(isConnect: true);
    } else if (shouldSwipeLeft) {
      _commitSwipe(isConnect: false);
    } else {
      _animateBack();
    }
  }

  void _animateBack() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      setState(() => _dragOffset = Offset.zero);
      widget.onDragProgressChanged?.call(0);
      return;
    }

    _offsetAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _controller.forward(from: 0);
  }

  Future<void> _commitSwipe({required bool isConnect}) async {
    if (_isCommitting) return;
    _isCommitting = true;
    if (widget.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!reduceMotion && mounted) {
      final width = MediaQuery.sizeOf(context).width;
      final targetX = isConnect ? width * 1.25 : -width * 1.25;
      final targetY = _dragOffset.dy + 28;
      _offsetAnimation =
          Tween<Offset>(
            begin: _dragOffset,
            end: Offset(targetX, targetY),
          ).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
          );
      await _controller.forward(from: 0);
    }

    if (!mounted) return;
    if (isConnect) {
      widget.onConnect();
    } else {
      widget.onPass();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fastDuration = AppMotion.resolve(context, AppMotion.fast);
    final profile = widget.profile;
    final safeIndex = widget.photoIndex.clamp(0, profile.photos.length - 1);
    final activePhoto = profile.photos[safeIndex];
    final angle = (_dragOffset.dx / 320).clamp(-0.35, 0.35) * 0.22;
    final stampOpacity = ((_dragOffset.dx.abs() - 20) / 80).clamp(0.0, 1.0);
    final isSwipingRight = _dragOffset.dx > 0;

    final cardContent = Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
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
                      if (widget.hapticsEnabled) {
                        HapticFeedback.selectionClick();
                      }
                      widget.onPreviousPhoto();
                    },
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () {
                      if (widget.hapticsEnabled) {
                        HapticFeedback.selectionClick();
                      }
                      widget.onNextPhoto();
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
                    stops: const [0.55, 0.80, 1.0],
                    colors: [
                      Colors.transparent,
                      AppColors.ink.withValues(alpha: 0.62),
                      AppColors.ink.withValues(alpha: 0.92),
                    ],
                  ),
                ),
              ),
            ),
            // Top photo progress + daily counter
            Positioned(
              top: MediaQuery.paddingOf(context).top + AppSpacing.sm,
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
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      EditorialGlassIconButton(
                        icon: Icons.tune,
                        semanticLabel: 'Preferencias de descubrimiento',
                        iconSize: 20,
                        onPressed: widget.onOpenPreferences,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Bottom profile metadata (name, age, verification, distance) + actions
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
                              crossAxisAlignment: CrossAxisAlignment.center,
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
                                    profile.distanceBand.fullLabel,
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
                        semanticLabel: 'Abrir detalle del perfil',
                        onPressed: widget.onOpenDetail,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DiscoveryActionBar(
                    variant: DiscoveryActionBarVariant.onCard,
                    onPass: () => _commitSwipe(isConnect: false),
                    onConnect: () => _commitSwipe(isConnect: true),
                    onRewind: widget.onRewind,
                  ),
                ],
              ),
            ),
            if (stampOpacity > 0)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 72,
                left: isSwipingRight ? AppSpacing.lg : null,
                right: isSwipingRight ? null : AppSpacing.lg,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: stampOpacity,
                    child: Transform.rotate(
                      angle: isSwipingRight ? -0.14 : 0.14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.ink.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSwipingRight
                                ? AppColors.lavender
                                : AppColors.terracotta,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          isSwipingRight ? 'CONECTAR' : 'PASAR',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: isSwipingRight
                                ? AppColors.lavender
                                : AppColors.terracotta,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: _handleDragStart,
      onHorizontalDragUpdate: _handleDragUpdate,
      onHorizontalDragEnd: _handleDragEnd,
      onHorizontalDragCancel: _animateBack,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..translateByDouble(_dragOffset.dx, _dragOffset.dy, 0, 1)
          ..rotateZ(angle),
        child: cardContent,
      ),
    );
  }
}
