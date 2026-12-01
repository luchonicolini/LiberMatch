import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../shared/widgets/editorial_pressable.dart';
import '../../../onboarding/presentation/state/onboarding_controller.dart';
import '../../domain/entities/discovery_preferences.dart';
import '../../domain/entities/discovery_profile.dart';

/// Modal bottom sheet for editing Discovery preferences, grouped into clear
/// sections (exploration, visibility/trust, and experience) in LiberMatch style.
class DiscoveryPreferencesSheet extends ConsumerStatefulWidget {
  const DiscoveryPreferencesSheet({
    required this.initialPreferences,
    required this.onApply,
    required this.onReset,
    super.key,
  });

  final DiscoveryPreferences initialPreferences;
  final ValueChanged<DiscoveryPreferences> onApply;
  final VoidCallback onReset;

  @override
  ConsumerState<DiscoveryPreferencesSheet> createState() =>
      _DiscoveryPreferencesSheetState();
}

class _DiscoveryPreferencesSheetState
    extends ConsumerState<DiscoveryPreferencesSheet> {
  late RangeValues _ageRange;
  late Set<ConnectionIntention> _selectedIntentions;
  late DistanceBand _distanceBand;
  late bool _expandDistanceIfEmpty;
  late bool _expandAgeIfEmpty;
  late bool _discoveryEnabled;
  late bool _verifiedOnly;
  late bool _hapticsEnabled;

  @override
  void initState() {
    super.initState();
    _syncFrom(widget.initialPreferences);
  }

  void _syncFrom(DiscoveryPreferences preferences) {
    _ageRange = RangeValues(
      preferences.minAge.toDouble(),
      preferences.maxAge.toDouble(),
    );
    _selectedIntentions = {...preferences.selectedIntentions};
    _distanceBand = preferences.distanceBand;
    _expandDistanceIfEmpty = preferences.expandDistanceIfEmpty;
    _expandAgeIfEmpty = preferences.expandAgeIfEmpty;
    _discoveryEnabled = preferences.discoveryEnabled;
    _verifiedOnly = preferences.verifiedOnly;
    _hapticsEnabled = preferences.hapticsEnabled;
  }

  void _toggleIntention(ConnectionIntention intention) {
    setState(() {
      if (_selectedIntentions.contains(intention)) {
        _selectedIntentions.remove(intention);
      } else {
        _selectedIntentions.add(intention);
      }
    });
  }

  void _applyAndClose() {
    widget.onApply(
      DiscoveryPreferences(
        minAge: _ageRange.start.round(),
        maxAge: _ageRange.end.round(),
        selectedIntentions: _selectedIntentions,
        distanceBand: _distanceBand,
        expandDistanceIfEmpty: _expandDistanceIfEmpty,
        expandAgeIfEmpty: _expandAgeIfEmpty,
        discoveryEnabled: _discoveryEnabled,
        verifiedOnly: _verifiedOnly,
        hapticsEnabled: _hapticsEnabled,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fastDuration = AppMotion.resolve(context, AppMotion.fast);
    final minAge = _ageRange.start.round();
    final maxAge = _ageRange.end.round();

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.warmPaper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Column(
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.ink.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Preferencias',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: AppColors.ink,
                          ),
                        ),
                        EditorialPressable(
                          haptic: EditorialHaptic.selection,
                          minSize: const Size(48, 44),
                          onPressed: () {
                            setState(
                              () => _syncFrom(DiscoveryPreferences.defaults()),
                            );
                            widget.onReset();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            child: Text(
                              'Restablecer',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: AppColors.deepViolet,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xs,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('Exploración'),
                      const SizedBox(height: AppSpacing.sm),
                      _PreferencesCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Ubicación aproximada',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(color: AppColors.ink),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Flexible(
                                  child: Text(
                                    'Buenos Aires, CABA',
                                    textAlign: TextAlign.end,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: AppColors.ink.withValues(
                                        alpha: 0.72,
                                      ),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Se usa solo para calcular bandas aproximadas de distancia.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 12.5,
                                color: AppColors.ink.withValues(alpha: 0.62),
                              ),
                            ),
                            const _CardDivider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Banda de distancia',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(color: AppColors.ink),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'Nunca exacta',
                                  style: AppTypography.mono(
                                    fontSize: 11.5,
                                    color: AppColors.ink.withValues(
                                      alpha: 0.65,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.warmPaper,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.ink.withValues(alpha: 0.08),
                                ),
                              ),
                              child: Row(
                                children: DistanceBand.values.map((band) {
                                  final selected = _distanceBand == band;
                                  return Expanded(
                                    child: EditorialPressable(
                                      haptic: EditorialHaptic.selection,
                                      selected: selected,
                                      borderRadius: BorderRadius.circular(999),
                                      onPressed: () =>
                                          setState(() => _distanceBand = band),
                                      child: AnimatedContainer(
                                        duration: fastDuration,
                                        curve: AppMotion.standardCurve,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? AppColors.deepViolet
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          band.shortLabel,
                                          textAlign: TextAlign.center,
                                          style: AppTypography.mono(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: selected
                                                ? AppColors.white
                                                : AppColors.ink,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _PreferenceSwitchRow(
                              label:
                                  'Mostrar personas más lejos si no hay más perfiles',
                              value: _expandDistanceIfEmpty,
                              onChanged: (value) => setState(
                                () => _expandDistanceIfEmpty = value,
                              ),
                            ),
                            const _CardDivider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Rango de edad',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(color: AppColors.ink),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  '$minAge – $maxAge años',
                                  style: AppTypography.mono(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.deepViolet,
                                  ),
                                ),
                              ],
                            ),
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: AppColors.deepViolet,
                                inactiveTrackColor: AppColors.lavender
                                    .withValues(alpha: 0.35),
                                thumbColor: AppColors.white,
                                overlayColor: AppColors.deepViolet.withValues(
                                  alpha: 0.12,
                                ),
                              ),
                              child: RangeSlider(
                                values: _ageRange,
                                min: DiscoveryPreferences.absoluteMinAge
                                    .toDouble(),
                                max: DiscoveryPreferences.absoluteMaxAge
                                    .toDouble(),
                                divisions:
                                    DiscoveryPreferences.absoluteMaxAge -
                                    DiscoveryPreferences.absoluteMinAge,
                                onChanged: (values) =>
                                    setState(() => _ageRange = values),
                              ),
                            ),
                            _PreferenceSwitchRow(
                              label:
                                  'Mostrar personas levemente fuera de mi rango si me quedo sin perfiles',
                              value: _expandAgeIfEmpty,
                              onChanged: (value) =>
                                  setState(() => _expandAgeIfEmpty = value),
                            ),
                            const _CardDivider(),
                            Text(
                              'Intenciones de conexión',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: ConnectionIntention.values.map((
                                intention,
                              ) {
                                final selected = _selectedIntentions.contains(
                                  intention,
                                );
                                return EditorialPressable(
                                  haptic: EditorialHaptic.selection,
                                  selected: selected,
                                  borderRadius: BorderRadius.circular(999),
                                  onPressed: () => _toggleIntention(intention),
                                  child: AnimatedContainer(
                                    duration: fastDuration,
                                    curve: AppMotion.standardCurve,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.deepViolet
                                          : AppColors.warmPaper,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.deepViolet
                                            : AppColors.ink.withValues(
                                                alpha: 0.12,
                                              ),
                                      ),
                                    ),
                                    child: Text(
                                      intention.label,
                                      style: theme.textTheme.labelLarge
                                          ?.copyWith(
                                            fontSize: 13,
                                            color: selected
                                                ? AppColors.white
                                                : AppColors.ink,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const _SectionLabel('Visibilidad y confianza'),
                      const SizedBox(height: AppSpacing.sm),
                      _PreferencesCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _PreferenceSwitchRow(
                              label: 'Activar exploración',
                              value: _discoveryEnabled,
                              onChanged: (value) =>
                                  setState(() => _discoveryEnabled = value),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Si la desactivás, tu perfil queda pausado en Descubrir pero conservás tus conexiones actuales.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 12.5,
                                color: AppColors.ink.withValues(alpha: 0.62),
                              ),
                            ),
                            const _CardDivider(),
                            _PreferenceSwitchRow(
                              label: 'Solo perfiles verificados',
                              value: _verifiedOnly,
                              onChanged: (value) =>
                                  setState(() => _verifiedOnly = value),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Mostrá únicamente personas que completaron la verificación de perfil.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 12.5,
                                color: AppColors.ink.withValues(alpha: 0.62),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const _SectionLabel('Experiencia'),
                      const SizedBox(height: AppSpacing.sm),
                      _PreferencesCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _PreferenceSwitchRow(
                              label: 'Vibración al deslizar',
                              value: _hapticsEnabled,
                              onChanged: (value) =>
                                  setState(() => _hapticsEnabled = value),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Respuesta táctil suave al pasar, conectar o cambiar de foto.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 12.5,
                                color: AppColors.ink.withValues(alpha: 0.62),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const _SectionLabel('Modo prueba'),
                      const SizedBox(height: AppSpacing.sm),
                      _PreferencesCard(
                        child: EditorialPressable(
                          key: const ValueKey<String>(
                            'preferences-test-onboarding',
                          ),
                          haptic: EditorialHaptic.selection,
                          minSize: const Size(double.infinity, 48),
                          onPressed: () {
                            ref
                                .read(onboardingControllerProvider.notifier)
                                .reset();
                            Navigator.of(context).pop();
                            context.goNamed(AppRoutes.onboardingName);
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Probar Onboarding completo',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            color: AppColors.deepViolet,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Abrí el flujo de registro de 9 pasos desde el inicio.',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontSize: 12.5,
                                            color: AppColors.ink.withValues(
                                              alpha: 0.62,
                                            ),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 20,
                                color: AppColors.deepViolet,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xs,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: EditorialPressable(
                  haptic: EditorialHaptic.medium,
                  borderRadius: BorderRadius.circular(999),
                  onPressed: _applyAndClose,
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.deepViolet,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Aplicar preferencias',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: AppColors.ink.withValues(alpha: 0.68),
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _PreferencesCard extends StatelessWidget {
  const _PreferencesCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.06)),
      ),
      child: child,
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 24,
      thickness: 1,
      color: AppColors.ink.withValues(alpha: 0.07),
    );
  }
}

class _PreferenceSwitchRow extends StatelessWidget {
  const _PreferenceSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Switch.adaptive(
          value: value,
          activeTrackColor: AppColors.deepViolet,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
