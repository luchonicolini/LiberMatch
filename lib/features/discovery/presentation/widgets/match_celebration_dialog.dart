import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/editorial_pressable.dart';
import '../../../connections/domain/entities/connection_match.dart';
import 'discovery_badges.dart';

/// Celebratory animated modal displayed when a right-swipe or Connect results
/// in a mutual match.
class MatchCelebrationDialog extends StatefulWidget {
  const MatchCelebrationDialog({
    required this.match,
    required this.onSendMessage,
    required this.onKeepDiscovering,
    super.key,
  });

  final ConnectionMatch match;
  final VoidCallback onSendMessage;
  final VoidCallback onKeepDiscovering;

  @override
  State<MatchCelebrationDialog> createState() => _MatchCelebrationDialogState();
}

class _MatchCelebrationDialogState extends State<MatchCelebrationDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _cardScale;
  late final Animation<double> _cardTilt;
  late final Animation<double> _glowOpacity;
  late final Animation<double> _heartBeat;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _actionsFade;
  late final Animation<double> _particlesProgress;
  bool _initializedMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    );

    _cardScale = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.42, curve: Curves.easeOutBack),
      ),
    );
    _cardTilt = Tween<double>(begin: -0.06, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.42, curve: Curves.easeOutCubic),
      ),
    );
    _glowOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.95), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 0.45), weight: 70),
    ]).animate(_controller);

    _heartBeat = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.7, end: 1.24), weight: 22),
      TweenSequenceItem(tween: Tween(begin: 1.24, end: 0.96), weight: 18),
      TweenSequenceItem(tween: Tween(begin: 0.96, end: 1.15), weight: 18),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 42),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _textFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 0.56, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.14), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.18, 0.56, curve: Curves.easeOutCubic),
          ),
        );
    _actionsFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.36, 0.72, curve: Curves.easeOut),
    );
    _particlesProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.04, 1.0, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedMotion) return;
    _initializedMotion = true;

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.value = 1.0;
    } else {
      HapticFeedback.mediumImpact();
      _controller.forward();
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
    final profile = widget.match.profile;

    return Dialog(
      backgroundColor: AppColors.warmPaper,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _MatchSparklesPainter(
                      progress: _particlesProgress.value,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.rotate(
                      angle: _cardTilt.value,
                      child: Transform.scale(
                        scale: _cardScale.value,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.deepViolet.withValues(
                                  alpha: 0.28 * _glowOpacity.value,
                                ),
                                blurRadius: 28,
                                spreadRadius: 4,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(22),
                            child: SizedBox(
                              width: 144,
                              height: 180,
                              child: EditorialPortraitBackdrop(
                                photo: profile.photos.first,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lavender.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.scale(
                            scale: _heartBeat.value,
                            child: const Icon(
                              Icons.favorite_rounded,
                              size: 15,
                              color: AppColors.deepViolet,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Nueva conexión',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontSize: 12.5,
                              color: AppColors.deepViolet,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    FadeTransition(
                      opacity: _textFade,
                      child: SlideTransition(
                        position: _textSlide,
                        child: Column(
                          children: [
                            Text(
                              profile.isDemoProfile
                                  ? 'Conexión de prueba'
                                  : '¡Conectaron!',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              profile.isDemoProfile
                                  ? 'Podés probar el chat con ${profile.name}. Es un perfil ficticio.'
                                  : 'Vos y ${profile.name} se eligieron mutuamente. Ya pueden empezar a charlar.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.ink.withValues(alpha: 0.72),
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FadeTransition(
                      opacity: _actionsFade,
                      child: Column(
                        children: [
                          EditorialPressable(
                            haptic: EditorialHaptic.medium,
                            borderRadius: BorderRadius.circular(999),
                            onPressed: widget.onSendMessage,
                            child: Container(
                              width: double.infinity,
                              height: 52,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.deepViolet,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Enviar un mensaje',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          EditorialPressable(
                            haptic: EditorialHaptic.selection,
                            borderRadius: BorderRadius.circular(999),
                            minSize: const Size(double.infinity, 48),
                            onPressed: widget.onKeepDiscovering,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                'Seguir descubriendo',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: AppColors.deepViolet,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MatchSparklesPainter extends CustomPainter {
  const _MatchSparklesPainter({required this.progress});

  final double progress;

  static const _particles =
      <({double angle, double distance, double radius, Color color})>[
        (angle: -2.6, distance: 92, radius: 4.5, color: AppColors.deepViolet),
        (angle: -2.1, distance: 108, radius: 3.5, color: AppColors.terracotta),
        (angle: -1.6, distance: 96, radius: 4.0, color: AppColors.lavender),
        (angle: -1.0, distance: 112, radius: 3.5, color: AppColors.deepViolet),
        (angle: -0.5, distance: 94, radius: 5.0, color: AppColors.terracotta),
        (angle: 0.2, distance: 104, radius: 3.5, color: AppColors.lavender),
        (angle: 0.7, distance: 88, radius: 4.0, color: AppColors.deepViolet),
        (angle: 2.4, distance: 96, radius: 4.5, color: AppColors.lavender),
        (angle: 2.9, distance: 106, radius: 3.5, color: AppColors.terracotta),
        (angle: -3.0, distance: 102, radius: 3.5, color: AppColors.lavender),
      ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;

    final fade = progress < 0.25
        ? (progress / 0.25)
        : (1.0 - ((progress - 0.25) / 0.75)).clamp(0.0, 1.0);
    final origin = Offset(size.width * 0.5, 114);

    for (final p in _particles) {
      final travel = Curves.easeOutCubic.transform(progress) * p.distance;
      final dx = origin.dx + math.cos(p.angle) * travel;
      final dy = origin.dy + math.sin(p.angle) * travel + (progress * 14);
      final paint = Paint()
        ..color = p.color.withValues(alpha: fade * 0.85)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(dx, dy),
        p.radius * (1 - progress * 0.25),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MatchSparklesPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
