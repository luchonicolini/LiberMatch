import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/editorial_pressable.dart';
import '../../../connections/domain/entities/connection_match.dart';
import 'discovery_badges.dart';

/// Celebratory modal displayed when a right-swipe or Connect results in a
/// mutual match.
class MatchCelebrationDialog extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = match.profile;

    return Dialog(
      backgroundColor: AppColors.warmPaper,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(
                width: 144,
                height: 180,
                child: EditorialPortraitBackdrop(photo: profile.photos.first),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.lavender.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.favorite_rounded,
                    size: 15,
                    color: AppColors.deepViolet,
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
            Text(
              '¡Conectaron!',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Vos y ${profile.name} se eligieron mutuamente. Ya pueden empezar a charlar.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.ink.withValues(alpha: 0.72),
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            EditorialPressable(
              haptic: EditorialHaptic.medium,
              borderRadius: BorderRadius.circular(999),
              onPressed: onSendMessage,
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
              onPressed: onKeepDiscovering,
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
    );
  }
}
