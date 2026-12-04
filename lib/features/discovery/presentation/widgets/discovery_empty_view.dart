import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/editorial_pressable.dart';

/// Editorial empty state shown when no more profiles remain in today's deck.
class DiscoveryEmptyView extends StatelessWidget {
  const DiscoveryEmptyView({
    required this.onOpenPreferences,
    this.onResetDeck,
    super.key,
  });

  final VoidCallback onOpenPreferences;
  final VoidCallback? onResetDeck;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _EditorialConnectionCircles(),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Sin más perfiles\npor hoy',
              style: theme.textTheme.displaySmall?.copyWith(
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Ya viste las sugerencias disponibles. '
              'Mañana llega una selección nueva; mientras tanto, '
              'ajustá a quién querés conocer.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.ink.withValues(alpha: 0.78),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            EditorialPressable(
              haptic: EditorialHaptic.medium,
              borderRadius: BorderRadius.circular(999),
              onPressed: onOpenPreferences,
              child: Container(
                width: double.infinity,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.deepViolet,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepViolet.withValues(alpha: 0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Text(
                  'Ajustar preferencias',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            if (onResetDeck != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: EditorialPressable(
                  haptic: EditorialHaptic.selection,
                  minSize: const Size(48, 48),
                  onPressed: onResetDeck,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Text(
                      'Volver a ver perfiles de prueba',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.deepViolet,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EditorialConnectionCircles extends StatelessWidget {
  const _EditorialConnectionCircles();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 108,
      height: 68,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lavender.withValues(alpha: 0.85),
              ),
            ),
          ),
          Positioned(
            left: 36,
            top: 0,
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.terracotta.withValues(alpha: 0.85),
                border: Border.all(color: AppColors.warmPaper, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
