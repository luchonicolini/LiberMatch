import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../discovery/presentation/state/discovery_controller.dart';

/// Bottom sheet to edit gender identity, profile visibility, and who the user
/// wants to meet.
class IdentityPreferencesSheet extends ConsumerStatefulWidget {
  const IdentityPreferencesSheet({super.key});

  @override
  ConsumerState<IdentityPreferencesSheet> createState() =>
      _IdentityPreferencesSheetState();
}

class _IdentityPreferencesSheetState
    extends ConsumerState<IdentityPreferencesSheet> {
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
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.warmPaper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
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
                    child: CircularProgressIndicator(
                      color: AppColors.deepViolet,
                    ),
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
                                : (_) =>
                                      setState(() => _lookingFor = option.$1),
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
      ),
    );
  }
}
