import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/editorial_pressable.dart';
import 'discovery_badges.dart';

enum DiscoveryActionBarVariant { onCard, floatingSheet }

/// Primary "Pasar" and "Conectar" action row shared between the main Discovery
/// card and the expanded Profile Detail view.
class DiscoveryActionBar extends StatelessWidget {
  const DiscoveryActionBar({
    required this.onPass,
    required this.onConnect,
    this.variant = DiscoveryActionBarVariant.onCard,
    super.key,
  });

  final VoidCallback onPass;
  final VoidCallback onConnect;
  final DiscoveryActionBarVariant variant;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(
      context,
    ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700);
    final passBackground = variant == DiscoveryActionBarVariant.onCard
        ? AppColors.white.withValues(alpha: 0.96)
        : AppColors.lavender.withValues(alpha: 0.24);

    final row = Row(
      children: [
        Expanded(
          flex: 4,
          child: EditorialPressable(
            key: const ValueKey<String>('discovery-pass-button'),
            semanticLabel: 'Pasar',
            haptic: EditorialHaptic.light,
            borderRadius: BorderRadius.circular(999),
            onPressed: onPass,
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: passBackground,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppColors.ink.withValues(alpha: 0.08),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.close, size: 18, color: AppColors.ink),
                  const SizedBox(width: 7),
                  Text(
                    'Pasar',
                    style: labelStyle?.copyWith(color: AppColors.ink),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          flex: 6,
          child: EditorialPressable(
            key: const ValueKey<String>('discovery-connect-button'),
            semanticLabel: 'Conectar',
            haptic: EditorialHaptic.medium,
            borderRadius: BorderRadius.circular(999),
            onPressed: onConnect,
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.deepViolet,
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.deepViolet.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const ConnectMarkIcon(size: 16, color: AppColors.white),
                  const SizedBox(width: 8),
                  Text(
                    'Conectar',
                    style: labelStyle?.copyWith(color: AppColors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    if (variant == DiscoveryActionBarVariant.onCard) {
      return row;
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.1),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: row,
    );
  }
}
