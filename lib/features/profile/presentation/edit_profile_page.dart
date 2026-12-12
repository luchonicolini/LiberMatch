import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../onboarding/data/device_location_service.dart';
import '../../onboarding/domain/entities/lifestyle_options.dart';
import '../../onboarding/domain/entities/occupation_helper.dart';
import '../../discovery/domain/entities/discovery_profile.dart';
import '../../onboarding/presentation/state/onboarding_controller.dart';
import '../domain/profile_completion.dart';
import 'widgets/profile_photo_grid.dart';

const List<String> _editAffinityOptions = [
  'Liberal clásico',
  'Libertario',
  'Minarquista',
  'Capitalista de libre mercado',
  'Afín al ideario de la libertad',
];

/// Full-screen editorial profile editor with animated completion progress,
/// integrated photo grid, tactile chips, and smooth section transitions.
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  late final TextEditingController _bioController;
  late final TextEditingController _occupationController;
  late final TextEditingController _studyController;
  late final TextEditingController _cityController;
  late final TextEditingController _promptController;
  bool _justSaved = false;
  bool _isDetectingLocation = false;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(onboardingControllerProvider).profile;
    final parsed = OccupationHelper.split(profile.educationOrOccupation);
    _bioController = TextEditingController(text: profile.bio);
    _occupationController = TextEditingController(text: parsed.occupation);
    _studyController = TextEditingController(text: parsed.studies);
    _cityController = TextEditingController(text: profile.city);
    _promptController = TextEditingController(text: profile.promptAnswer);
  }

  @override
  void dispose() {
    _bioController.dispose();
    _occupationController.dispose();
    _studyController.dispose();
    _cityController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  void _syncOccupationAndStudies(OnboardingController controller) {
    controller.updateEducationOrOccupation(
      OccupationHelper.combine(
        occupation: _occupationController.text,
        studies: _studyController.text,
      ),
    );
  }

  Future<void> _detectCity(OnboardingController controller) async {
    if (_isDetectingLocation) return;
    setState(() {
      _isDetectingLocation = true;
      _locationError = null;
    });

    final result = await ref
        .read(deviceLocationServiceProvider)
        .detectLocation();
    if (!mounted) return;

    switch (result) {
      case DeviceLocationSuccess(:final city):
        _cityController.text = city;
        controller.updateCity(city);
        setState(() => _isDetectingLocation = false);
      case DeviceLocationServiceDisabled():
        setState(() {
          _isDetectingLocation = false;
          _locationError =
              'Activá el GPS del dispositivo para detectar tu zona.';
        });
      case DeviceLocationPermissionDenied():
        setState(() {
          _isDetectingLocation = false;
          _locationError =
              'No pudimos acceder a tu ubicación. Podés escribir tu ciudad manualmente.';
        });
      case DeviceLocationFailure(:final message):
        setState(() {
          _isDetectingLocation = false;
          _locationError = message;
        });
    }
  }

  Future<void> _handleSave() async {
    final controller = ref.read(onboardingControllerProvider.notifier);
    HapticFeedback.mediumImpact();
    final ok = await controller.saveProfileEdits();
    if (!mounted) return;
    if (ok) {
      setState(() => _justSaved = true);
      await Future<void>.delayed(const Duration(milliseconds: 550));
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AppColors.ink.withValues(alpha: 0.42)),
      filled: true,
      fillColor: AppColors.warmPaper,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.ink.withValues(alpha: 0.12)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.ink.withValues(alpha: 0.12)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.deepViolet, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(onboardingControllerProvider);
    final profile = state.profile;
    final controller = ref.read(onboardingControllerProvider.notifier);
    final completion = ProfileCompletion.evaluate(profile);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.warmPaper,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 1,
            shadowColor: AppColors.ink.withValues(alpha: 0.08),
            leadingWidth: 56,
            leading: IconButton(
              key: const Key('edit_profile_back'),
              tooltip: 'Volver',
              onPressed: state.isSaving
                  ? null
                  : () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
            ),
            title: Text(
              'Editar perfil',
              style: theme.textTheme.titleLarge?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: _SaveActionButton(
                  isSaving: state.isSaving,
                  justSaved: _justSaved,
                  onPressed: _handleSave,
                ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(34),
              child: _CompletionProgressBar(
                percent: completion.percent,
                completedCount: completion.completedCount,
                totalCount: completion.totalCount,
                disableAnimations: disableAnimations,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xxl,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (state.saveError != null) ...[
                  _ErrorBanner(message: state.saveError!),
                  const SizedBox(height: AppSpacing.md),
                ],
                _AnimatedSection(
                  index: 0,
                  disableAnimations: disableAnimations,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _EditorialSectionHeader(
                        number: '01',
                        title: 'Retratos',
                        subtitle: 'Tu primera foto es tu portada en Descubrir.',
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      const _EditorialCard(child: ProfilePhotoGrid()),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _AnimatedSection(
                  index: 1,
                  disableAnimations: disableAnimations,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _EditorialSectionHeader(
                        number: '02',
                        title: 'Identidad y bio',
                        subtitle: 'Contá quién sos con tus propias palabras.',
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _EditorialCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FieldLabel('Sobre mí'),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _bioController,
                              maxLines: 4,
                              maxLength: 240,
                              onChanged: controller.updateBio,
                              decoration: _fieldDecoration(
                                'Contá algo breve sobre vos...',
                              ),
                            ),
                            const _CardDivider(),
                            _FieldLabel('Ocupación'),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _occupationController,
                              onChanged: (_) => setState(() {
                                _syncOccupationAndStudies(controller);
                              }),
                              decoration: _fieldDecoration(
                                'Ej. Docente, Comerciante, Militante...',
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: OccupationHelper.suggestions.map((
                                item,
                              ) {
                                final selected =
                                    _occupationController.text
                                        .trim()
                                        .toLowerCase() ==
                                    item.toLowerCase();
                                return _TactileChip(
                                  label: item,
                                  selected: selected,
                                  disableAnimations: disableAnimations,
                                  onTap: () {
                                    setState(() {
                                      _occupationController.text = selected
                                          ? ''
                                          : item;
                                      _syncOccupationAndStudies(controller);
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                            const _CardDivider(),
                            _FieldLabel('Estudios o formación'),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _studyController,
                              onChanged: (_) =>
                                  _syncOccupationAndStudies(controller),
                              decoration: _fieldDecoration(
                                'Ej. Diseño gráfico / Economía UBA',
                              ),
                            ),
                            const _CardDivider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const _FieldLabel('Ciudad o zona'),
                                TextButton.icon(
                                  onPressed: _isDetectingLocation
                                      ? null
                                      : () => _detectCity(controller),
                                  icon: _isDetectingLocation
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.deepViolet,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.my_location_rounded,
                                          size: 16,
                                          color: AppColors.deepViolet,
                                        ),
                                  label: Text(
                                    _isDetectingLocation
                                        ? 'Detectando...'
                                        : 'Usar ubicación',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: AppColors.deepViolet,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _cityController,
                              onChanged: controller.updateCity,
                              decoration: _fieldDecoration('Ej. Palermo, CABA'),
                            ),
                            if (_locationError != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                _locationError!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _AnimatedSection(
                  index: 2,
                  disableAnimations: disableAnimations,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _EditorialSectionHeader(
                        number: '03',
                        title: 'Pregunta destacada',
                        subtitle: 'Un disparador simple para iniciar charla.',
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _EditorialCard(
                        child: AnimatedSize(
                          duration: disableAnimations
                              ? Duration.zero
                              : const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DropdownButtonFormField<String>(
                                initialValue:
                                    LifestyleOptions.promptQuestions.contains(
                                      profile.promptQuestion,
                                    )
                                    ? profile.promptQuestion
                                    : LifestyleOptions.promptQuestions.first,
                                isExpanded: true,
                                decoration: _fieldDecoration(
                                  'Elegí una pregunta',
                                ),
                                items: LifestyleOptions.promptQuestions
                                    .map(
                                      (q) => DropdownMenuItem<String>(
                                        value: q,
                                        child: Text(
                                          q,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    controller.updatePromptQuestion(value);
                                  }
                                },
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              TextField(
                                controller: _promptController,
                                maxLines: 2,
                                maxLength: 140,
                                onChanged: controller.updatePromptAnswer,
                                decoration: _fieldDecoration('Tu respuesta...'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _AnimatedSection(
                  index: 3,
                  disableAnimations: disableAnimations,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _EditorialSectionHeader(
                        number: '04',
                        title: 'Qué estás buscando',
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _EditorialCard(
                        child: Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: ConnectionIntention.values.map((intention) {
                            return _TactileChip(
                              label: intention.label,
                              selected: profile.intentions.contains(intention),
                              disableAnimations: disableAnimations,
                              onTap: () =>
                                  controller.toggleIntention(intention),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _AnimatedSection(
                  index: 4,
                  disableAnimations: disableAnimations,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _EditorialSectionHeader(
                        number: '05',
                        title: 'Hábitos y estilo de vida',
                        subtitle: 'Opcional · Tocá de nuevo para quitar.',
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _EditorialCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HabitHeaderRow(
                              label: 'Hijos',
                              value: profile.childrenPreference,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: LifestyleOptions.children
                                  .map(
                                    (option) => _TactileChip(
                                      label: option,
                                      selected:
                                          profile.childrenPreference == option,
                                      disableAnimations: disableAnimations,
                                      onTap: () => controller
                                          .setChildrenPreference(option),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const _CardDivider(),
                            _HabitHeaderRow(
                              label: 'Tabaco',
                              value: profile.smokeHabit,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: LifestyleOptions.smoke
                                  .map(
                                    (option) => _TactileChip(
                                      label: option,
                                      selected: profile.smokeHabit == option,
                                      disableAnimations: disableAnimations,
                                      onTap: () =>
                                          controller.setSmokeHabit(option),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const _CardDivider(),
                            _HabitHeaderRow(
                              label: 'Bebida',
                              value: profile.drinkHabit,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: LifestyleOptions.drink
                                  .map(
                                    (option) => _TactileChip(
                                      label: option,
                                      selected: profile.drinkHabit == option,
                                      disableAnimations: disableAnimations,
                                      onTap: () =>
                                          controller.setDrinkHabit(option),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const _CardDivider(),
                            _HabitHeaderRow(
                              label: 'Ejercicio',
                              value: profile.exerciseHabit,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: LifestyleOptions.exercise
                                  .map(
                                    (option) => _TactileChip(
                                      label: option,
                                      selected: profile.exerciseHabit == option,
                                      disableAnimations: disableAnimations,
                                      onTap: () =>
                                          controller.setExerciseHabit(option),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const _CardDivider(),
                            _HabitHeaderRow(
                              label: 'Mascotas',
                              value: profile.petsHabit,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: LifestyleOptions.pets
                                  .map(
                                    (option) => _TactileChip(
                                      label: option,
                                      selected: profile.petsHabit == option,
                                      disableAnimations: disableAnimations,
                                      onTap: () =>
                                          controller.setPetsHabit(option),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const _CardDivider(),
                            _HabitHeaderRow(
                              label: 'Signo',
                              value: profile.zodiacSign,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: LifestyleOptions.zodiac
                                  .map(
                                    (option) => _TactileChip(
                                      label: option,
                                      selected: profile.zodiacSign == option,
                                      disableAnimations: disableAnimations,
                                      onTap: () =>
                                          controller.setZodiacSign(option),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _AnimatedSection(
                  index: 5,
                  disableAnimations: disableAnimations,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _EditorialSectionHeader(
                        number: '06',
                        title: 'Intereses',
                        trailing: '${profile.interests.length}/6',
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _EditorialCard(
                        child: Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: LifestyleOptions.allInterests
                              .map(
                                (interest) => _TactileChip(
                                  label: interest,
                                  selected: profile.interests.contains(
                                    interest,
                                  ),
                                  disableAnimations: disableAnimations,
                                  onTap: () =>
                                      controller.toggleInterest(interest),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _AnimatedSection(
                  index: 6,
                  disableAnimations: disableAnimations,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _EditorialSectionHeader(
                        number: '07',
                        title: 'Afinidad',
                        subtitle:
                            'Opcional · Solo se muestra si activás esta opción.',
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _EditorialCard(
                        child: AnimatedSize(
                          duration: disableAnimations
                              ? Duration.zero
                              : const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SwitchListTile.adaptive(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  'Mostrar afinidad en mi perfil',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: AppColors.ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  'Podés ocultarla o cambiarla cuando quieras.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.ink.withValues(
                                      alpha: 0.65,
                                    ),
                                  ),
                                ),
                                value: profile.politicalAffinityConsent,
                                onChanged: (value) {
                                  HapticFeedback.selectionClick();
                                  controller.setPoliticalAffinityConsent(value);
                                },
                              ),
                              if (profile.politicalAffinityConsent) ...[
                                const _CardDivider(),
                                Wrap(
                                  spacing: AppSpacing.xs,
                                  runSpacing: AppSpacing.xs,
                                  children: _editAffinityOptions
                                      .map(
                                        (affinity) => _TactileChip(
                                          label: affinity,
                                          selected:
                                              profile.politicalAffinityLabel ==
                                              affinity,
                                          disableAnimations: disableAnimations,
                                          onTap: () => controller
                                              .selectPoliticalAffinity(
                                                affinity,
                                              ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveActionButton extends StatelessWidget {
  const _SaveActionButton({
    required this.isSaving,
    required this.justSaved,
    required this.onPressed,
  });

  final bool isSaving;
  final bool justSaved;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FilledButton(
      key: const Key('edit_profile_save'),
      onPressed: isSaving || justSaved ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: justSaved ? AppColors.deepViolet : AppColors.ink,
        foregroundColor: AppColors.white,
        minimumSize: const Size(88, 38),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        shape: const StadiumBorder(),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: isSaving
            ? const SizedBox(
                key: ValueKey('saving'),
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.white,
                ),
              )
            : justSaved
            ? const Icon(
                Icons.check_rounded,
                key: ValueKey('saved'),
                size: 18,
                color: AppColors.white,
              )
            : Text(
                'Guardar',
                key: const ValueKey('idle'),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}

class _CompletionProgressBar extends StatelessWidget {
  const _CompletionProgressBar({
    required this.percent,
    required this.completedCount,
    required this.totalCount,
    required this.disableAnimations,
  });

  final int percent;
  final int completedCount;
  final int totalCount;
  final bool disableAnimations;

  @override
  Widget build(BuildContext context) {
    final target = (percent.clamp(0, 100)) / 100.0;
    final isComplete = percent >= 100;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.warmPaper,
        border: Border(
          bottom: BorderSide(color: AppColors.ink.withValues(alpha: 0.08)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isComplete) ...[
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: AppColors.deepViolet,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    isComplete
                        ? 'Perfil completo · Listo para destacar'
                        : 'Completitud del perfil ($completedCount/$totalCount)',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: isComplete
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: isComplete
                          ? AppColors.ink
                          : AppColors.ink.withValues(alpha: 0.68),
                    ),
                  ),
                ],
              ),
              Container(
                padding: isComplete
                    ? const EdgeInsets.symmetric(horizontal: 8, vertical: 2)
                    : EdgeInsets.zero,
                decoration: isComplete
                    ? BoxDecoration(
                        color: AppColors.deepViolet,
                        borderRadius: BorderRadius.circular(999),
                      )
                    : null,
                child: Text(
                  '$percent%',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isComplete ? AppColors.white : AppColors.deepViolet,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: target, end: target),
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 4,
                  backgroundColor: AppColors.ink.withValues(alpha: 0.08),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.deepViolet,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedSection extends StatefulWidget {
  const _AnimatedSection({
    required this.index,
    required this.disableAnimations,
    required this.child,
  });

  final int index;
  final bool disableAnimations;
  final Widget child;

  @override
  State<_AnimatedSection> createState() => _AnimatedSectionState();
}

class _AnimatedSectionState extends State<_AnimatedSection> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    if (widget.disableAnimations) {
      _visible = true;
    } else {
      Future<void>.delayed(Duration(milliseconds: 35 * widget.index), () {
        if (mounted) {
          setState(() => _visible = true);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.disableAnimations) return widget.child;
    return AnimatedOpacity(
      opacity: _visible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.03),
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class _EditorialSectionHeader extends StatelessWidget {
  const _EditorialSectionHeader({
    required this.number,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String number;
  final String title;
  final String? subtitle;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              number,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.deepViolet,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title.toUpperCase(),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: AppColors.ink.withValues(alpha: 0.72),
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing!,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepViolet,
                ),
              ),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.ink.withValues(alpha: 0.64),
            ),
          ),
        ],
      ],
    );
  }
}

class _EditorialCard extends StatelessWidget {
  const _EditorialCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.08)),
      ),
      child: child,
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: AppColors.ink,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _HabitHeaderRow extends StatelessWidget {
  const _HabitHeaderRow({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: _FieldLabel(label)),
        if (value != null)
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.lavender.withValues(alpha: 0.24),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                value!,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.deepViolet,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: AppSpacing.lg,
      thickness: 1,
      color: AppColors.ink.withValues(alpha: 0.07),
    );
  }
}

class _TactileChip extends StatelessWidget {
  const _TactileChip({
    required this.label,
    required this.selected,
    required this.disableAnimations,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool disableAnimations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: AnimatedScale(
        scale: selected ? 1.02 : 1.0,
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            borderRadius: BorderRadius.circular(999),
            child: AnimatedContainer(
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? AppColors.deepViolet : AppColors.warmPaper,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: selected
                      ? AppColors.deepViolet
                      : AppColors.ink.withValues(alpha: 0.14),
                ),
              ),
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: selected ? AppColors.white : AppColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: theme.colorScheme.onErrorContainer,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
