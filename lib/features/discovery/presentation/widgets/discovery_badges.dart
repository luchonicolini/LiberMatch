import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../shared/widgets/editorial_pressable.dart';
import '../../domain/entities/discovery_profile.dart';

/// Editorial "Founder Gold" badge. Kept visually distinct from identity
/// verification per `README.md`.
class FounderGoldBadge extends StatelessWidget {
  const FounderGoldBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.warmPaper.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.terracotta.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: AppColors.terracotta,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: AppColors.ink.withValues(alpha: 0.28),
                width: 0.9,
              ),
            ),
            child: const Icon(Icons.check, size: 12, color: AppColors.ink),
          ),
          const SizedBox(width: 7),
          Text(
            'Founder Gold',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 12,
              color: AppColors.ink,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.15,
            ),
          ),
        ],
      ),
    );
  }
}

/// Account verification indicator, separate from Founder Gold.
class VerifiedAccountBadge extends StatelessWidget {
  const VerifiedAccountBadge({
    this.showLabel = false,
    this.onDarkBackground = false,
    super.key,
  });

  final bool showLabel;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final badge = Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: showLabel ? 10 : 12,
          height: showLabel ? 10 : 12,
          decoration: const BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
          ),
        ),
        Icon(
          Icons.verified,
          size: showLabel ? 19 : 22,
          color: AppColors.verifiedBlue,
        ),
      ],
    );

    if (!showLabel) {
      return Semantics(
        container: true,
        label: 'Cuenta verificada',
        child: badge,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        badge,
        const SizedBox(width: 6),
        Text(
          'Cuenta verificada',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 13,
            color: onDarkBackground ? AppColors.white : AppColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Translucent frosted circular icon button for actions floating over imagery.
class EditorialGlassIconButton extends StatelessWidget {
  const EditorialGlassIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.iconSize = 22,
    super.key,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return EditorialPressable(
      semanticLabel: semanticLabel,
      haptic: EditorialHaptic.selection,
      borderRadius: BorderRadius.circular(999),
      minSize: const Size(48, 48),
      onPressed: onPressed,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.ink.withValues(alpha: 0.32),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.32),
                width: 0.8,
              ),
            ),
            child: Icon(icon, color: AppColors.white, size: iconSize),
          ),
        ),
      ),
    );
  }
}

/// Geometric converging lines icon for the "Conectar" action (avoids generic
/// heart iconography per `docs/DESIGN_SYSTEM.md`).
class ConnectMarkIcon extends StatelessWidget {
  const ConnectMarkIcon({
    this.size = 18,
    this.color = AppColors.white,
    super.key,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _ConnectMarkPainter(color: color),
    );
  }
}

class _ConnectMarkPainter extends CustomPainter {
  const _ConnectMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final w = size.width;
    final h = size.height;

    canvas.drawLine(
      Offset(w * 0.12, h * 0.2),
      Offset(w * 0.88, h * 0.8),
      paint,
    );
    canvas.drawLine(
      Offset(w * 0.88, h * 0.2),
      Offset(w * 0.12, h * 0.8),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ConnectMarkPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// Warm editorial portrait backdrop supporting local memory bytes, short-lived
/// Supabase Storage signed URLs, local assets, and a vector fallback.
class EditorialPortraitBackdrop extends StatelessWidget {
  const EditorialPortraitBackdrop({required this.photo, super.key});

  final DiscoveryPhoto photo;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(photo.toneHexTop), Color(photo.toneHexBottom)],
        ),
      ),
      child: CustomPaint(
        painter: _EditorialSilhouettePainter(
          accentColor: AppColors.warmPaper.withValues(alpha: 0.14),
        ),
      ),
    );

    final memoryBytes = photo.memoryBytes;
    if (memoryBytes != null && memoryBytes.isNotEmpty) {
      return Semantics(
        image: true,
        label: photo.semanticLabel,
        child: Image.memory(
          memoryBytes,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (context, error, stackTrace) => fallback,
        ),
      );
    }

    final networkUrl = photo.networkUrl;
    if (networkUrl != null && networkUrl.isNotEmpty) {
      return Semantics(
        image: true,
        label: photo.semanticLabel,
        child: Image.network(
          networkUrl,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return fallback;
          },
          errorBuilder: (context, error, stackTrace) => fallback,
        ),
      );
    }

    final assetPath = photo.assetPath;
    if (assetPath == null) {
      return Semantics(
        image: true,
        label: photo.semanticLabel,
        child: fallback,
      );
    }

    return Semantics(
      image: true,
      label: photo.semanticLabel,
      child: Image.asset(
        assetPath,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorBuilder: (context, error, stackTrace) => fallback,
      ),
    );
  }
}

class _EditorialSilhouettePainter extends CustomPainter {
  const _EditorialSilhouettePainter({required this.accentColor});

  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final splitPaint = Paint()..color = accentColor;
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.66, 0, size.width * 0.34, size.height),
      splitPaint,
    );

    final headPaint = Paint()..color = const Color(0xFFC49276);
    final hairPaint = Paint()..color = const Color(0xFF241B19);
    final shoulderPaint = Paint()..color = const Color(0xFF918A96);

    final centerX = size.width * 0.5;
    final headCenterY = size.height * 0.36;
    final headRadiusX = size.width * 0.2;
    final headRadiusY = size.width * 0.26;

    // Shoulders
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX, size.height * 0.82),
        width: size.width * 0.88,
        height: size.height * 0.56,
      ),
      shoulderPaint,
    );

    // Neck
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(centerX, headCenterY + headRadiusY * 1.1),
        width: headRadiusX * 0.62,
        height: headRadiusY * 0.85,
      ),
      Paint()..color = const Color(0xFF8A5D4B),
    );

    // Hair silhouette
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX, headCenterY - headRadiusY * 0.14),
        width: headRadiusX * 2.15,
        height: headRadiusY * 2.15,
      ),
      hairPaint,
    );

    // Face silhouette
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX, headCenterY + headRadiusY * 0.08),
        width: headRadiusX * 1.85,
        height: headRadiusY * 1.9,
      ),
      headPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _EditorialSilhouettePainter oldDelegate) {
    return oldDelegate.accentColor != accentColor;
  }
}

class DemoProfileBadge extends StatelessWidget {
  const DemoProfileBadge({super.key, this.compact = true});
  final bool compact;
  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: 'Perfil de prueba, no es una persona real',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.warmPaper,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.deepViolet.withValues(alpha: 0.22)),
      ),
      child: Text(
        compact ? 'PRUEBA' : 'PERFIL DE PRUEBA',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.deepViolet,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    ),
  );
}
