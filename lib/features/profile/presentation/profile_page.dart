import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/widgets/editorial_pressable.dart';
import '../../discovery/presentation/state/discovery_controller.dart';
import '../../discovery/presentation/widgets/discovery_preferences_sheet.dart';
import '../../onboarding/domain/entities/onboarding_profile.dart';
import '../../onboarding/presentation/state/onboarding_controller.dart';
import 'widgets/profile_edit_sheets.dart';
import 'widgets/profile_preview_sheet.dart';

/// My Space destination (MSP-01).
///
/// Information architecture approved in `docs/MI_ESPACIO_IA.md`:
/// one identity header, one preview CTA, four numbered sections, and Settings
/// reachable only through the gear icon. This screen does not own the bottom
/// navigation: [AppShell] provides it.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key, this.onSectionSelected});

  /// Called with the selected section label when provided (e.g. in tests).
  final ValueChanged<String>? onSectionSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(onboardingControllerProvider).profile;
    final isComplete = _isProfileComplete(profile);

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          children: [
            _buildTopBar(context, ref),
            const SizedBox(height: AppSpacing.lg),
            _buildIdentity(context, profile, isComplete: isComplete),
            const SizedBox(height: AppSpacing.lg),
            _buildPreviewAction(context, ref),
            const SizedBox(height: AppSpacing.xl),
            _buildSections(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'MI ESPACIO',
            style: AppTypography.mono(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.6,
              color: AppColors.ink.withValues(alpha: 0.55),
            ),
          ),
        ),
        EditorialPressable(
          key: const Key('profile_settings'),
          semanticLabel: 'Ajustes',
          haptic: EditorialHaptic.selection,
          borderRadius: BorderRadius.circular(999),
          minSize: const Size(48, 48),
          onPressed: () => _handleAction(context, ref, 'Ajustes'),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink.withValues(alpha: 0.08)),
            ),
            child: const Icon(
              Icons.settings_outlined,
              size: 20,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIdentity(
    BuildContext context,
    OnboardingProfile profile, {
    required bool isComplete,
  }) {
    final theme = Theme.of(context);
    final hasName = profile.name.trim().length >= 2;
    final age = _calculateAge(profile.birthDate);
    final name = hasName ? profile.name.trim() : 'Tu perfil';
    final subtitle = hasName
        ? profile.city.trim()
        : 'Sumá tu nombre y una foto para empezar';
    final statusLabel = isComplete ? 'Perfil completo' : 'Faltan datos';
    final statusColor = isComplete
        ? AppColors.deepViolet
        : AppColors.ink.withValues(alpha: 0.42);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          container: true,
          image: true,
          label: hasName ? 'Retrato de perfil de $name' : 'Retrato de perfil',
          child: Container(
            width: 92,
            height: 116,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.ink.withValues(alpha: 0.08)),
            ),
            clipBehavior: Clip.antiAlias,
            child: _buildPrimaryPortrait(profile),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                age != null ? '$name, $age' : name,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.ink.withValues(alpha: 0.66),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _StatusPill(label: statusLabel, color: statusColor),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewAction(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return EditorialPressable(
      key: const Key('profile_preview'),
      semanticLabel: 'Ver cómo me ven',
      haptic: EditorialHaptic.medium,
      borderRadius: BorderRadius.circular(999),
      minSize: const Size(double.infinity, 48),
      onPressed: () => _handleAction(context, ref, 'Vista previa del perfil'),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.deepViolet,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Ver cómo me ven',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 16,
              color: AppColors.white,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSections(BuildContext context, WidgetRef ref) {
    final sections = <_SpaceEntry>[
      _SpaceEntry(
        number: '01',
        title: 'Perfil',
        subtitle: 'Editar información y fotografías',
        keyName: 'perfil',
        onTap: () => _handleAction(context, ref, 'Perfil'),
      ),
      _SpaceEntry(
        number: '02',
        title: 'Descubrimiento',
        subtitle: 'Preferencias y disponibilidad',
        keyName: 'descubrimiento',
        onTap: () => _handleAction(context, ref, 'Descubrimiento'),
      ),
      _SpaceEntry(
        number: '03',
        title: 'Privacidad y seguridad',
        subtitle: 'Consentimientos y protección',
        keyName: 'privacidad',
        onTap: () => _handleAction(context, ref, 'Privacidad y seguridad'),
      ),
      _SpaceEntry(
        number: '04',
        title: 'Cuenta y sesión',
        subtitle: 'Acceso y administración de cuenta',
        keyName: 'cuenta',
        onTap: () => _handleAction(context, ref, 'Cuenta y sesión'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < sections.length; i++) ...[
          _buildRow(context, sections[i]),
          if (i < sections.length - 1)
            Divider(
              height: 1,
              thickness: 1,
              color: AppColors.ink.withValues(alpha: 0.08),
            ),
        ],
      ],
    );
  }

  Widget _buildRow(BuildContext context, _SpaceEntry entry) {
    final theme = Theme.of(context);

    return EditorialPressable(
      key: Key('profile_row_${entry.keyName}'),
      semanticLabel: '${entry.title}. ${entry.subtitle}',
      haptic: EditorialHaptic.selection,
      borderRadius: BorderRadius.circular(12),
      minSize: const Size(double.infinity, 64),
      onPressed: entry.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 34,
              child: Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  entry.number,
                  style: AppTypography.mono(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink.withValues(alpha: 0.42),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    entry.subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 13.5,
                      color: AppColors.ink.withValues(alpha: 0.62),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: AppColors.ink.withValues(alpha: 0.35),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrimaryPortrait(OnboardingProfile profile) {
    const fallback = CustomPaint(
      painter: _PortraitPainter(
        start: AppColors.terracotta,
        end: AppColors.lavender,
        figure: AppColors.deepViolet,
      ),
    );

    if (profile.photoSlots.isEmpty) return fallback;
    final primary = profile.photoSlots.first;
    if (primary.bytes != null && primary.bytes!.isNotEmpty) {
      return Image.memory(
        primary.bytes!,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    if (primary.signedUrl != null && primary.signedUrl!.isNotEmpty) {
      return Image.network(
        primary.signedUrl!,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return fallback;
  }

  void _handleAction(BuildContext context, WidgetRef ref, String label) {
    final onSectionSelected = this.onSectionSelected;
    if (onSectionSelected != null) {
      onSectionSelected(label);
      return;
    }

    switch (label) {
      case 'Vista previa del perfil':
        final profile = ref.read(onboardingControllerProvider).profile;
        _openSheet(context, ProfilePreviewSheet(profile: profile));
      case 'Perfil':
        _openSheet(context, const EditProfileSheet());
      case 'Descubrimiento':
        final discoveryState = ref.read(discoveryControllerProvider);
        final discoveryController = ref.read(
          discoveryControllerProvider.notifier,
        );
        _openSheet(
          context,
          DiscoveryPreferencesSheet(
            initialPreferences: discoveryState.preferences,
            onApply: discoveryController.applyPreferences,
            onReset: discoveryController.resetPreferences,
          ),
        );
      case 'Privacidad y seguridad':
        _openSheet(context, const PrivacySettingsSheet());
      case 'Cuenta y sesión':
        _openSheet(context, const AccountAccessSheet());
      case 'Ajustes':
        _openSheet(context, const SettingsSheet());
    }
  }

  void _openSheet(BuildContext context, Widget child) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => child,
    );
  }

  /// Completeness mirrors the mandatory onboarding steps.
  ///
  /// Final criteria and defaults are still pending D-17 in
  /// `docs/MI_ESPACIO_IA.md`; this only reflects data the app already requires.
  /// Availability in Discovery is a separate server state and is not merged
  /// into this label.
  bool _isProfileComplete(OnboardingProfile profile) {
    return profile.name.trim().length >= 2 &&
        profile.birthDate != null &&
        profile.gender != null &&
        profile.lookingFor.isNotEmpty &&
        profile.intentions.isNotEmpty &&
        profile.photoSlots.isNotEmpty &&
        profile.city.trim().length >= 2;
  }

  int? _calculateAge(DateTime? birthDate) {
    if (birthDate == null) return null;
    final now = DateTime.now();
    var age = now.year - birthDate.year;
    final hadBirthday =
        now.month > birthDate.month ||
        (now.month == birthDate.month && now.day >= birthDate.day);
    if (!hadBirthday) age--;
    return age;
  }
}

class _SpaceEntry {
  const _SpaceEntry({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.keyName,
    required this.onTap,
  });

  final String number;
  final String title;
  final String subtitle;
  final String keyName;
  final VoidCallback onTap;
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Abstract editorial portrait used until profile photos are available.
class _PortraitPainter extends CustomPainter {
  const _PortraitPainter({
    required this.start,
    required this.end,
    required this.figure,
  });

  final Color start;
  final Color end;
  final Color figure;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final background = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [start, end],
      ).createShader(rect);
    canvas.drawRect(rect, background);

    final figurePaint = Paint()..color = figure.withValues(alpha: 0.86);
    canvas.drawCircle(
      Offset(size.width * 0.54, size.height * 0.36),
      size.width * 0.2,
      figurePaint,
    );

    final shoulders = Path()
      ..moveTo(size.width * 0.12, size.height)
      ..cubicTo(
        size.width * 0.12,
        size.height * 0.7,
        size.width * 0.32,
        size.height * 0.58,
        size.width * 0.54,
        size.height * 0.58,
      )
      ..cubicTo(
        size.width * 0.78,
        size.height * 0.58,
        size.width * 0.88,
        size.height * 0.7,
        size.width * 0.88,
        size.height,
      )
      ..close();
    canvas.drawPath(shoulders, figurePaint);

    final highlight = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.6),
        radius: 0.9,
        colors: [
          Colors.white.withValues(alpha: 0.35),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, highlight);
  }

  @override
  bool shouldRepaint(covariant _PortraitPainter oldDelegate) {
    return oldDelegate.start != start ||
        oldDelegate.end != end ||
        oldDelegate.figure != figure;
  }
}
