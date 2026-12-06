import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_typography.dart';

/// Editorial, non-blocking progress indicator for the single-screen sign-up.
///
/// The form keeps every field available for autofill and password managers;
/// this only reflects how far the person has completed it.
///
/// Steps are sequential: a step counts as complete only when every previous
/// step is complete. That keeps the bar honest when someone checks the terms
/// box or types the password before filling in the email.
class AuthStepProgress extends StatelessWidget {
  const AuthStepProgress({required this.completedSteps, super.key});

  /// How many sequential steps are complete (0–3).
  final int completedSteps;

  static const _labels = <String>[
    '01 — CUENTA',
    '02 — SEGURIDAD',
    '03 — TÉRMINOS',
    'TODO LISTO',
  ];

  @override
  Widget build(BuildContext context) {
    final steps = completedSteps < 0
        ? 0
        : (completedSteps > 3 ? 3 : completedSteps);
    final label = _labels[steps];
    final activeIndex = steps < 3 ? steps : -1;
    final duration = AppMotion.resolve(context, AppMotion.fast);
    final ink = AppColors.ink;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: 'Progreso del registro: $steps de 3 pasos completados. $label.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AnimatedSwitcher(
                duration: duration,
                switchInCurve: AppMotion.standardCurve,
                switchOutCurve: AppMotion.standardCurve,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.2),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: Text(
                  label,
                  key: ValueKey<String>(label),
                  style: AppTypography.mono(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: ink.withValues(alpha: 0.62),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '$steps/3',
                style: AppTypography.mono(
                  fontSize: 11,
                  color: ink.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var index = 0; index < 3; index++) ...[
                if (index > 0) const SizedBox(width: 6),
                Expanded(
                  child: AnimatedContainer(
                    duration: duration,
                    curve: AppMotion.standardCurve,
                    height: 4,
                    decoration: BoxDecoration(
                      color: index < steps
                          ? AppColors.deepViolet
                          : index == activeIndex
                          ? AppColors.deepViolet.withValues(alpha: 0.3)
                          : ink.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
