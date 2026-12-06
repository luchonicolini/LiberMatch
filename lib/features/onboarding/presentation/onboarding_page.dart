import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/widgets/editorial_pressable.dart';
import '../../authentication/domain/access_state.dart';
import '../../authentication/presentation/state/access_controller.dart';
import '../../discovery/domain/entities/discovery_profile.dart';
import '../../profile/presentation/widgets/profile_photo_grid.dart';
import '../data/device_location_service.dart';
import '../domain/entities/onboarding_profile.dart';
import 'state/onboarding_controller.dart';

/// Complete 11-step onboarding wizard aligned with `docs/UX_ONBOARDING_PROFILE.md`,
/// `docs/PRODUCT.md`, and `docs/SECURITY.md`.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _studyController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _promptController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  bool _isMovingForward = true;
  bool _isDetectingLocation = false;
  String? _locationError;
  bool _locationNeedsSettings = false;
  bool _locationServiceDisabled = false;

  Future<void> _requestDeviceLocation(OnboardingController controller) async {
    if (_isDetectingLocation) return;
    setState(() {
      _isDetectingLocation = true;
      _locationError = null;
      _locationNeedsSettings = false;
      _locationServiceDisabled = false;
    });

    final result = await ref
        .read(deviceLocationServiceProvider)
        .detectLocation();
    if (!mounted) return;

    switch (result) {
      case DeviceLocationSuccess(:final city):
        _cityController.text = city;
        controller.updateCity(city);
        setState(() {
          _isDetectingLocation = false;
        });
      case DeviceLocationServiceDisabled():
        setState(() {
          _isDetectingLocation = false;
          _locationServiceDisabled = true;
          _locationError =
              'Activá el GPS del dispositivo para poder detectar tu zona.';
        });
      case DeviceLocationPermissionDenied(:final isPermanent):
        setState(() {
          _isDetectingLocation = false;
          _locationNeedsSettings = isPermanent;
          _locationError = isPermanent
              ? 'El permiso de ubicación está bloqueado. Habilitalo desde Ajustes para continuar.'
              : 'Necesitamos tu ubicación para mostrarte personas dentro de tu rango. Sin permiso no podés continuar.';
        });
      case DeviceLocationFailure(:final message):
        setState(() {
          _isDetectingLocation = false;
          _locationError = message;
        });
    }
  }

  static const List<String> _exerciseOptions = [
    'Todos los días',
    'A menudo',
    'A veces',
    'Nunca',
  ];

  static const List<String> _petOptions = [
    'Perro',
    'Gato',
    'No tengo, pero me encantan',
    'Sin mascotas',
  ];

  static const List<String> _drinkOptions = [
    'Socialmente',
    'En ocasiones especiales',
    'No tomo alcohol',
  ];

  static const List<String> _smokeOptions = [
    'No fumo',
    'Ocasionalmente',
    'Fumo',
  ];

  static const List<String> _promptQuestions = [
    'Mi fin de semana ideal incluye...',
    'No son vacaciones si no...',
    'Un plan simple que siempre mejora la semana...',
    'Algo que valoro mucho en otra persona...',
  ];

  static const Map<String, List<String>> _interestGroups = {
    'Aire libre y vida cotidiana': [
      'Café',
      'Mate',
      'Viajes',
      'Naturaleza',
      'Montaña',
      'Deporte',
    ],
    'Cultura y proyectos': [
      'Lectura',
      'Cine',
      'Música',
      'Economía',
      'Emprender',
      'Gastronomía',
    ],
  };

  static const List<String> _affinityOptions = [
    'Liberal clásico',
    'Libertario',
    'Minarquista',
    'Ideas de la libertad',
    'Prefiero no definirlo',
  ];

  @override
  void initState() {
    super.initState();
    final initial = ref.read(onboardingControllerProvider).profile;
    _nameController.text = initial.name;
    _studyController.text = initial.educationOrOccupation;
    _bioController.text = initial.bio;
    _promptController.text = initial.promptAnswer;
    _cityController.text = initial.locationDetected ? initial.city : '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _studyController.dispose();
    _bioController.dispose();
    _promptController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _handlePrimaryAction(
    OnboardingState state,
    OnboardingController controller,
  ) async {
    if (state.currentStep == 0) {
      controller.acceptRules();
      _goNext(controller);
      return;
    }

    if (state.currentStep == 1) {
      final name = state.profile.name.trim();
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => Dialog(
          backgroundColor: AppColors.warmPaper,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '¡Hola, $name!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Hay mucho para descubrir por acá, pero antes armemos tu perfil.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                EditorialPressable(
                  key: const ValueKey<String>('onboarding-confirm-name-go'),
                  haptic: EditorialHaptic.medium,
                  borderRadius: BorderRadius.circular(999),
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: Container(
                    width: double.infinity,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.deepViolet,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Vamos',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                EditorialPressable(
                  haptic: EditorialHaptic.selection,
                  borderRadius: BorderRadius.circular(999),
                  minSize: const Size(double.infinity, 44),
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      'Editar nombre',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.deepViolet,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (confirmed == true && mounted) {
        _goNext(controller);
      }
      return;
    }

    if (state.isLastStep) {
      _finish();
    } else {
      _goNext(controller);
    }
  }

  void _goNext(OnboardingController controller) {
    setState(() => _isMovingForward = true);
    HapticFeedback.lightImpact();
    controller.nextStep();
  }

  void _goSkip(OnboardingController controller) {
    setState(() => _isMovingForward = true);
    HapticFeedback.selectionClick();
    controller.skipCurrentStep();
  }

  void _goPrevious(OnboardingController controller) {
    setState(() => _isMovingForward = false);
    HapticFeedback.selectionClick();
    controller.previousStep();
  }

  Future<void> _finish({bool skipAffinity = false}) async {
    HapticFeedback.mediumImpact();
    final saved = await ref
        .read(onboardingControllerProvider.notifier)
        .completeOnboarding(skipAffinity: skipAffinity);
    if (saved && mounted) {
      context.goNamed(AppRoutes.discoveryName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final step = state.currentStep;
    final stepLabel = (step + 1).toString().padLeft(2, '0');
    final totalLabel = OnboardingState.totalSteps.toString().padLeft(2, '0');
    final stepDuration = AppMotion.resolve(context, AppMotion.medium);
    final fastDuration = AppMotion.resolve(context, AppMotion.fast);

    final primaryLabel = switch (step) {
      0 => 'Acepto y continuar',
      7 => 'Continuar (${state.profile.habitsAnsweredCount}/4)',
      _ => state.isLastStep ? 'Finalizar y descubrir' : 'Continuar',
    };

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      EditorialPressable(
                        key: const Key('onboarding_back_button'),
                        semanticLabel: state.isFirstStep
                            ? 'Volver al inicio de sesión'
                            : 'Paso anterior',
                        haptic: EditorialHaptic.selection,
                        borderRadius: BorderRadius.circular(999),
                        minSize: const Size(48, 48),
                        onPressed: () {
                          if (state.isFirstStep) {
                            ref
                                .read(accessControllerProvider.notifier)
                                .signOut();
                            context.goNamed(AppRoutes.loginName);
                            return;
                          }
                          _goPrevious(controller);
                        },
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.ink.withValues(alpha: 0.1),
                            ),
                          ),
                          child: const Icon(
                            Icons.chevron_left_rounded,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: fastDuration,
                        child: Container(
                          key: ValueKey<String>('step-pill-$stepLabel'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.ink.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Text(
                            'Paso $stepLabel / $totalLabel',
                            style: AppTypography.mono(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.deepViolet,
                            ),
                          ),
                        ),
                      ),
                      if (state.isCurrentStepSkippable)
                        EditorialPressable(
                          key: const ValueKey<String>('onboarding-top-skip'),
                          haptic: EditorialHaptic.selection,
                          minSize: const Size(48, 44),
                          onPressed: () => _goSkip(controller),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              'Omitir',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: AppColors.deepViolet,
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Center(
                    child: AnimatedSmoothIndicator(
                      key: const ValueKey<String>('onboarding-step-indicator'),
                      activeIndex: step,
                      count: OnboardingState.totalSteps,
                      duration: stepDuration,
                      curve: AppMotion.editorialCurve,
                      effect: ExpandingDotsEffect(
                        dotHeight: 6,
                        dotWidth: 6,
                        spacing: 6,
                        expansionFactor: 3.2,
                        activeDotColor: AppColors.deepViolet,
                        dotColor: AppColors.lavender.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                child: ClipRect(
                  child: AnimatedSwitcher(
                    duration: stepDuration,
                    switchInCurve: const Interval(
                      0.35,
                      1.0,
                      curve: Curves.easeOutCubic,
                    ),
                    switchOutCurve: const Interval(
                      0.65,
                      1.0,
                      curve: Curves.easeIn,
                    ),
                    transitionBuilder: (child, animation) {
                      final isIncoming = child.key == ValueKey<int>(step);
                      final offsetBegin = isIncoming
                          ? Offset(_isMovingForward ? 0.22 : -0.22, 0)
                          : Offset(_isMovingForward ? -0.14 : 0.14, 0);
                      final slide = Tween<Offset>(
                        begin: offsetBegin,
                        end: Offset.zero,
                      ).animate(animation);
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(position: slide, child: child),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<int>(step),
                      child: _buildStepBody(context, state, controller),
                    ),
                  ),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (state.saveError != null) ...[
                    Container(
                      key: const ValueKey<String>('onboarding-save-error'),
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.passCoral.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.passCoral.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 18,
                            color: AppColors.passCoral,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              state.saveError!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  EditorialPressable(
                    key: const ValueKey<String>('onboarding-continue-button'),
                    haptic: EditorialHaptic.medium,
                    borderRadius: BorderRadius.circular(999),
                    onPressed: state.canProceed && !state.isSaving
                        ? () => _handlePrimaryAction(state, controller)
                        : null,
                    child: AnimatedContainer(
                      duration: fastDuration,
                      curve: AppMotion.standardCurve,
                      width: double.infinity,
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: state.canProceed && !state.isSaving
                            ? AppColors.deepViolet
                            : AppColors.ink.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: state.canProceed && !state.isSaving
                            ? [
                                BoxShadow(
                                  color: AppColors.deepViolet.withValues(
                                    alpha: 0.28,
                                  ),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ]
                            : null,
                      ),
                      child: state.isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppColors.white,
                              ),
                            )
                          : Text(
                              primaryLabel,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: state.canProceed
                                    ? AppColors.white
                                    : AppColors.ink.withValues(alpha: 0.45),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  if (state.isLastStep && state.canProceed) ...[
                    const SizedBox(height: AppSpacing.xs),
                    EditorialPressable(
                      key: const ValueKey<String>('onboarding-skip-button'),
                      haptic: EditorialHaptic.selection,
                      borderRadius: BorderRadius.circular(999),
                      minSize: const Size(double.infinity, 48),
                      onPressed: state.canProceed && !state.isSaving
                          ? () => _finish(skipAffinity: true)
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'Omitir afinidad y finalizar',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: state.canProceed && !state.isSaving
                                ? AppColors.deepViolet
                                : AppColors.ink.withValues(alpha: 0.35),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepBody(
    BuildContext context,
    OnboardingState state,
    OnboardingController controller,
  ) {
    final theme = Theme.of(context);
    final profile = state.profile;

    switch (state.currentStep) {
      case 0:
        return _StepLayout(
          title: 'Bienvenido a LiberMatch',
          subtitle: 'Para cuidar la comunidad, seguí estas cuatro normas.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _RuleCard(
                title: 'Sé auténtico',
                body:
                    'Asegurate de que tus fotos, edad y presentación reflejen quién sos realmente.',
              ),
              SizedBox(height: AppSpacing.sm),
              _RuleCard(
                title: 'Cuidate',
                body:
                    'No compartas datos sensibles demasiado pronto y usá siempre los canales de la app.',
              ),
              SizedBox(height: AppSpacing.sm),
              _RuleCard(
                title: 'Respeto ante todo',
                body:
                    'La afinidad define el contexto de la comunidad; tratá a las demás personas con respeto.',
              ),
              SizedBox(height: AppSpacing.sm),
              _RuleCard(
                title: 'Reportá conductas indebidas',
                body:
                    'Siempre podés bloquear o reportar perfiles y mensajes que no cuiden el entorno.',
              ),
            ],
          ),
        );
      case 1:
        return _StepLayout(
          title: '¿Cuál es tu nombre?',
          subtitle: 'Así aparecerá en tu perfil. No se puede cambiar después.',
          child: TextField(
            key: const ValueKey<String>('onboarding-name-input'),
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            onChanged: controller.updateName,
            decoration: _inputDecoration('Tu nombre'),
          ),
        );
      case 2:
        final birthDate = profile.birthDate;
        final isAdult = birthDate != null && AccessState.isAtLeast18(birthDate);
        return _StepLayout(
          title: '¿Tu cumple?',
          subtitle:
              'Deslizá Día, Mes y Año. En tu perfil mostramos tu edad, no tu fecha de nacimiento.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BirthDateWheelPicker(
                selectedDate: birthDate,
                onChanged: (date) {
                  HapticFeedback.selectionClick();
                  controller.updateBirthDate(date);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              if (birthDate != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isAdult
                        ? AppColors.lavender.withValues(alpha: 0.22)
                        : AppColors.passCoral.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isAdult
                            ? Icons.check_circle_outline_rounded
                            : Icons.info_outline_rounded,
                        size: 18,
                        color: isAdult
                            ? AppColors.deepViolet
                            : AppColors.passCoral,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isAdult
                              ? '${_calculateAge(birthDate)} años · Mayor de 18 años'
                              : 'Debés tener al menos 18 años para continuar.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isAdult
                                ? AppColors.deepViolet
                                : AppColors.passCoral,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      case 3:
        return _StepLayout(
          title: '¿Cuál es tu género?',
          subtitle:
              'Seleccioná la opción que te describa para mostrarte a las personas correctas.',
          child: Column(
            children: [
              for (final option in GenderOption.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _SelectableOptionCard(
                    label: option.label,
                    selected: profile.gender == option,
                    onTap: () => controller.selectGender(option),
                  ),
                ),
              const SizedBox(height: AppSpacing.xs),
              CheckboxListTile(
                value: profile.showGenderOnProfile,
                activeColor: AppColors.deepViolet,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  'Mostrar género en mi perfil',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onChanged: (value) =>
                    controller.toggleShowGenderOnProfile(value ?? false),
              ),
            ],
          ),
        );
      case 4:
        return _StepLayout(
          title: '¿A quiénes te interesa ver?',
          subtitle: 'Podés elegir una o más opciones.',
          child: Column(
            children: LookingForOption.values.map((option) {
              final selected = profile.lookingFor.contains(option);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _SelectableOptionCard(
                  label: option.label,
                  selected: selected,
                  onTap: () => controller.toggleLookingFor(option),
                ),
              );
            }).toList(),
          ),
        );
      case 5:
        return _StepLayout(
          title: '¿Qué estás buscando?',
          subtitle: 'Elegí una opción. Todo está bien si cambia más adelante.',
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 1.45,
            children: ConnectionIntention.values.map((intention) {
              final selected = profile.intentions.contains(intention);
              final visual = _intentionVisual(intention);
              return EditorialPressable(
                haptic: EditorialHaptic.selection,
                selected: selected,
                borderRadius: BorderRadius.circular(18),
                onPressed: () => controller.toggleIntention(intention),
                child: AnimatedContainer(
                  duration: AppMotion.resolve(context, AppMotion.fast),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.deepViolet : AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected
                          ? AppColors.deepViolet
                          : AppColors.ink.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected
                              ? AppColors.white.withValues(alpha: 0.18)
                              : visual.$2.withValues(alpha: 0.14),
                        ),
                        child: Text(
                          visual.$1,
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Flexible(
                        child: Text(
                          intention.label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: selected ? AppColors.white : AppColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      case 6:
        return _StepLayout(
          title: 'Estudios o actividad',
          subtitle: 'Así aparecerá en la sección "Lo básico" de tu perfil.',
          child: TextField(
            controller: _studyController,
            textCapitalization: TextCapitalization.sentences,
            onChanged: controller.updateEducationOrOccupation,
            decoration: _inputDecoration('Ej: Diseño Gráfico · UBA o Software'),
          ),
        );
      case 7:
        return _StepLayout(
          title: 'Hablemos sobre hábitos',
          subtitle: 'Compartí tu estilo de vida para encontrar más afinidad.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HabitGroup(
                icon: Icons.fitness_center_rounded,
                question: '¿Hacés ejercicio?',
                options: _exerciseOptions,
                selected: profile.exerciseHabit,
                onSelect: controller.setExerciseHabit,
              ),
              const SizedBox(height: AppSpacing.md),
              _HabitGroup(
                icon: Icons.pets_outlined,
                question: '¿Tenés mascotas?',
                options: _petOptions,
                selected: profile.petsHabit,
                onSelect: controller.setPetsHabit,
              ),
              const SizedBox(height: AppSpacing.md),
              _HabitGroup(
                icon: Icons.local_bar_outlined,
                question: '¿Cada cuánto tomás?',
                options: _drinkOptions,
                selected: profile.drinkHabit,
                onSelect: controller.setDrinkHabit,
              ),
              const SizedBox(height: AppSpacing.md),
              _HabitGroup(
                icon: Icons.smoke_free_rounded,
                question: '¿Cada cuánto fumás?',
                options: _smokeOptions,
                selected: profile.smokeHabit,
                onSelect: controller.setSmokeHabit,
              ),
            ],
          ),
        );
      case 8:
        final photoCount = profile.photoLabels.length;
        return _StepLayout(
          title: 'Agregá fotos recientes',
          subtitle:
              'Subí al menos 1 foto para poder continuar (este paso no se puede omitir). Podés sumar hasta 6.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ProfilePhotoGrid(),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.ink.withValues(alpha: 0.06),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 42,
                      height: 42,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: photoCount / 6,
                            strokeWidth: 3.5,
                            backgroundColor: AppColors.lavender.withValues(
                              alpha: 0.25,
                            ),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.deepViolet,
                            ),
                          ),
                          Text(
                            '$photoCount/6',
                            style: AppTypography.mono(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        photoCount == 0
                            ? 'Obligatorio: sumá al menos 1 foto para activar tu perfil y poder continuar.'
                            : 'Consejo: sumar 3 o más fotos claras ayuda a generar más confianza.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: photoCount == 0
                              ? AppColors.ink
                              : AppColors.ink.withValues(alpha: 0.72),
                          fontWeight: photoCount == 0
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      case 9:
        return _StepLayout(
          title: 'Sobre vos e intereses',
          subtitle:
              'Escribí tu bio, respondé una frase destacada y elegí hasta 6 intereses.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const ValueKey<String>('onboarding-bio-input'),
                controller: _bioController,
                minLines: 3,
                maxLines: 5,
                maxLength: 300,
                onChanged: controller.updateBio,
                decoration: _inputDecoration(
                  'Contá algo sobre vos, tus planes o lo que disfrutás...',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Frase destacada',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              DropdownButtonFormField<String>(
                initialValue: profile.promptQuestion,
                isExpanded: true,
                decoration: _inputDecoration('Elegí una pregunta'),
                items: _promptQuestions
                    .map(
                      (q) => DropdownMenuItem<String>(
                        value: q,
                        child: Text(
                          q,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium,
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
                maxLength: 150,
                onChanged: controller.updatePromptAnswer,
                decoration: _inputDecoration('Tu respuesta...'),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Intereses (${profile.interests.length}/6)',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final entry in _interestGroups.entries) ...[
                Text(
                  entry.key,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.68),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: entry.value.map((interest) {
                    return _ChipOption(
                      label: interest,
                      selected: profile.interests.contains(interest),
                      onTap: () => controller.toggleInterest(interest),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ],
          ),
        );
      case 10:
      default:
        return _StepLayout(
          title: 'Ciudad y afinidad',
          subtitle:
              'Activá tu ubicación para calcular distancias reales (nunca mostramos tu dirección exacta) y decidí si querés mostrar tu afinidad.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: profile.locationDetected
                        ? AppColors.deepViolet.withValues(alpha: 0.35)
                        : AppColors.ink.withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: profile.locationDetected
                                ? AppColors.deepViolet.withValues(alpha: 0.12)
                                : AppColors.terracotta.withValues(alpha: 0.16),
                          ),
                          child: Icon(
                            profile.locationDetected
                                ? Icons.location_on_rounded
                                : Icons.my_location_rounded,
                            color: profile.locationDetected
                                ? AppColors.deepViolet
                                : AppColors.ink,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.locationDetected
                                    ? profile.city
                                    : 'Ubicación requerida',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: AppColors.ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                profile.locationDetected
                                    ? 'Zona detectada por GPS · solo se muestra tu distancia aproximada.'
                                    : 'Necesitamos tu permiso de GPS para ubicar tu zona y rango.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.ink.withValues(alpha: 0.68),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_locationError != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.passCoral.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _locationError!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.passCoral,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const ValueKey<String>(
                          'onboarding-detect-location',
                        ),
                        onPressed: _isDetectingLocation
                            ? null
                            : () => _requestDeviceLocation(controller),
                        style: FilledButton.styleFrom(
                          backgroundColor: profile.locationDetected
                              ? AppColors.warmPaper
                              : AppColors.deepViolet,
                          foregroundColor: profile.locationDetected
                              ? AppColors.deepViolet
                              : AppColors.white,
                          minimumSize: const Size.fromHeight(48),
                          shape: const StadiumBorder(),
                        ),
                        icon: _isDetectingLocation
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                profile.locationDetected
                                    ? Icons.refresh_rounded
                                    : Icons.gps_fixed_rounded,
                                size: 18,
                              ),
                        label: Text(
                          _isDetectingLocation
                              ? 'Detectando ubicación...'
                              : profile.locationDetected
                              ? 'Actualizar ubicación'
                              : 'Activar ubicación',
                        ),
                      ),
                    ),
                    if (_locationNeedsSettings || _locationServiceDisabled) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Center(
                        child: TextButton(
                          onPressed: () {
                            if (_locationServiceDisabled) {
                              Geolocator.openLocationSettings();
                            } else {
                              Geolocator.openAppSettings();
                            }
                          },
                          child: Text(
                            _locationServiceDisabled
                                ? 'Abrir ajustes de ubicación'
                                : 'Abrir ajustes de la app',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: AppColors.deepViolet,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Distancia máxima',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    profile.distanceBand.shortLabel,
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
                  inactiveTrackColor: AppColors.ink.withValues(alpha: 0.14),
                  thumbColor: AppColors.deepViolet,
                  overlayColor: AppColors.deepViolet.withValues(alpha: 0.14),
                  trackHeight: 4,
                  tickMarkShape: SliderTickMarkShape.noTickMark,
                ),
                child: Slider(
                  key: const ValueKey<String>('onboarding-distance-slider'),
                  value: profile.distanceBand.index.toDouble(),
                  min: 0,
                  max: (DistanceBand.values.length - 1).toDouble(),
                  divisions: DistanceBand.values.length - 1,
                  label: profile.distanceBand.shortLabel,
                  onChanged: (value) {
                    HapticFeedback.selectionClick();
                    controller.updateDistanceBand(
                      DistanceBand.values[value.round()],
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.ink.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mostrar mi afinidad (opcional)',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'LiberMatch conecta personas afines a las ideas de la libertad. Podés desactivarlo cuando quieras.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 12.5,
                              color: AppColors.ink.withValues(alpha: 0.65),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Switch.adaptive(
                      key: const ValueKey<String>('onboarding-affinity-switch'),
                      value: profile.politicalAffinityConsent,
                      activeTrackColor: AppColors.deepViolet,
                      onChanged: (value) {
                        HapticFeedback.selectionClick();
                        controller.setPoliticalAffinityConsent(value);
                      },
                    ),
                  ],
                ),
              ),
              AnimatedSize(
                duration: AppMotion.resolve(context, AppMotion.medium),
                curve: AppMotion.editorialCurve,
                child: profile.politicalAffinityConsent
                    ? Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: _affinityOptions.map((label) {
                            return _ChipOption(
                              label: label,
                              selected: profile.politicalAffinityLabel == label,
                              onTap: () =>
                                  controller.selectPoliticalAffinity(label),
                            );
                          }).toList(),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
    }
  }

  int _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    var age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age -= 1;
    }
    return age;
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.all(AppSpacing.md),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: AppColors.ink.withValues(alpha: 0.1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: AppColors.ink.withValues(alpha: 0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.deepViolet, width: 1.5),
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.ink.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitGroup extends StatelessWidget {
  const _HabitGroup({
    required this.icon,
    required this.question,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final IconData icon;
  final String question;
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: AppColors.deepViolet),
            const SizedBox(width: 8),
            Text(
              question,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: options.map((option) {
            return _ChipOption(
              label: option,
              selected: selected == option,
              onTap: () => onSelect(option),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _BirthDateWheelPicker extends StatefulWidget {
  const _BirthDateWheelPicker({
    required this.selectedDate,
    required this.onChanged,
  });

  final DateTime? selectedDate;
  final ValueChanged<DateTime> onChanged;

  @override
  State<_BirthDateWheelPicker> createState() => _BirthDateWheelPickerState();
}

class _BirthDateWheelPickerState extends State<_BirthDateWheelPicker> {
  static const List<String> _months = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  late final int _minYear;
  late final int _maxYear;
  late int _day;
  late int _month;
  late int _year;

  late final FixedExtentScrollController _dayController;
  late final FixedExtentScrollController _monthController;
  late final FixedExtentScrollController _yearController;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _minYear = 1940;
    _maxYear = now.year - 13;
    final initial = widget.selectedDate ?? DateTime(now.year - 25, 6, 15);
    _year = initial.year.clamp(_minYear, _maxYear);
    _month = initial.month.clamp(1, 12);
    _day = initial.day.clamp(1, _daysInMonth(_year, _month));

    _dayController = FixedExtentScrollController(initialItem: _day - 1);
    _monthController = FixedExtentScrollController(initialItem: _month - 1);
    _yearController = FixedExtentScrollController(
      initialItem: _year - _minYear,
    );
  }

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

  void _emitDate() {
    final maxDay = _daysInMonth(_year, _month);
    final safeDay = _day.clamp(1, maxDay);
    if (safeDay != _day) {
      _day = safeDay;
      _dayController.jumpToItem(safeDay - 1);
    }
    widget.onChanged(DateTime(_year, _month, safeDay));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final yearCount = _maxYear - _minYear + 1;
    final dayCount = _daysInMonth(_year, _month);

    return Container(
      height: 196,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.08)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.lavender.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: ListWheelScrollView.useDelegate(
                  controller: _dayController,
                  itemExtent: 44,
                  perspective: 0.003,
                  physics: const FixedExtentScrollPhysics(),
                  onSelectedItemChanged: (index) {
                    setState(() => _day = index + 1);
                    _emitDate();
                  },
                  childDelegate: ListWheelChildBuilderDelegate(
                    childCount: dayCount,
                    builder: (_, index) {
                      final isSelected = index + 1 == _day;
                      return Center(
                        child: Text(
                          '${index + 1}'.padLeft(2, '0'),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: isSelected
                                ? AppColors.deepViolet
                                : AppColors.ink.withValues(alpha: 0.45),
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: ListWheelScrollView.useDelegate(
                  controller: _monthController,
                  itemExtent: 44,
                  perspective: 0.003,
                  physics: const FixedExtentScrollPhysics(),
                  onSelectedItemChanged: (index) {
                    setState(() => _month = index + 1);
                    _emitDate();
                  },
                  childDelegate: ListWheelChildBuilderDelegate(
                    childCount: _months.length,
                    builder: (_, index) {
                      final isSelected = index + 1 == _month;
                      return Center(
                        child: Text(
                          _months[index],
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: isSelected
                                ? AppColors.deepViolet
                                : AppColors.ink.withValues(alpha: 0.45),
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: ListWheelScrollView.useDelegate(
                  controller: _yearController,
                  itemExtent: 44,
                  perspective: 0.003,
                  physics: const FixedExtentScrollPhysics(),
                  onSelectedItemChanged: (index) {
                    setState(() => _year = _minYear + index);
                    _emitDate();
                  },
                  childDelegate: ListWheelChildBuilderDelegate(
                    childCount: yearCount,
                    builder: (_, index) {
                      final y = _minYear + index;
                      final isSelected = y == _year;
                      return Center(
                        child: Text(
                          '$y',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: isSelected
                                ? AppColors.deepViolet
                                : AppColors.ink.withValues(alpha: 0.45),
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepLayout extends StatefulWidget {
  const _StepLayout({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  State<_StepLayout> createState() => _StepLayoutState();
}

class _StepLayoutState extends State<_StepLayout>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _titleFade;
  late final Animation<double> _subtitleFade;
  late final Animation<double> _bodyFade;
  late final Animation<Offset> _bodySlide;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _titleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
    );
    _subtitleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.12, 0.72, curve: Curves.easeOut),
    );
    _bodyFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.24, 1.0, curve: Curves.easeOut),
    );
    _bodySlide = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.24, 1.0, curve: Curves.easeOutCubic),
          ),
        );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeTransition(
          opacity: _titleFade,
          child: Text(
            widget.title,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: AppColors.ink,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        FadeTransition(
          opacity: _subtitleFade,
          child: Text(
            widget.subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.ink.withValues(alpha: 0.72),
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FadeTransition(
          opacity: _bodyFade,
          child: SlideTransition(position: _bodySlide, child: widget.child),
        ),
      ],
    );
  }
}

class _SelectableOptionCard extends StatelessWidget {
  const _SelectableOptionCard({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.resolve(context, AppMotion.fast);

    return EditorialPressable(
      haptic: EditorialHaptic.selection,
      selected: selected,
      borderRadius: BorderRadius.circular(18),
      minSize: const Size(double.infinity, 54),
      onPressed: onTap,
      child: AnimatedScale(
        scale: selected ? 1.015 : 1.0,
        duration: duration,
        curve: AppMotion.editorialCurve,
        child: AnimatedContainer(
          duration: duration,
          curve: AppMotion.standardCurve,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 16,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.deepViolet : AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? AppColors.deepViolet
                  : AppColors.ink.withValues(alpha: 0.1),
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.deepViolet.withValues(alpha: 0.2),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: selected ? AppColors.white : AppColors.ink,
                ),
              ),
              AnimatedSwitcher(
                duration: duration,
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  key: ValueKey<bool>(selected),
                  selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                  size: 20,
                  color: selected
                      ? AppColors.white
                      : AppColors.ink.withValues(alpha: 0.3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChipOption extends StatelessWidget {
  const _ChipOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.resolve(context, AppMotion.fast);

    return EditorialPressable(
      haptic: EditorialHaptic.selection,
      selected: selected,
      borderRadius: BorderRadius.circular(999),
      minSize: const Size(48, 44),
      onPressed: onTap,
      child: AnimatedScale(
        scale: selected ? 1.03 : 1.0,
        duration: duration,
        curve: AppMotion.editorialCurve,
        child: AnimatedContainer(
          duration: duration,
          curve: AppMotion.standardCurve,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            color: selected ? AppColors.deepViolet : AppColors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? AppColors.deepViolet
                  : AppColors.ink.withValues(alpha: 0.12),
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.deepViolet.withValues(alpha: 0.18),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? AppColors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

(String, Color) _intentionVisual(ConnectionIntention intention) {
  switch (intention) {
    case ConnectionIntention.seriousRelationship:
      return ('💘', AppColors.passCoral);
    case ConnectionIntention.casual:
      return ('✨', AppColors.deepViolet);
    case ConnectionIntention.friendship:
      return ('🤝', AppColors.deepViolet);
    case ConnectionIntention.meetPeople:
      return ('👋', AppColors.lavender);
    case ConnectionIntention.notSureYet:
      return ('🤔', AppColors.ink);
  }
}
