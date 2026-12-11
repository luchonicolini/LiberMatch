import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/editorial_entrance.dart';
import '../../../shared/widgets/editorial_pressable.dart';
import '../../authentication/presentation/state/access_controller.dart';
import '../../discovery/presentation/state/discovery_controller.dart';
import '../../onboarding/presentation/state/onboarding_controller.dart';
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
    final profile = ref.watch(onboardingControllerProvider).profile;
    final onboardingController = ref.read(
      onboardingControllerProvider.notifier,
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
            EditorialEntrance(
              index: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                        subtitle: AnimatedSwitcher(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 200),
                          child: Align(
                            key: ValueKey(discoveryEnabled),
                            alignment: Alignment.centerLeft,
                            child: Text(
                              discoveryEnabled
                                  ? 'Tu perfil es visible para nuevas personas.'
                                  : 'Tu perfil está pausado en Descubrimiento.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.ink.withValues(alpha: 0.65),
                              ),
                            ),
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
                      const _SettingsDivider(),
                      SwitchListTile.adaptive(
                        key: const Key('settings_show_gender_toggle'),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        title: Text(
                          'Mostrar mi género en el perfil',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          'Podés ocultarlo cuando quieras.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.ink.withValues(alpha: 0.65),
                          ),
                        ),
                        value: profile.showGenderOnProfile,
                        onChanged: (value) async {
                          onboardingController.toggleShowGenderOnProfile(value);
                          await onboardingController.saveProfileEdits();
                        },
                      ),
                      const _SettingsDivider(),
                      SwitchListTile.adaptive(
                        key: const Key('settings_political_affinity_toggle'),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        title: Text(
                          'Mostrar afinidad política (opcional)',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          'Dato sensible: si lo desactivás, se borra de tu perfil visible.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.ink.withValues(alpha: 0.65),
                          ),
                        ),
                        value: profile.politicalAffinityConsent,
                        onChanged: (value) async {
                          onboardingController.setPoliticalAffinityConsent(
                            value,
                          );
                          await onboardingController.saveProfileEdits();
                        },
                      ),
                      const _SettingsDivider(),
                      _SettingsTile(
                        key: const Key('settings_identity_preferences'),
                        icon: Icons.tune_rounded,
                        title: 'Identidad y preferencias',
                        subtitle: 'Elegí tu género y a quién querés conocer',
                        onTap: () => _openSheet(
                          context,
                          const _IdentityAndPreferencesSheet(),
                        ),
                      ),
                      const _SettingsDivider(),
                      _SettingsTile(
                        key: const Key('settings_notifications'),
                        icon: Icons.notifications_none_rounded,
                        title: 'Notificaciones',
                        subtitle: 'Nuevo match, mensajes, likes y novedades',
                        onTap: () => _openSheet(
                          context,
                          const _NotificationsSettingsSheet(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            EditorialEntrance(
              index: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SectionHeader(title: 'Seguridad'),
                  _SettingsCard(
                    children: [
                      _SettingsTile(
                        key: const Key('settings_blocked_users'),
                        icon: Icons.block_rounded,
                        title: 'Usuarios bloqueados',
                        subtitle: 'Administrá las personas que bloqueaste',
                        onTap: () =>
                            _openSheet(context, const _BlockedUsersSheet()),
                      ),
                      const _SettingsDivider(),
                      _SettingsTile(
                        key: const Key('settings_security'),
                        icon: Icons.shield_outlined,
                        title: 'Centro de seguridad',
                        subtitle: 'Bloqueos, reportes y recomendaciones',
                        onTap: () =>
                            _openSheet(context, const SecurityCenterSheet()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            EditorialEntrance(
              index: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SectionHeader(title: 'Soporte'),
                  _SettingsCard(
                    children: [
                      _SettingsTile(
                        key: const Key('settings_support'),
                        icon: Icons.help_outline_rounded,
                        title: 'Preguntas frecuentes y ayuda',
                        subtitle: 'Guías rápidas y contacto',
                        onTap: () =>
                            _openSheet(context, const SupportCenterSheet()),
                      ),
                      const _SettingsDivider(),
                      _SettingsTile(
                        key: const Key('settings_report_problem'),
                        icon: Icons.bug_report_outlined,
                        title: 'Reportar un problema',
                        subtitle: 'Informá errores o fallos en la app',
                        onTap: () =>
                            _openSheet(context, const _ReportProblemSheet()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            EditorialEntrance(
              index: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
          ],
        ),
      ),
    );
  }

  void _openSheet(BuildContext context, Widget child) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.warmPaper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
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
        if (context.mounted && GoRouter.maybeOf(context) != null) {
          context.go(AppRoutes.welcome);
        }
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
      if (context.mounted && GoRouter.maybeOf(context) != null) {
        context.go(AppRoutes.welcome);
      }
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

class _IdentityAndPreferencesSheet extends ConsumerStatefulWidget {
  const _IdentityAndPreferencesSheet();

  @override
  ConsumerState<_IdentityAndPreferencesSheet> createState() =>
      _IdentityAndPreferencesSheetState();
}

class _IdentityAndPreferencesSheetState
    extends ConsumerState<_IdentityAndPreferencesSheet> {
  String _gender = 'man';
  String _lookingFor = 'everyone';
  bool _showGenderOnProfile = true;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  static const _genderOptions = <(String, String)>[
    ('man', 'Hombre'),
    ('woman', 'Mujer'),
    ('non_binary', 'No binario'),
  ];

  static const _lookingForOptions = <(String, String)>[
    ('women', 'Mujeres'),
    ('men', 'Hombres'),
    ('everyone', 'Todos'),
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrent();
  }

  Future<void> _loadCurrent() async {
    try {
      final client = Supabase.instance.client;
      final uid = client.auth.currentUser?.id;
      if (uid != null) {
        final row = await client
            .from('profiles')
            .select('gender, looking_for, show_gender_on_profile')
            .eq('id', uid)
            .maybeSingle();
        if (row != null && mounted) {
          final g = row['gender'] as String?;
          final lf = (row['looking_for'] as List<dynamic>?)?.cast<String>();
          final showGender = row['show_gender_on_profile'] as bool?;
          setState(() {
            if (g != null && _genderOptions.any((e) => e.$1 == g)) {
              _gender = g;
            }
            if (lf != null && lf.isNotEmpty) {
              final first = lf.first;
              if (_lookingForOptions.any((e) => e.$1 == first)) {
                _lookingFor = first;
              }
            }
            if (showGender != null) {
              _showGenderOnProfile = showGender;
            }
          });
        }
      }
    } catch (_) {
      // Keep defaults when Supabase is not initialized (e.g. preview/test).
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final client = Supabase.instance.client;
      final uid = client.auth.currentUser?.id;
      if (uid != null) {
        await client
            .from('profiles')
            .update({
              'gender': _gender,
              'looking_for': <String>[_lookingFor],
              'show_gender_on_profile': _showGenderOnProfile,
            })
            .eq('id', uid);
      }
      await ref.read(discoveryControllerProvider.notifier).refreshFromBackend();
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preferencias actualizadas')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'No pudimos guardar tus preferencias. Intentá de nuevo.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: _loading
            ? const SizedBox(
                height: 180,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.deepViolet),
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.ink.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Identidad y preferencias',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Cerrar',
                          onPressed: _saving
                              ? null
                              : () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Estos ajustes definen cómo te ven y qué perfiles aparecen en Descubrimiento.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.ink.withValues(alpha: 0.68),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Tu género',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: _genderOptions.map((option) {
                        final selected = _gender == option.$1;
                        return ChoiceChip(
                          label: Text(option.$2),
                          selected: selected,
                          selectedColor: AppColors.deepViolet,
                          backgroundColor: AppColors.warmPaper,
                          checkmarkColor: AppColors.white,
                          labelStyle: TextStyle(
                            color: selected ? AppColors.white : AppColors.ink,
                            fontWeight: FontWeight.w500,
                          ),
                          side: BorderSide(
                            color: selected
                                ? AppColors.deepViolet
                                : AppColors.ink.withValues(alpha: 0.14),
                          ),
                          onSelected: _saving
                              ? null
                              : (_) => setState(() => _gender = option.$1),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Mostrar mi género en mi perfil',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      value: _showGenderOnProfile,
                      onChanged: _saving
                          ? null
                          : (value) =>
                                setState(() => _showGenderOnProfile = value),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Te interesa conocer',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: _lookingForOptions.map((option) {
                        final selected = _lookingFor == option.$1;
                        return ChoiceChip(
                          label: Text(option.$2),
                          selected: selected,
                          selectedColor: AppColors.deepViolet,
                          backgroundColor: AppColors.warmPaper,
                          checkmarkColor: AppColors.white,
                          labelStyle: TextStyle(
                            color: selected ? AppColors.white : AppColors.ink,
                            fontWeight: FontWeight.w500,
                          ),
                          side: BorderSide(
                            color: selected
                                ? AppColors.deepViolet
                                : AppColors.ink.withValues(alpha: 0.14),
                          ),
                          onSelected: _saving
                              ? null
                              : (_) => setState(() => _lookingFor = option.$1),
                        );
                      }).toList(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        _error!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.passCoral,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.deepViolet,
                        foregroundColor: AppColors.white,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : const Text('Guardar cambios'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ChangePasswordSheet extends ConsumerStatefulWidget {
  const _ChangePasswordSheet();

  @override
  ConsumerState<_ChangePasswordSheet> createState() =>
      _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends ConsumerState<_ChangePasswordSheet> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _saving = false;
  String? _error;

  String? _externalProviderLabel() {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return null;
      final providers =
          (user.appMetadata['providers'] as List<dynamic>?)
              ?.map((e) => e.toString().toLowerCase())
              .toList() ??
          const <String>[];
      if (providers.contains('email')) return null;
      if (providers.contains('google')) return 'Google';
      if (providers.contains('apple')) return 'Apple';
      final provider = user.appMetadata['provider']?.toString().toLowerCase();
      if (provider == 'google') return 'Google';
      if (provider == 'apple') return 'Apple';
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (password.length < 8) {
      setState(
        () => _error = 'La contraseña debe tener al menos 8 caracteres.',
      );
      return;
    }
    if (password != confirm) {
      setState(() => _error = 'Las contraseñas no coinciden.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await ref
          .read(accessControllerProvider.notifier)
          .updatePassword(password);
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Contraseña actualizada')));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'No pudimos actualizar la contraseña. Intentá de nuevo.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final externalProvider = _externalProviderLabel();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.ink.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Cambiar contraseña',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.ink),
                  ),
                ],
              ),
              if (externalProvider != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.lavender.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.deepViolet.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.deepViolet,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cuenta vinculada con $externalProvider',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Iniciaste sesión con tu cuenta de $externalProvider, por lo que tu acceso no utiliza una contraseña propia de LiberMatch.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.ink.withValues(alpha: 0.78),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.deepViolet,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('Entendido'),
                ),
              ] else ...[
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Nueva contraseña',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _confirmController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirmar contraseña',
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    _error!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.passCoral,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: _saving ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.deepViolet,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : const Text('Actualizar contraseña'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BlockedUserItem {
  const _BlockedUserItem({required this.id, required this.displayName});

  final String id;
  final String displayName;
}

class _BlockedUsersSheet extends StatefulWidget {
  const _BlockedUsersSheet();

  @override
  State<_BlockedUsersSheet> createState() => _BlockedUsersSheetState();
}

class _BlockedUsersSheetState extends State<_BlockedUsersSheet> {
  bool _loading = true;
  List<_BlockedUserItem> _blocked = const [];

  @override
  void initState() {
    super.initState();
    _loadBlocked();
  }

  Future<void> _loadBlocked() async {
    try {
      final client = Supabase.instance.client;
      final uid = client.auth.currentUser?.id;
      if (uid != null) {
        final rows = await client
            .from('blocks')
            .select('blocked_id, profiles!blocks_blocked_id_fkey(display_name)')
            .eq('blocker_id', uid);
        final items = (rows as List<dynamic>)
            .whereType<Map<String, dynamic>>()
            .map((row) {
              final profile = row['profiles'] as Map<String, dynamic>?;
              return _BlockedUserItem(
                id: row['blocked_id'] as String,
                displayName: (profile?['display_name'] as String?) ?? 'Usuario',
              );
            })
            .toList();
        if (mounted) {
          setState(() => _blocked = items);
        }
      }
    } catch (_) {
      // Keep empty list in offline/test mode.
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _unblock(_BlockedUserItem item) async {
    try {
      final client = Supabase.instance.client;
      final uid = client.auth.currentUser?.id;
      if (uid == null) return;
      await client
          .from('blocks')
          .delete()
          .eq('blocker_id', uid)
          .eq('blocked_id', item.id);
      if (!mounted) return;
      setState(() {
        _blocked = _blocked.where((e) => e.id != item.id).toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Desbloqueaste a ${item.displayName}')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No pudimos desbloquear al usuario. Intentá de nuevo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: _loading
            ? const SizedBox(
                height: 180,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.deepViolet),
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.ink.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Usuarios bloqueados',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Cerrar',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_blocked.isEmpty) ...[
                      Center(
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.lavender.withValues(alpha: 0.2),
                            border: Border.all(
                              color: AppColors.deepViolet.withValues(
                                alpha: 0.16,
                              ),
                            ),
                          ),
                          child: const Icon(
                            Icons.verified_user_outlined,
                            size: 40,
                            color: AppColors.deepViolet,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'No tenés usuarios bloqueados',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Las personas que bloquees desde Descubrir o Mensajes van a aparecer acá.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.ink.withValues(alpha: 0.72),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.deepViolet,
                          foregroundColor: AppColors.white,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: const Text('Listo'),
                      ),
                    ] else ...[
                      for (final item in _blocked)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: AppColors.lavender.withValues(
                              alpha: 0.28,
                            ),
                            child: Text(
                              item.displayName.isNotEmpty
                                  ? item.displayName[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                color: AppColors.deepViolet,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          title: Text(
                            item.displayName,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          trailing: TextButton(
                            onPressed: () => _unblock(item),
                            child: const Text('Desbloquear'),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

class _NotificationsSettingsSheet extends StatefulWidget {
  const _NotificationsSettingsSheet();

  @override
  State<_NotificationsSettingsSheet> createState() =>
      _NotificationsSettingsSheetState();
}

class _NotificationsSettingsSheetState
    extends State<_NotificationsSettingsSheet> {
  bool _newMatch = true;
  bool _messages = true;
  bool _likesReceived = true;
  bool _appNews = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.ink.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Notificaciones',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.ink),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Elegí qué avisos querés mantener activos.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.ink.withValues(alpha: 0.68),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Nuevo match'),
                subtitle: const Text(
                  'Te avisamos cuando haya una conexión mutua.',
                ),
                value: _newMatch,
                onChanged: (v) => setState(() => _newMatch = v),
              ),
              const _SettingsDivider(),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Mensajes'),
                subtitle: const Text('Avisos cuando te escriban en el chat.'),
                value: _messages,
                onChanged: (v) => setState(() => _messages = v),
              ),
              const _SettingsDivider(),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Likes recibidos'),
                subtitle: const Text(
                  'Notificaciones cuando alguien te dé like.',
                ),
                value: _likesReceived,
                onChanged: (v) => setState(() => _likesReceived = v),
              ),
              const _SettingsDivider(),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Novedades de la app'),
                subtitle: const Text(
                  'Mejoras, lanzamientos y consejos de LiberMatch.',
                ),
                value: _appNews,
                onChanged: (v) => setState(() => _appNews = v),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.deepViolet,
                  foregroundColor: AppColors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('Listo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportProblemSheet extends StatefulWidget {
  const _ReportProblemSheet();

  @override
  State<_ReportProblemSheet> createState() => _ReportProblemSheetState();
}

class _ReportProblemSheetState extends State<_ReportProblemSheet> {
  final _detailsController = TextEditingController();
  String _category = 'Error o cierre inesperado';
  bool _includeDiagnostics = true;
  bool _sending = false;
  String? _error;

  static const _categories = <String>[
    'Error o cierre inesperado',
    'Problema con perfiles o fotos',
    'Error en chat o mensajes',
    'Problema de cuenta o acceso',
    'Otro',
  ];

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending) return;
    final details = _detailsController.text.trim();
    if (details.length < 10) {
      setState(() => _error = 'Contanos un poco más (al menos 10 caracteres).');
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Gracias! Recibimos tu reporte y lo vamos a revisar.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = 'No pudimos enviar el reporte. Intentá nuevamente.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.ink.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Reportar un problema',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    onPressed: _sending
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.ink),
                  ),
                ],
              ),
              Text(
                'Elegí la categoría y contanos qué pasó para ayudarnos a mejorar.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.ink.withValues(alpha: 0.68),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: _categories.map((cat) {
                  final selected = _category == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    selectedColor: AppColors.deepViolet,
                    backgroundColor: AppColors.warmPaper,
                    checkmarkColor: AppColors.white,
                    labelStyle: TextStyle(
                      color: selected ? AppColors.white : AppColors.ink,
                      fontWeight: FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: selected
                          ? AppColors.deepViolet
                          : AppColors.ink.withValues(alpha: 0.14),
                    ),
                    onSelected: _sending
                        ? null
                        : (_) => setState(() => _category = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _detailsController,
                maxLines: 4,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Detalle del problema',
                  hintText: 'Contanos qué estabas haciendo y qué ocurrió...',
                  alignLabelWithHint: true,
                ),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Incluir datos técnicos del dispositivo'),
                subtitle: const Text(
                  'Ayuda a reproducir el error sin compartir datos personales.',
                ),
                value: _includeDiagnostics,
                onChanged: _sending
                    ? null
                    : (v) => setState(() => _includeDiagnostics = v),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.passCoral,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: _sending ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.deepViolet,
                  foregroundColor: AppColors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: _sending
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : const Text('Enviar reporte'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
