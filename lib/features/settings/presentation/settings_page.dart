import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/editorial_pressable.dart';
import '../../authentication/presentation/state/access_controller.dart';
import '../../discovery/presentation/state/discovery_controller.dart';
import '../../profile/presentation/widgets/profile_edit_sheets.dart';

/// Dedicated Settings & Privacy destination (`settings`).
///
/// Centralizes account preferences, profile visibility, blocked users access,
/// security, support, and session/account actions.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, this.onSignOut});

  /// Optional callback for sign-out (useful in tests).
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final discoveryEnabled = ref.watch(
      discoveryControllerProvider.select((s) => s.preferences.discoveryEnabled),
    );

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      appBar: AppBar(
        backgroundColor: AppColors.warmPaper,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          key: const Key('settings_back'),
          tooltip: 'Volver',
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            }
          },
        ),
        title: Text(
          'Configuración',
          style: theme.textTheme.titleLarge?.copyWith(color: AppColors.ink),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          children: [
            _SectionHeader(title: 'Visibilidad y descubrimiento'),
            _SettingsCard(
              children: [
                SwitchListTile.adaptive(
                  key: const Key('settings_discovery_toggle'),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  title: Text(
                    'Mostrar mi perfil en Descubrimiento',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    discoveryEnabled
                        ? 'Tu perfil es visible para nuevas personas.'
                        : 'Tu perfil está pausado en Descubrimiento.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.ink.withValues(alpha: 0.65),
                    ),
                  ),
                  value: discoveryEnabled,
                  onChanged: (value) {
                    final current = ref
                        .read(discoveryControllerProvider)
                        .preferences;
                    ref
                        .read(discoveryControllerProvider.notifier)
                        .applyPreferences(
                          current.copyWith(discoveryEnabled: value),
                        );
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionHeader(title: 'Privacidad y seguridad'),
            _SettingsCard(
              children: [
                _SettingsTile(
                  key: const Key('settings_privacy'),
                  icon: Icons.visibility_outlined,
                  title: 'Privacidad y visibilidad',
                  subtitle: 'Controlá qué datos se muestran en tu perfil',
                  onTap: () =>
                      _openSheet(context, const PrivacySettingsSheet()),
                ),
                const _SettingsDivider(),
                _SettingsTile(
                  key: const Key('settings_security'),
                  icon: Icons.shield_outlined,
                  title: 'Centro de seguridad',
                  subtitle: 'Bloqueos, reportes y recomendaciones',
                  onTap: () => _openSheet(context, const SecurityCenterSheet()),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionHeader(title: 'Soporte'),
            _SettingsCard(
              children: [
                _SettingsTile(
                  key: const Key('settings_support'),
                  icon: Icons.help_outline_rounded,
                  title: 'Preguntas frecuentes y ayuda',
                  subtitle: 'Guías rápidas y contacto',
                  onTap: () => _openSheet(context, const SupportCenterSheet()),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionHeader(title: 'Cuenta'),
            _SettingsCard(
              children: [
                _SettingsTile(
                  key: const Key('settings_sign_out'),
                  icon: Icons.logout_rounded,
                  title: 'Cerrar sesión',
                  subtitle: 'Salí de tu cuenta en este dispositivo',
                  onTap: () => _confirmSignOut(context, ref),
                ),
                const _SettingsDivider(),
                _SettingsTile(
                  key: const Key('settings_delete_account'),
                  icon: Icons.delete_forever_outlined,
                  title: 'Eliminar cuenta y datos',
                  subtitle: 'Borra tu perfil, fotos, matches y mensajes',
                  isDestructive: true,
                  onTap: () => _confirmDeleteAccount(context, ref),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openSheet(BuildContext context, Widget child) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => child,
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Querés cerrar sesión en este dispositivo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.deepViolet,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (onSignOut != null) {
        onSignOut!();
      } else {
        await ref.read(accessControllerProvider.notifier).signOut();
      }
    }
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar cuenta y datos'),
        content: const Text(
          'Esta acción es permanente. Se borrarán tu cuenta, perfil, fotos, '
          'matches y mensajes, y no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.passCoral,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Eliminar definitivamente'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(accessControllerProvider.notifier).deleteAccount();
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xs,
        bottom: AppSpacing.xs,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: AppColors.ink.withValues(alpha: 0.65),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.ink.withValues(alpha: 0.12)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: AppColors.ink.withValues(alpha: 0.12),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.isDestructive = false,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool isDestructive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isDestructive ? AppColors.passCoral : AppColors.ink;

    return EditorialPressable(
      onPressed: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 4,
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.ink.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.ink.withValues(alpha: 0.65),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
