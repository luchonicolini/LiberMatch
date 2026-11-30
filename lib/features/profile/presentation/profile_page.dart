import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';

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
      title: 'TU PERFIL',
      items: [
        _SpaceItem('Ver mi perfil'),
        _SpaceItem('Editar perfil'),
        _SpaceItem('Fotos', meta: '4'),
      ],
    ),
    _SpaceSection(
      title: 'PREFERENCIAS',
      items: [
        _SpaceItem('Quién quiero conocer'),
        _SpaceItem('Privacidad y visibilidad'),
      ],
    ),
    _SpaceSection(
      title: 'CUENTA',
      items: [
        _SpaceItem('Datos de acceso'),
        _SpaceItem('Seguridad'),
        _SpaceItem('Ajustes'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          10,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        children: [
          _buildHeader(context),
          const SizedBox(height: 26),
          _buildIdentity(context),
          const SizedBox(height: 18),
          OutlinedButton(
            key: const Key('profile_preview'),
            onPressed: () => _handleAction(context, 'Vista previa del perfil'),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.onSurface,
              side: BorderSide(color: colors.onSurface.withValues(alpha: 0.55)),
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(2),
              ),
              textStyle: theme.textTheme.labelLarge,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Ver cómo me ven'),
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 15, color: colors.onSurface),
              ],
            ),
          ),
          for (final section in _sections) _buildSection(context, section),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '04 — CUENTA',
                style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: 2,
                  fontWeight: FontWeight.w500,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Mi espacio',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontSize: 44,
                  height: 0.95,
                  letterSpacing: -0.8,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
        ),
        IconButton.outlined(
          key: const Key('profile_settings'),
          onPressed: () => _handleAction(context, 'Ajustes'),
          tooltip: 'Ajustes',
          icon: const Icon(Icons.settings_outlined, size: 19),
          style: IconButton.styleFrom(
            foregroundColor: colors.onSurface,
            side: BorderSide(color: colors.outlineVariant),
            minimumSize: const Size(44, 44),
            shape: const CircleBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildIdentity(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          image: true,
          label: 'Retrato de perfil de Valentina',
          child: SizedBox(
            width: 104,
            height: 128,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 7,
                  top: 7,
                  child: Container(
                    width: 104,
                    height: 128,
                    color: colors.secondary.withValues(alpha: 0.5),
                  ),
                ),
                Container(
                  width: 104,
                  height: 128,
                  foregroundDecoration: BoxDecoration(
                    border: Border.all(
                      color: colors.onSurface.withValues(alpha: 0.2),
                    ),
                  ),
                  child: CustomPaint(
                    painter: _PortraitPainter(
                      start: colors.tertiary,
                      end: colors.secondary,
                      figure: colors.primary,
                    ),
                  ),
                ),
              ],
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
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 27,
                  height: 1.05,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Palermo, CABA',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(width: 6, height: 6, color: colors.tertiary),
                  const SizedBox(width: 7),
                  Text(
                    'Perfil completo',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSection(BuildContext context, _SpaceSection section) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 26, bottom: 2),
          child: Row(
            children: [
              Text(
                section.title,
                style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w500,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Divider(height: 1, color: colors.outlineVariant)),
            ],
          ),
        ),
        for (final item in section.items) _buildRow(context, item),
      ],
    );
  }

  Widget _buildRow(BuildContext context, _SpaceItem item) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return InkWell(
      key: Key('profile_row_${item.label}'),
      onTap: () => _handleAction(context, item.label),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.outlineVariant)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                item.label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: colors.onSurface,
                ),
              ),
            ),
            if (item.meta != null) ...[
              Text(
                item.meta!,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 10),
            ],
            Icon(Icons.chevron_right, size: 18, color: colors.onSurfaceVariant),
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
  const _SpaceItem(this.label, {this.meta});

  final String label;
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
      Offset(size.width * 0.56, size.height * 0.36),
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
        size.width * 0.56,
        size.height * 0.58,
      )
      ..cubicTo(
        size.width * 0.8,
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
