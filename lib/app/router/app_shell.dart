import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/editorial_pressable.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';

/// Editorial navigation shell where "Descubrir" is the visual focal point
/// while secondary destinations remain clear and understated.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final barBackground = isDark ? AppColors.ink : AppColors.white;
    final dividerColor = theme.colorScheme.onSurface.withValues(alpha: 0.08);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: barBackground,
          border: Border(top: BorderSide(color: dividerColor)),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: AppColors.ink.withValues(alpha: 0.03),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                _DiscoverNavPill(
                  selected: navigationShell.currentIndex == 0,
                  onTap: () => _goToBranch(0),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: _SecondaryNavItem(
                    label: 'Likes',
                    icon: Icons.favorite_outline_rounded,
                    selectedIcon: Icons.favorite_rounded,
                    selected: navigationShell.currentIndex == 1,
                    onTap: () => _goToBranch(1),
                  ),
                ),
                Expanded(
                  child: _SecondaryNavItem(
                    label: 'Mensajes',
                    icon: Icons.chat_bubble_outline,
                    selectedIcon: Icons.chat_bubble,
                    selected: navigationShell.currentIndex == 2,
                    onTap: () => _goToBranch(2),
                  ),
                ),
                Expanded(
                  child: _SecondaryNavItem(
                    label: 'Mi espacio',
                    icon: Icons.person_outline,
                    selectedIcon: Icons.person,
                    selected: navigationShell.currentIndex == 3,
                    onTap: () => _goToBranch(3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _goToBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

class _DiscoverNavPill extends StatelessWidget {
  const _DiscoverNavPill({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final duration = AppMotion.resolve(context, AppMotion.fast);
    final background = selected
        ? colorScheme.primary
        : colorScheme.primary.withValues(alpha: 0.09);
    final foreground = selected ? colorScheme.onPrimary : colorScheme.primary;

    return EditorialPressable(
      semanticLabel: 'Descubrir',
      selected: selected,
      haptic: EditorialHaptic.selection,
      borderRadius: BorderRadius.circular(999),
      minSize: const Size(48, 48),
      onPressed: onTap,
      child: AnimatedContainer(
        duration: duration,
        curve: AppMotion.standardCurve,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? Icons.explore : Icons.explore_outlined,
              size: 20,
              color: foreground,
            ),
            const SizedBox(width: 8),
            Text(
              'Descubrir',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SecondaryNavItem extends StatelessWidget {
  const _SecondaryNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final duration = AppMotion.resolve(context, AppMotion.fast);
    final color = selected
        ? colorScheme.primary
        : colorScheme.onSurface.withValues(alpha: 0.65);

    return EditorialPressable(
      semanticLabel: label,
      selected: selected,
      haptic: EditorialHaptic.selection,
      borderRadius: BorderRadius.circular(14),
      minSize: const Size(48, 48),
      onPressed: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(selected ? selectedIcon : icon, size: 22, color: color),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: duration,
              curve: AppMotion.standardCurve,
              style:
                  Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: color,
                  ) ??
                  TextStyle(fontSize: 11, color: color),
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: duration,
              curve: AppMotion.standardCurve,
              width: selected ? 14 : 0,
              height: 2,
              decoration: BoxDecoration(
                color: selected ? colorScheme.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
