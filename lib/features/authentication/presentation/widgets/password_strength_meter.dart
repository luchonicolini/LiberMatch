import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/password_strength.dart';

/// Animated, informational password strength meter with non-blocking advice.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({required this.assessment, super.key});

  final PasswordAssessment assessment;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.resolve(context, AppMotion.fast);
    final color = _colorFor(assessment.strength);
    final label = assessment.strength.label;
    final semanticLabel = assessment.isEmpty
        ? null
        : 'Seguridad de la contraseña: $label. ${assessment.unmet.join(' ')}';

    return AnimatedSize(
      duration: duration,
      curve: AppMotion.standardCurve,
      alignment: Alignment.topCenter,
      child: assessment.isEmpty
          ? const SizedBox.shrink()
          : Semantics(
              container: true,
              liveRegion: true,
              label: semanticLabel,
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: SizedBox(
                              height: 6,
                              child: LayoutBuilder(
                                builder: (context, constraints) => Stack(
                                  children: [
                                    Positioned.fill(
                                      child: ColoredBox(
                                        color: AppColors.ink.withValues(
                                          alpha: 0.1,
                                        ),
                                      ),
                                    ),
                                    TweenAnimationBuilder<double>(
                                      tween: Tween<double>(
                                        begin: 0,
                                        end: assessment.strength.score,
                                      ),
                                      duration: duration,
                                      curve: AppMotion.standardCurve,
                                      builder: (context, value, _) => Container(
                                        height: 6,
                                        width: constraints.maxWidth * value,
                                        color: color,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          label,
                          style: AppTypography.mono(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (assessment.unmet.isNotEmpty)
                      for (final suggestion in assessment.unmet)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Icon(
                                  Icons.circle_outlined,
                                  size: 12,
                                  color: AppColors.ink.withValues(alpha: 0.45),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  suggestion,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: AppColors.ink.withValues(
                                          alpha: 0.68,
                                        ),
                                        height: 1.35,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        )
                    else
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 14,
                            color: AppColors.deepViolet,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Cumple todos los requisitos.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.deepViolet,
                                    fontWeight: FontWeight.w600,
                                    height: 1.35,
                                  ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Color _colorFor(PasswordStrength strength) => switch (strength) {
    PasswordStrength.empty => AppColors.ink,
    PasswordStrength.weak || PasswordStrength.fair => AppColors.terracotta,
    PasswordStrength.good || PasswordStrength.strong => AppColors.deepViolet,
  };
}
