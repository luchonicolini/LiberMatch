import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../shared/widgets/editorial_pressable.dart';
import '../../domain/entities/discovery_preferences.dart';
import '../../domain/entities/discovery_profile.dart';

/// Modal bottom sheet for editing Discovery preferences (age range, connection
/// intentions, and coarse distance band).
class DiscoveryPreferencesSheet extends StatefulWidget {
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
  State<DiscoveryPreferencesSheet> createState() =>
      _DiscoveryPreferencesSheetState();
}

class _DiscoveryPreferencesSheetState extends State<DiscoveryPreferencesSheet> {
  late RangeValues _ageRange;
  late Set<ConnectionIntention> _selectedIntentions;
  late DistanceBand _distanceBand;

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fastDuration = AppMotion.resolve(context, AppMotion.fast);
    final minAge = _ageRange.start.round();
    final maxAge = _ageRange.end.round();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.warmPaper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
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
              Text(
                'Preferencias',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rango de edad',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.ink,
                    ),
                  ),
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
                  inactiveTrackColor: AppColors.lavender.withValues(
                    alpha: 0.35,
                  ),
                  thumbColor: AppColors.white,
                  overlayColor: AppColors.deepViolet.withValues(alpha: 0.12),
                ),
                child: RangeSlider(
                  values: _ageRange,
                  min: DiscoveryPreferences.absoluteMinAge.toDouble(),
                  max: DiscoveryPreferences.absoluteMaxAge.toDouble(),
                  divisions:
                      DiscoveryPreferences.absoluteMaxAge -
                      DiscoveryPreferences.absoluteMinAge,
                  onChanged: (values) => setState(() => _ageRange = values),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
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
                children: ConnectionIntention.values.map((intention) {
                  final selected = _selectedIntentions.contains(intention);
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
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.deepViolet
                            : AppColors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: selected
                              ? AppColors.deepViolet
                              : AppColors.ink.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Text(
                        intention.label,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontSize: 13,
                          color: selected ? AppColors.white : AppColors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Banda de distancia',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    'Nunca exacta',
                    style: AppTypography.mono(
                      fontSize: 11.5,
                      color: AppColors.ink.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.white,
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
                        onPressed: () => setState(() => _distanceBand = band),
                        child: AnimatedContainer(
                          duration: fastDuration,
                          curve: AppMotion.standardCurve,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.deepViolet
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            band.shortLabel,
                            textAlign: TextAlign.center,
                            style: AppTypography.mono(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected ? AppColors.white : AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: EditorialPressable(
                      haptic: EditorialHaptic.medium,
                      borderRadius: BorderRadius.circular(999),
                      onPressed: () {
                        widget.onApply(
                          DiscoveryPreferences(
                            minAge: minAge,
                            maxAge: maxAge,
                            selectedIntentions: _selectedIntentions,
                            distanceBand: _distanceBand,
                          ),
                        );
                        Navigator.of(context).pop();
                      },
                      child: Container(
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
                  const SizedBox(width: AppSpacing.sm),
                  EditorialPressable(
                    haptic: EditorialHaptic.selection,
                    minSize: const Size(48, 48),
                    onPressed: () {
                      setState(
                        () => _syncFrom(DiscoveryPreferences.defaults()),
                      );
                      widget.onReset();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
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
      ),
    );
  }
}
