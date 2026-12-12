import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../shared/widgets/editorial_pressable.dart';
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
  late double _distanceKm;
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
    _distanceKm = preferences.maxDistanceKm.toDouble().clamp(1, 100);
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
        _selectedIntentions
          ..clear()
          ..add(intention);
      }
    });
  }

  void _applyAndClose() {
    final km = _distanceKm.round().clamp(1, 100);
    final mappedBand = km <= 5
        ? DistanceBand.under5Km
        : (km <= 15 ? DistanceBand.fiveTo10Km : DistanceBand.tenTo25Km);
    widget.onApply(
      DiscoveryPreferences(
        minAge: _ageRange.start.round(),
        maxAge: _ageRange.end.round(),
        selectedIntentions: _selectedIntentions,
        distanceBand: mappedBand,
        maxDistanceKm: km,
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
                          key: const Key('preferences_close_button'),
                          semanticLabel: 'Cerrar preferencias',
                          haptic: EditorialHaptic.selection,
                          borderRadius: BorderRadius.circular(999),
                          minSize: const Size(48, 48),
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Icon(
                            Icons.close_rounded,
                            color: AppColors.ink,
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
                                    'Distancia máxima',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(color: AppColors.ink),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  '${_distanceKm.round()} km',
                                  style: AppTypography.mono(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.deepViolet,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: AppColors.deepViolet,
                                inactiveTrackColor: AppColors.ink.withValues(
                                  alpha: 0.14,
                                ),
                                thumbColor: AppColors.deepViolet,
                                overlayColor: AppColors.deepViolet.withValues(
                                  alpha: 0.14,
                                ),
                                trackHeight: 4,
                              ),
                              child: Slider(
                                value: _distanceKm.clamp(1, 100),
                                min: 1,
                                max: 100,
                                divisions: 99,
                                label: '${_distanceKm.round()} km',
                                onChanged: (value) {
                                  setState(() => _distanceKm = value);
                                },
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
                      const SizedBox(height: AppSpacing.md),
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
