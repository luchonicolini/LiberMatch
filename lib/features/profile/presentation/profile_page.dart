import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/router/app_routes.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/widgets/editorial_entrance.dart';
import '../../../shared/widgets/editorial_network_image.dart';
import '../../../shared/widgets/editorial_pressable.dart';
import '../../discovery/presentation/state/discovery_controller.dart';
import '../../discovery/presentation/widgets/discovery_preferences_sheet.dart';
import '../../onboarding/domain/entities/onboarding_profile.dart';
import '../../onboarding/presentation/state/onboarding_controller.dart';
import '../domain/profile_completion.dart';
import 'edit_profile_page.dart';
import 'widgets/identity_preferences_sheet.dart';
import 'widgets/identity_verification_sheet.dart';
import 'widgets/profile_edit_sheets.dart';
import 'widgets/profile_preview_sheet.dart';

/// My Space destination (MSP-01) from `docs/UX_ONBOARDING_PROFILE.md`.
///
/// This screen is the body of the existing `/profile` branch. It does not own
/// the bottom navigation: [AppShell] provides it.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key, this.onSectionSelected});

  /// Called with the selected section label when provided (e.g. in tests).
  final ValueChanged<String>? onSectionSelected;

  static List<_SpaceSection> _buildSections({String? email}) => <_SpaceSection>[
    _SpaceSection(
      title: 'Mi cuenta',
      items: [
        if (email != null && email.isNotEmpty)
          _SpaceItem('Email', icon: Icons.mail_outline_rounded, meta: email),
        const _SpaceItem('Editar perfil', icon: Icons.edit_outlined),
        const _SpaceItem('Ver mi perfil', icon: Icons.person_outline_rounded),
        const _SpaceItem(
          'Verificar mi perfil',
          icon: Icons.verified_user_outlined,
        ),
      ],
    ),
    const _SpaceSection(
      title: 'Preferencias',
      items: [
        _SpaceItem('Identidad y preferencias', icon: Icons.badge_outlined),
        _SpaceItem('Quién quiero conocer', icon: Icons.tune_rounded),
      ],
    ),
    const _SpaceSection(
      title: 'Soporte',
      items: [
        _SpaceItem(
          'Preguntas frecuentes y ayuda',
          icon: Icons.help_outline_rounded,
        ),
      ],
    ),
  ];

  String? _currentUserEmail() {
    try {
      return Supabase.instance.client.auth.currentUser?.email;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(onboardingControllerProvider).profile;
    final discoveryEnabled = ref.watch(
      discoveryControllerProvider.select((s) => s.preferences.discoveryEnabled),
    );
    final sections = _buildSections(email: _currentUserEmail());

    final completion = ProfileCompletion.evaluate(profile);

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
            EditorialEntrance(index: 0, child: _buildHeader(context, ref)),
            const SizedBox(height: AppSpacing.md),
            EditorialEntrance(
              index: 1,
              child: _buildIdentityCard(
                context,
                ref,
                profile,
                discoveryEnabled,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            EditorialEntrance(
              index: 2,
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: _buildCompletionBlock(context, ref, completion),
              ),
            ),
            for (var i = 0; i < sections.length; i++)
              EditorialEntrance(
                index: 3 + i,
                child: _buildSection(context, ref, sections[i]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Mi espacio',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: AppColors.ink,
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

  Widget _buildIdentityCard(
    BuildContext context,
    WidgetRef ref,
    OnboardingProfile profile,
    bool discoveryEnabled,
  ) {
    final theme = Theme.of(context);
    final hasCustomName = profile.name.trim().isNotEmpty;
    final displayName = hasCustomName ? profile.name.trim() : 'Valentina';
    final displayAge = _calculateAge(profile.birthDate) ?? 29;
    final displayCity = hasCustomName && profile.city.trim().isNotEmpty
        ? profile.city
        : 'Palermo, CABA';
    final statusLabel = !discoveryEnabled
        ? 'Perfil pausado'
        : 'Perfil completo';
    final statusColor = !discoveryEnabled
        ? AppColors.passCoral
        : AppColors.deepViolet;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Semantics(
                container: true,
                image: true,
                label: 'Retrato de perfil de $displayName',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    width: 84,
                    height: 102,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.ink.withValues(alpha: 0.08),
                      ),
                    ),
                    child: _buildPrimaryPortrait(profile),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$displayName, $displayAge',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      displayCity,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.ink.withValues(alpha: 0.65),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warmPaper,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.ink.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              statusLabel,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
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
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    if (primary.signedUrl != null && primary.signedUrl!.isNotEmpty) {
      return EditorialNetworkImage(
        url: primary.signedUrl!,
        placeholder: fallback,
        errorWidget: fallback,
      );
    }
    return fallback;
  }

  Widget _buildCompletionBlock(
    BuildContext context,
    WidgetRef ref,
    ProfileCompletion completion,
  ) {
    final theme = Theme.of(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    if (completion.isComplete) {
      return Container(
        key: const Key('profile_completion_quiet'),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.white,
              AppColors.lavender.withValues(alpha: 0.24),
            ],
          ),
          border: Border.all(
            color: AppColors.deepViolet.withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepViolet.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const Key('profile_preview'),
            onTap: () => _handleAction(context, ref, 'Vista previa del perfil'),
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  SizedBox(
                    width: 54,
                    height: 54,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.0, end: 1.0),
                      duration: disableAnimations
                          ? Duration.zero
                          : const Duration(milliseconds: 650),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: value,
                              strokeWidth: 4.5,
                              strokeCap: StrokeCap.round,
                              backgroundColor: AppColors.lavender.withValues(
                                alpha: 0.28,
                              ),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.deepViolet,
                              ),
                            ),
                            const Center(
                              child: Icon(
                                Icons.check_rounded,
                                size: 22,
                                color: AppColors.deepViolet,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.deepViolet,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '100% COMPLETO',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tu perfil está listo para destacar',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tocá para ver cómo te ven en Descubrir.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.ink.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: AppColors.deepViolet,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final progress = completion.totalCount > 0
        ? (completion.completedCount / completion.totalCount).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      key: const Key('profile_completion_card'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.deepViolet.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: disableAnimations
                      ? Duration.zero
                      : const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedValue, _) {
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: animatedValue,
                          strokeWidth: 5,
                          strokeCap: StrokeCap.round,
                          backgroundColor: AppColors.lavender.withValues(
                            alpha: 0.25,
                          ),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.deepViolet,
                          ),
                        ),
                        Center(
                          child: Text(
                            '${completion.percent}%',
                            style: AppTypography.mono(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepViolet,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lavender.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'ESTADO DEL PERFIL',
                        style: AppTypography.mono(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.deepViolet,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Completá tu perfil',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${completion.completedCount} de ${completion.totalCount} pasos listos',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.ink.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            completion.missingHint ??
                'Un perfil completo genera más confianza en la comunidad.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.ink.withValues(alpha: 0.74),
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            key: const Key('profile_complete_button'),
            onPressed: () {
              final target =
                  completion.nextTarget == ProfileCompletionTarget.photos
                  ? 'Fotos'
                  : 'Editar perfil';
              _handleAction(context, ref, target);
            },
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: const Text('Completar perfil'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.deepViolet,
              foregroundColor: AppColors.white,
              minimumSize: const Size.fromHeight(44),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    WidgetRef ref,
    _SpaceSection section,
  ) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.sm,
            left: 4,
          ),
          child: Text(
            section.title,
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.ink.withValues(alpha: 0.68),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.ink.withValues(alpha: 0.06)),
          ),
          child: Column(
            children: [
              for (var i = 0; i < section.items.length; i++) ...[
                _buildRow(context, ref, section.items[i]),
                if (i < section.items.length - 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.ink.withValues(alpha: 0.07),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, WidgetRef ref, _SpaceItem item) {
    final theme = Theme.of(context);
    final isEmailRow = item.label == 'Email' && item.meta != null;

    final rowContent = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.warmPaper,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.icon, size: 19, color: AppColors.deepViolet),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (isEmailRow)
            Expanded(
              child: Text(
                item.meta!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.ink.withValues(alpha: 0.78),
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else ...[
            Expanded(
              child: Text(
                item.label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
            if (item.meta != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.lavender.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.meta!,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.deepViolet,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.ink.withValues(alpha: 0.45),
            ),
          ],
        ],
      ),
    );

    if (isEmailRow) {
      return SizedBox(
        key: Key('profile_row_${item.label}'),
        width: double.infinity,
        child: rowContent,
      );
    }

    return EditorialPressable(
      key: Key('profile_row_${item.label}'),
      haptic: EditorialHaptic.selection,
      borderRadius: BorderRadius.circular(16),
      minSize: const Size(double.infinity, 54),
      onPressed: () => _handleAction(context, ref, item.label),
      child: rowContent,
    );
  }

  void _handleAction(BuildContext context, WidgetRef ref, String label) {
    final onSectionSelected = this.onSectionSelected;
    if (onSectionSelected != null) {
      onSectionSelected(label);
      return;
    }

    switch (label) {
      case 'Ver mi perfil':
      case 'Vista previa del perfil':
        final profile = ref.read(onboardingControllerProvider).profile;
        _openSheet(context, ProfilePreviewSheet(profile: profile));
      case 'Verificar mi perfil':
        _openSheet(context, const IdentityVerificationSheet());
      case 'Editar perfil':
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const EditProfilePage()),
        );
      case 'Fotos':
        _openSheet(context, const EditPhotosSheet());
      case 'Identidad y preferencias':
        _openSheet(context, const IdentityPreferencesSheet());
      case 'Quién quiero conocer':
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
      case 'Datos de acceso':
        _openSheet(context, const AccountAccessSheet());
      case 'Preguntas frecuentes y ayuda':
        _openSheet(context, const SupportCenterSheet());
      case 'Ajustes':
        context.push(AppRoutes.settings);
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

class _SpaceSection {
  const _SpaceSection({required this.title, required this.items});

  final String title;
  final List<_SpaceItem> items;
}

class _SpaceItem {
  const _SpaceItem(this.label, {required this.icon, this.meta});

  final String label;
  final IconData icon;
  final String? meta;
}

/// Abstract editorial portrait used until profile photos are implemented.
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
