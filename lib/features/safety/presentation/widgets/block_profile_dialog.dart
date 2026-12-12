import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/editorial_pressable.dart';

/// Opens the confirmation dialog for blocking a user from Discovery or Chat.
Future<bool?> showBlockProfileDialog(
  BuildContext context, {
  required String profileName,
}) {
  return showModal<bool>(
    context: context,
    configuration: FadeScaleTransitionConfiguration(
      transitionDuration: AppMotion.resolve(context, AppMotion.medium),
      reverseTransitionDuration: AppMotion.resolve(context, AppMotion.fast),
    ),
    builder: (_) => BlockProfileDialog(profileName: profileName),
  );
}

/// Editorial confirmation dialog for blocking a member (`docs/SECURITY.md`).
class BlockProfileDialog extends StatelessWidget {
  const BlockProfileDialog({required this.profileName, super.key});

  final String profileName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      backgroundColor: AppColors.warmPaper,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿Bloquear a $profileName?',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'No volverán a verse en Descubrir, se cerrará cualquier conexión o chat activo y no podrá enviarte mensajes.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.ink.withValues(alpha: 0.78),
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'La persona bloqueada no recibe ninguna notificación.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.ink.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            EditorialPressable(
              key: const Key('block_confirm_button'),
              haptic: EditorialHaptic.medium,
              borderRadius: BorderRadius.circular(999),
              minSize: const Size(double.infinity, 48),
              onPressed: () => Navigator.of(context).pop(true),
              child: Container(
                width: double.infinity,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.passCoral,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Bloquear a $profileName',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            EditorialPressable(
              key: const Key('block_cancel_button'),
              haptic: EditorialHaptic.selection,
              borderRadius: BorderRadius.circular(999),
              minSize: const Size(double.infinity, 48),
              onPressed: () => Navigator.of(context).pop(false),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Text(
                    'Cancelar',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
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
