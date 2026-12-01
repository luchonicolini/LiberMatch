import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/editorial_pressable.dart';

enum DiscoveryActionBarVariant { onCard, floatingSheet }

/// Circular "Retroceder", "Pasar" (X), and "Conectar" (Heart) action row
/// shared between the main Discovery card and the expanded Profile Detail view.
class DiscoveryActionBar extends StatelessWidget {
  const DiscoveryActionBar({
    required this.onPass,
    required this.onConnect,
    this.onRewind,
    this.variant = DiscoveryActionBarVariant.onCard,
    super.key,
  });

  final VoidCallback onPass;
  final VoidCallback onConnect;
  final VoidCallback? onRewind;
  final DiscoveryActionBarVariant variant;

  @override
  Widget build(BuildContext context) {
    final canRewind = onRewind != null;
    final passBackground = variant == DiscoveryActionBarVariant.onCard
        ? AppColors.white.withValues(alpha: 0.96)
        : AppColors.warmPaper;
    final rewindBackground = variant == DiscoveryActionBarVariant.onCard
        ? AppColors.white.withValues(alpha: canRewind ? 0.92 : 0.42)
        : AppColors.warmPaper.withValues(alpha: canRewind ? 1.0 : 0.5);

    final row = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: variant == DiscoveryActionBarVariant.floatingSheet
          ? MainAxisSize.min
          : MainAxisSize.max,
      children: [
        EditorialPressable(
          key: const ValueKey<String>('discovery-rewind-button'),
          semanticLabel: 'Retroceder',
          haptic: EditorialHaptic.selection,
          borderRadius: BorderRadius.circular(999),
          minSize: const Size(48, 48),
          onPressed: onRewind,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: rewindBackground,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink.withValues(alpha: 0.08)),
              boxShadow: canRewind
                  ? [
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              Icons.replay_rounded,
              size: 22,
              color: canRewind
                  ? AppColors.ink
                  : AppColors.ink.withValues(alpha: 0.35),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        EditorialPressable(
          key: const ValueKey<String>('discovery-pass-button'),
          semanticLabel: 'Pasar',
          haptic: EditorialHaptic.light,
          borderRadius: BorderRadius.circular(999),
          minSize: const Size(62, 62),
          onPressed: onPass,
          child: Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: passBackground,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.passCoral.withValues(alpha: 0.24),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.18),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.close_rounded,
              size: 32,
              color: AppColors.passCoral,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        EditorialPressable(
          key: const ValueKey<String>('discovery-connect-button'),
          semanticLabel: 'Conectar',
          haptic: EditorialHaptic.medium,
          borderRadius: BorderRadius.circular(999),
          minSize: const Size(60, 60),
          onPressed: onConnect,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.deepViolet,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.deepViolet.withValues(alpha: 0.32),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.favorite_rounded,
              size: 28,
              color: AppColors.white,
            ),
          ),
        ),
      ],
    );

    if (variant == DiscoveryActionBarVariant.onCard) {
      return row;
    }

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.ink.withValues(alpha: 0.08)),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: row,
      ),
    );
  }
}
