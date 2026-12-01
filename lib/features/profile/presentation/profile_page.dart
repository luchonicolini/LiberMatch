import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/editorial_pressable.dart';

/// My Space destination (MSP-01) from `docs/UX_ONBOARDING_PROFILE.md`.
///
/// This screen is the body of the existing `/profile` branch. It does not own
/// the bottom navigation: [AppShell] provides it.
///
/// Profile data is placeholder until the profile domain model and backend are
/// defined. Destinations that are not specified yet are reported through
/// [onSectionSelected] or a "pending" message instead of navigating to
/// invented screens.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, this.onSectionSelected});

  /// Called with the selected section label.
  ///
  /// When null, the screen reports that the destination is pending.
  final ValueChanged<String>? onSectionSelected;

  static const _sections = <_SpaceSection>[
    _SpaceSection(
      title: 'Tu perfil',
      items: [
        _SpaceItem('Ver mi perfil', icon: Icons.person_outline_rounded),
        _SpaceItem('Editar perfil', icon: Icons.edit_outlined),
        _SpaceItem('Fotos', icon: Icons.photo_library_outlined, meta: '4'),
      ],
    ),
    _SpaceSection(
      title: 'Preferencias',
      items: [
        _SpaceItem('Quién quiero conocer', icon: Icons.tune_rounded),
        _SpaceItem('Privacidad y visibilidad', icon: Icons.visibility_outlined),
      ],
    ),
    _SpaceSection(
      title: 'Cuenta',
      items: [
        _SpaceItem('Datos de acceso', icon: Icons.key_outlined),
        _SpaceItem('Seguridad', icon: Icons.shield_outlined),
        _SpaceItem('Ajustes', icon: Icons.settings_outlined),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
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
            _buildHeader(context),
            const SizedBox(height: AppSpacing.md),
            _buildIdentityCard(context),
            for (final section in _sections) _buildSection(context, section),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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
          onPressed: () => _handleAction(context, 'Ajustes'),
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

  Widget _buildIdentityCard(BuildContext context) {
    final theme = Theme.of(context);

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
                label: 'Retrato de perfil de Valentina',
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
                    child: const CustomPaint(
                      painter: _PortraitPainter(
                        start: AppColors.terracotta,
                        end: AppColors.lavender,
                        figure: AppColors.deepViolet,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Valentina, 29',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Palermo, CABA',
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
                            decoration: const BoxDecoration(
                              color: AppColors.deepViolet,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Perfil completo',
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
          const SizedBox(height: AppSpacing.md),
          EditorialPressable(
            key: const Key('profile_preview'),
            haptic: EditorialHaptic.medium,
            borderRadius: BorderRadius.circular(999),
            minSize: const Size(double.infinity, 48),
            onPressed: () => _handleAction(context, 'Vista previa del perfil'),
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
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, _SpaceSection section) {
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
                _buildRow(context, section.items[i]),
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

  Widget _buildRow(BuildContext context, _SpaceItem item) {
    final theme = Theme.of(context);

    return EditorialPressable(
      key: Key('profile_row_${item.label}'),
      haptic: EditorialHaptic.selection,
      borderRadius: BorderRadius.circular(16),
      minSize: const Size(double.infinity, 54),
      onPressed: () => _handleAction(context, item.label),
      child: Padding(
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
        ),
      ),
    );
  }

  void _handleAction(BuildContext context, String label) {
    final onSectionSelected = this.onSectionSelected;
    if (onSectionSelected != null) {
      onSectionSelected(label);
      return;
    }

    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text('$label: pantalla pendiente de definición.')),
    );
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
