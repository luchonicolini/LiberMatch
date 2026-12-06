import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// Editorial loading state shown while discovery profiles are being fetched.
class DiscoveryLoadingView extends StatefulWidget {
  const DiscoveryLoadingView({super.key});

  @override
  State<DiscoveryLoadingView> createState() => _DiscoveryLoadingViewState();
}

class _DiscoveryLoadingViewState extends State<DiscoveryLoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: 'Buscando perfiles cerca tuyo',
      liveRegion: true,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _EditorialPulseRings(
                animation: _controller,
                disableAnimations: disableAnimations,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'DESCUBRIR · EN CURSO',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.deepViolet,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Buscando perfiles\ncerca tuyo',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Estamos preparando nuevas conexiones según tus preferencias.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppColors.ink.withValues(alpha: 0.74),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              _EditorialLoadingCardPreview(
                animation: _controller,
                disableAnimations: disableAnimations,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditorialPulseRings extends StatelessWidget {
  const _EditorialPulseRings({
    required this.animation,
    required this.disableAnimations,
  });

  final Animation<double> animation;
  final bool disableAnimations;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 116,
      height: 76,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final t = disableAnimations ? 0.35 : animation.value;
          final pulse = 0.5 + 0.5 * math.sin(t * 2 * math.pi);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                top: 4,
                child: Transform.scale(
                  scale: 0.96 + 0.08 * pulse,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.lavender.withValues(
                        alpha: 0.16 + 0.10 * pulse,
                      ),
                      border: Border.all(
                        color: AppColors.deepViolet.withValues(alpha: 0.28),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 40,
                top: 4,
                child: Transform.scale(
                  scale: 1.04 - 0.08 * pulse,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.terracotta.withValues(
                        alpha: 0.16 + 0.08 * (1 - pulse),
                      ),
                      border: Border.all(
                        color: AppColors.terracotta.withValues(alpha: 0.75),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 52,
                top: 34,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.deepViolet,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EditorialLoadingCardPreview extends StatelessWidget {
  const _EditorialLoadingCardPreview({
    required this.animation,
    required this.disableAnimations,
  });

  final Animation<double> animation;
  final bool disableAnimations;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.deepViolet.withValues(alpha: 0.10)),
      ),
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final t = disableAnimations ? 0.5 : animation.value;
          final shimmerAlpha =
              0.08 + 0.08 * (0.5 + 0.5 * math.sin(t * 2 * math.pi));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.deepViolet.withValues(
                        alpha: shimmerAlpha,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 12,
                          width: 140,
                          decoration: BoxDecoration(
                            color: AppColors.ink.withValues(
                              alpha: shimmerAlpha,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Container(
                          height: 10,
                          width: 96,
                          decoration: BoxDecoration(
                            color: AppColors.ink.withValues(
                              alpha: shimmerAlpha * 0.7,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 3,
                  backgroundColor: AppColors.deepViolet.withValues(alpha: 0.10),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.deepViolet,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
