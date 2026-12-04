import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/configuration/app_config_provider.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../shared/widgets/editorial_pressable.dart';
import '../../../authentication/data/auth_repository.dart';
import '../../../authentication/presentation/state/access_controller.dart';
import '../../../discovery/domain/entities/discovery_profile.dart';
import '../../../discovery/presentation/state/discovery_controller.dart';
import '../../../onboarding/presentation/state/onboarding_controller.dart';
import '../../../safety/presentation/widgets/legal_document_sheet.dart';
import 'profile_photo_grid.dart';

const List<String> _profileExerciseOptions = [
  'Todos los días',
  'A menudo',
  'A veces',
  'Nunca',
];

const List<String> _profileDrinkOptions = [
  'Socialmente',
  'En ocasiones especiales',
  'No tomo alcohol',
];

const List<String> _profileSmokeOptions = ['No fumo', 'Ocasionalmente', 'Fumo'];

const List<String> _profilePromptQuestions = [
  'Mi fin de semana ideal incluye...',
  'No son vacaciones si no...',
  'Un plan simple que siempre mejora la semana...',
  'Algo que valoro mucho en otra persona...',
];

const List<String> _profileInterestOptions = [
  'Lectura',
  'Economía',
  'Café',
  'Cine',
  'Debate',
  'Running',
  'Música en vivo',
  'Viajes',
  'Emprender',
  'Filosofía',
];

const List<String> _profileAffinityOptions = [
  'Liberal clásico',
  'Libertario',
  'Minarquista',
  'Capitalista de libre mercado',
  'Afín al ideario de la libertad',
];

class _SheetScaffold extends StatelessWidget {
  const _SheetScaffold({
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        decoration: const BoxDecoration(
          color: AppColors.warmPaper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.ink.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.ink.withValues(alpha: 0.68),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  EditorialPressable(
                    semanticLabel: 'Cerrar',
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
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Modal editor for bio, occupation, prompt, intention, habits, and interests.
class EditProfileSheet extends ConsumerStatefulWidget {
  const EditProfileSheet({super.key});

  @override
  ConsumerState<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<EditProfileSheet> {
  late final TextEditingController _bioController;
  late final TextEditingController _studyController;
  late final TextEditingController _promptController;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(onboardingControllerProvider).profile;
    _bioController = TextEditingController(text: profile.bio);
    _studyController = TextEditingController(
      text: profile.educationOrOccupation,
    );
    _promptController = TextEditingController(text: profile.promptAnswer);
  }

  @override
  void dispose() {
    _bioController.dispose();
    _studyController.dispose();
    _promptController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.warmPaper,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.ink.withValues(alpha: 0.1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.ink.withValues(alpha: 0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.deepViolet, width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = ref.watch(onboardingControllerProvider).profile;
    final controller = ref.read(onboardingControllerProvider.notifier);

    return _SheetScaffold(
      title: 'Editar perfil',
      subtitle: 'Actualizá cómo te presentás en la comunidad.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionLabel('Presentación'),
          const SizedBox(height: AppSpacing.xs),
          _EditGroupCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sobre mí',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _bioController,
                  maxLines: 3,
                  maxLength: 240,
                  onChanged: controller.updateBio,
                  decoration: _fieldDecoration('Contá algo breve sobre vos...'),
                ),
                const _EditDivider(),
                Text(
                  'Estudios o actividad',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _studyController,
                  onChanged: controller.updateEducationOrOccupation,
                  decoration: _fieldDecoration(
                    'Ej. Diseño gráfico / Economía UBA',
                  ),
                ),
                const _EditDivider(),
                Text(
                  'Pregunta destacada',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue:
                      _profilePromptQuestions.contains(profile.promptQuestion)
                      ? profile.promptQuestion
                      : _profilePromptQuestions.first,
                  isExpanded: true,
                  decoration: _fieldDecoration('Elegí una pregunta'),
                  items: _profilePromptQuestions
                      .map(
                        (q) => DropdownMenuItem<String>(
                          value: q,
                          child: Text(q, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) controller.updatePromptQuestion(value);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _promptController,
                  maxLength: 140,
                  onChanged: controller.updatePromptAnswer,
                  decoration: _fieldDecoration('Tu respuesta...'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _SectionLabel('¿Qué estás buscando?'),
          const SizedBox(height: AppSpacing.xs),
          _EditGroupCard(
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: ConnectionIntention.values.map((intention) {
                return _SelectChip(
                  label: intention.label,
                  selected: profile.intentions.contains(intention),
                  onTap: () => controller.toggleIntention(intention),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _SectionLabel('Hábitos'),
          const SizedBox(height: AppSpacing.xs),
          _EditGroupCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ejercicio',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: _profileExerciseOptions
                      .map(
                        (option) => _SelectChip(
                          label: option,
                          selected: profile.exerciseHabit == option,
                          onTap: () => controller.setExerciseHabit(option),
                        ),
                      )
                      .toList(),
                ),
                const _EditDivider(),
                Text(
                  'Bebida',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: _profileDrinkOptions
                      .map(
                        (option) => _SelectChip(
                          label: option,
                          selected: profile.drinkHabit == option,
                          onTap: () => controller.setDrinkHabit(option),
                        ),
                      )
                      .toList(),
                ),
                const _EditDivider(),
                Text(
                  'Tabaco',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: _profileSmokeOptions
                      .map(
                        (option) => _SelectChip(
                          label: option,
                          selected: profile.smokeHabit == option,
                          onTap: () => controller.setSmokeHabit(option),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _SectionLabel('Intereses'),
              Text(
                '${profile.interests.length}/6',
                style: AppTypography.mono(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepViolet,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          _EditGroupCard(
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: _profileInterestOptions
                  .map(
                    (interest) => _SelectChip(
                      label: interest,
                      selected: profile.interests.contains(interest),
                      onTap: () => controller.toggleInterest(interest),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (ref.watch(onboardingControllerProvider).saveError != null) ...[
            Text(
              ref.watch(onboardingControllerProvider).saveError!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: ref.watch(onboardingControllerProvider).isSaving
                  ? null
                  : () async {
                      final ok = await controller.saveProfileEdits();
                      if (ok && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.deepViolet,
                foregroundColor: AppColors.white,
                shape: const StadiumBorder(),
              ),
              child: ref.watch(onboardingControllerProvider).isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : Text(
                      'Guardar cambios',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditGroupCard extends StatelessWidget {
  const _EditGroupCard({required this.child});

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

class _EditDivider extends StatelessWidget {
  const _EditDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Divider(
        height: 1,
        thickness: 1,
        color: AppColors.ink.withValues(alpha: 0.08),
      ),
    );
  }
}

/// Modal 3x2 photo grid editor (keeps minimum 1 photo).
class EditPhotosSheet extends ConsumerWidget {
  const EditPhotosSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final hasSupabase = ref.watch(appConfigProvider).hasSupabaseConfig;

    return _SheetScaffold(
      title: 'Tus fotos',
      subtitle: hasSupabase
          ? 'Necesitás al menos 1 foto activa (máx. 6). Limpiamos metadatos EXIF/GPS automáticamente antes de guardar.'
          : 'Necesitás al menos 1 foto activa. Podés sumar hasta 6 slots (modo local).',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ProfilePhotoGrid(uploadImmediately: true),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.deepViolet,
                foregroundColor: AppColors.white,
                shape: const StadiumBorder(),
              ),
              child: Text(
                'Listo',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Privacy & visibility controls: pause profile, affinity consent, and distance.
class PrivacySettingsSheet extends ConsumerWidget {
  const PrivacySettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profile = ref.watch(onboardingControllerProvider).profile;
    final onboardingController = ref.read(
      onboardingControllerProvider.notifier,
    );
    final discoveryState = ref.watch(discoveryControllerProvider);
    final discoveryController = ref.read(discoveryControllerProvider.notifier);

    return _SheetScaffold(
      title: 'Privacidad y visibilidad',
      subtitle:
          'Controlás qué datos mostrás y cuándo aparecer en Descubrimiento.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SwitchCard(
            title: 'Mostrar mi perfil en Descubrimiento',
            subtitle:
                'Si lo desactivás, pausás tu visibilidad sin perder tus matches.',
            value: discoveryState.preferences.discoveryEnabled,
            onChanged: (enabled) async {
              discoveryController.applyPreferences(
                discoveryState.preferences.copyWith(discoveryEnabled: enabled),
              );
              await ref
                  .read(authRepositoryProvider)
                  ?.updateDiscoveryEnabled(enabled);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          _SwitchCard(
            title: 'Mostrar mi género en el perfil',
            subtitle: 'Podés ocultarlo cuando quieras.',
            value: profile.showGenderOnProfile,
            onChanged: (value) async {
              onboardingController.toggleShowGenderOnProfile(value);
              await onboardingController.saveProfileEdits();
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          _SwitchCard(
            title: 'Mostrar afinidad política (opcional)',
            subtitle:
                'Dato sensible: si lo desactivás, se borra de tu perfil visible.',
            value: profile.politicalAffinityConsent,
            onChanged: (value) async {
              onboardingController.setPoliticalAffinityConsent(value);
              await onboardingController.saveProfileEdits();
            },
          ),
          if (profile.politicalAffinityConsent) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: _profileAffinityOptions
                  .map(
                    (label) => _SelectChip(
                      label: label,
                      selected: profile.politicalAffinityLabel == label,
                      onTap: () async {
                        onboardingController.selectPoliticalAffinity(label);
                        await onboardingController.saveProfileEdits();
                      },
                    ),
                  )
                  .toList(),
            ),
          ],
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
          Slider(
            value: profile.distanceBand.index.toDouble(),
            min: 0,
            max: (DistanceBand.values.length - 1).toDouble(),
            divisions: DistanceBand.values.length - 1,
            activeColor: AppColors.deepViolet,
            onChanged: (value) {
              onboardingController.updateDistanceBand(
                DistanceBand.values[value.round()],
              );
            },
            onChangeEnd: (_) async {
              await onboardingController.saveProfileEdits();
            },
          ),
        ],
      ),
    );
  }
}

/// Account access, +18 status, sign out, and permanent account deletion.
class AccountAccessSheet extends ConsumerStatefulWidget {
  const AccountAccessSheet({super.key});

  @override
  ConsumerState<AccountAccessSheet> createState() => _AccountAccessSheetState();
}

class _AccountAccessSheetState extends ConsumerState<AccountAccessSheet> {
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final access = ref.watch(accessControllerProvider);
    final hasSupabase = ref.watch(appConfigProvider).hasSupabaseConfig;

    return _SheetScaffold(
      title: 'Datos de acceso',
      subtitle: hasSupabase
          ? 'Administrá tu sesión, estado +18 y eliminación definitiva de cuenta.'
          : 'Estado local de tu cuenta (modo vista previa sin servidor).',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _InfoCard(
            title: 'Sesión actual',
            body: hasSupabase
                ? (access.isAuthenticated
                      ? 'Sesión activa y protegida en LiberMatch.'
                      : 'Sin sesión activa.')
                : (access.isAuthenticated
                      ? 'Cuenta local activa (modo interfaz).'
                      : 'Modo revisión local sin login obligatorio.'),
          ),
          const SizedBox(height: AppSpacing.sm),
          _InfoCard(
            title: 'Verificación de edad (+18)',
            body: access.isAgeVerified18Plus
                ? 'Mayoría de edad confirmada.'
                : 'Pendiente de confirmación de fecha de nacimiento.',
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(
            onPressed: _isDeleting
                ? null
                : () async {
                    final router = GoRouter.maybeOf(context);
                    final messenger = ScaffoldMessenger.maybeOf(context);
                    Navigator.of(context).pop();
                    await ref.read(accessControllerProvider.notifier).signOut();
                    router?.goNamed(AppRoutes.welcomeName);
                    messenger?.showSnackBar(
                      const SnackBar(content: Text('Sesión cerrada.')),
                    );
                  },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              shape: const StadiumBorder(),
            ),
            child: const Text('Cerrar sesión'),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            key: const Key('account_delete_button'),
            onPressed: _isDeleting ? null : () => _confirmDeleteAccount(),
            style: TextButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              foregroundColor: AppColors.passCoral,
            ),
            child: _isDeleting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppColors.passCoral,
                    ),
                  )
                : Text(
                    hasSupabase
                        ? 'Eliminar mi cuenta y datos'
                        : 'Eliminar cuenta y datos locales',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.passCoral,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount() async {
    final hasSupabase = ref.read(appConfigProvider).hasSupabaseConfig;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Eliminar cuenta definitivamente?'),
        content: Text(
          hasSupabase
              ? 'Se borrarán de forma permanente tu cuenta, perfil, afinidad política, fotos privadas, matches y mensajes. Esta acción no se puede deshacer.'
              : 'Esta acción borrará tu perfil local y tus preferencias de prueba.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('account_confirm_delete_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.passCoral,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _isDeleting = true);

    try {
      await ref.read(accessControllerProvider.notifier).deleteAccount();
      ref.read(onboardingControllerProvider.notifier).reset();
      if (!mounted) return;
      final router = GoRouter.maybeOf(context);
      final messenger = ScaffoldMessenger.maybeOf(context);
      Navigator.of(context).pop();
      router?.goNamed(AppRoutes.welcomeName);
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            hasSupabase
                ? 'Tu cuenta y tus datos fueron eliminados.'
                : 'Datos locales eliminados.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text(
            'No pudimos eliminar la cuenta. Revisá tu conexión e intentá nuevamente.',
          ),
        ),
      );
    }
  }
}

/// Community safety guidelines, legal documents, and report/block guidance.
class SecurityCenterSheet extends StatelessWidget {
  const SecurityCenterSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return _SheetScaffold(
      title: 'Seguridad y normas',
      subtitle: 'Cuidamos el respeto y el consentimiento en toda la comunidad.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _InfoCard(
            title: 'Bloqueos y reportes',
            body:
                'Podés bloquear o reportar desde cualquier perfil o conversación activa en todo momento.',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _InfoCard(
            title: 'Consejos de cuidado',
            body:
                'No compartas teléfono, dirección exacta ni datos financieros antes de sentir confianza.',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _InfoCard(
            title: 'Ubicación aproximada y fotos sin EXIF',
            body:
                'Mostramos zonas generales y bandas de distancia; nunca tu ubicación exacta, y eliminamos metadatos GPS de tus fotos.',
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            key: const Key('security_open_csae_standards'),
            onPressed: () => LegalDocumentSheet.show(
              context,
              LegalDocumentType.childSafetyStandards,
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              shape: const StadiumBorder(),
            ),
            child: const Text('Estándares de seguridad (+18 y CSAE)'),
          ),
          const SizedBox(height: AppSpacing.xs),
          OutlinedButton(
            key: const Key('security_open_privacy_policy'),
            onPressed: () => LegalDocumentSheet.show(
              context,
              LegalDocumentType.privacyPolicy,
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              shape: const StadiumBorder(),
            ),
            child: const Text('Política de privacidad (Ley 25.326)'),
          ),
          const SizedBox(height: AppSpacing.xs),
          OutlinedButton(
            key: const Key('security_open_terms'),
            onPressed: () =>
                LegalDocumentSheet.show(context, LegalDocumentType.termsOfUse),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              shape: const StadiumBorder(),
            ),
            child: const Text('Términos de uso'),
          ),
        ],
      ),
    );
  }
}

/// App settings (gear icon in Mi espacio): houses Privacy, Safety, Support,
/// Tester Mode (non-production), app version, Sign Out, and Delete Account.
class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isProduction = ref.watch(appConfigProvider).isProduction;
    final hairline = AppColors.ink.withValues(alpha: 0.08);

    return _SheetScaffold(
      title: 'Ajustes',
      subtitle: 'Privacidad, seguridad, ayuda y control de tu cuenta.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.ink.withValues(alpha: 0.06)),
            ),
            child: Column(
              children: [
                _SettingsNavRow(
                  icon: Icons.visibility_outlined,
                  label: 'Privacidad y visibilidad',
                  onTap: () =>
                      _openNested(context, const PrivacySettingsSheet()),
                ),
                Divider(height: 1, indent: 52, color: hairline),
                _SettingsNavRow(
                  icon: Icons.shield_outlined,
                  label: 'Seguridad y normas',
                  onTap: () =>
                      _openNested(context, const SecurityCenterSheet()),
                ),
                Divider(height: 1, indent: 52, color: hairline),
                _SettingsNavRow(
                  icon: Icons.help_outline_rounded,
                  label: 'Preguntas frecuentes y ayuda',
                  onTap: () => _openNested(context, const SupportCenterSheet()),
                ),
              ],
            ),
          ),
          if (!isProduction) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.deepViolet.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Modo prueba',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Reiniciá y abrí el Onboarding completo cuando quieras para probar el flujo de registro.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.ink.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      key: const Key('settings_test_onboarding_button'),
                      onPressed: () {
                        ref.read(onboardingControllerProvider.notifier).reset();
                        Navigator.of(context).pop();
                        context.go(AppRoutes.onboarding);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.deepViolet,
                        foregroundColor: AppColors.white,
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Probar Onboarding'),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          Divider(height: 1, thickness: 1, color: hairline),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            key: const Key('settings_sign_out_button'),
            onPressed: () => _confirmSignOut(context, ref),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              shape: const StadiumBorder(),
              side: BorderSide(color: AppColors.ink.withValues(alpha: 0.18)),
            ),
            child: Text(
              'Cerrar sesión',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextButton(
            key: const Key('settings_delete_account_button'),
            style: TextButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              foregroundColor: AppColors.passCoral,
            ),
            onPressed: () => _confirmDeleteAccount(context, ref),
            child: Text(
              'Eliminar cuenta definitivamente',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.passCoral,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: Text(
              'LiberMatch · Versión 0.1.0 (build 1)',
              style: AppTypography.mono(
                fontSize: 12,
                color: AppColors.ink.withValues(alpha: 0.48),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openNested(BuildContext context, Widget sheet) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => sheet,
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text(
          'Vas a salir de tu cuenta en este dispositivo. Tu perfil, tus fotos y tus conversaciones se mantienen guardados para cuando vuelvas a ingresar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.deepViolet,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final router = GoRouter.maybeOf(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.of(context).pop();
    await ref.read(accessControllerProvider.notifier).signOut();
    router?.goNamed(AppRoutes.welcomeName);
    messenger?.showSnackBar(const SnackBar(content: Text('Sesión cerrada.')));
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final hasSupabase = ref.read(appConfigProvider).hasSupabaseConfig;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Eliminar cuenta definitivamente?'),
        content: Text(
          hasSupabase
              ? 'Esta acción es permanente y no se puede deshacer.\n\n'
                    '• Se eliminarán tu cuenta, perfil y afinidad política.\n'
                    '• Se borrarán tus fotos privadas, matches y mensajes.\n'
                    '• Si solo querés salir sin perder tus datos, usá "Cerrar sesión".'
              : 'Esta acción borrará tu perfil local y tus preferencias de prueba.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.passCoral,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Eliminar definitivamente'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(accessControllerProvider.notifier).deleteAccount();
      ref.read(onboardingControllerProvider.notifier).reset();
      if (!context.mounted) return;
      final router = GoRouter.maybeOf(context);
      final messenger = ScaffoldMessenger.maybeOf(context);
      Navigator.of(context).pop();
      router?.goNamed(AppRoutes.welcomeName);
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            hasSupabase
                ? 'Tu cuenta y tus datos fueron eliminados.'
                : 'Datos locales eliminados.',
          ),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text(
            'No pudimos eliminar la cuenta. Revisá tu conexión e intentá nuevamente.',
          ),
        ),
      );
    }
  }
}

class _SettingsNavRow extends StatelessWidget {
  const _SettingsNavRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return EditorialPressable(
      haptic: EditorialHaptic.selection,
      minSize: const Size(double.infinity, 54),
      onPressed: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 12,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.deepViolet),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.ink.withValues(alpha: 0.45),
            ),
          ],
        ),
      ),
    );
  }
}

/// Editorial in-app FAQ and support guidance (`docs/MI_ESPACIO_IA.md` §2.F).
class SupportCenterSheet extends StatelessWidget {
  const SupportCenterSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SheetScaffold(
      title: 'Preguntas frecuentes y ayuda',
      subtitle: 'Respuestas claras sobre privacidad, +18, fotos y conexiones.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _InfoCard(
            title: '¿Quién puede ver mis fotos?',
            body:
                'Solo personas mayores de 18 años con perfil activo en Descubrir o con quienes tengas un match mutuo. Las fotos nuevas pasan por revisión y se entregan con enlaces temporales.',
          ),
          SizedBox(height: AppSpacing.sm),
          _InfoCard(
            title: '¿Se comparte mi ubicación exacta?',
            body:
                'No. Mostramos únicamente tu ciudad o zona general y una banda amplia de distancia. Además limpiamos metadatos GPS/EXIF de tus fotos al subirlas.',
          ),
          SizedBox(height: AppSpacing.sm),
          _InfoCard(
            title: '¿Cómo bloqueo o reporto a alguien?',
            body:
                'Desde el menú de seguridad en cualquier perfil o conversación podés bloquear de inmediato o enviar un reporte.',
          ),
          SizedBox(height: AppSpacing.sm),
          _InfoCard(
            title: '¿Cómo elimino mi cuenta?',
            body:
                'En Mi espacio → Datos de acceso (o al pie de Mi espacio) podés cerrar sesión o eliminar tu cuenta y datos de forma permanente.',
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: AppColors.ink,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SelectChip extends StatelessWidget {
  const _SelectChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EditorialPressable(
      haptic: EditorialHaptic.selection,
      selected: selected,
      borderRadius: BorderRadius.circular(999),
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.deepViolet : AppColors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? AppColors.deepViolet
                : AppColors.ink.withValues(alpha: 0.14),
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: selected ? AppColors.white : AppColors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SwitchCard extends StatelessWidget {
  const _SwitchCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                    color: AppColors.ink.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Switch(
            value: value,
            activeThumbColor: AppColors.deepViolet,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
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
