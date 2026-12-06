import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/editorial_pressable.dart';

/// Deep-violet top header block for Login and Register screens, inspired by the
/// split header + rounded sheet composition adapted to LiberMatch tokens.
class AuthSplitHeader extends StatelessWidget {
  const AuthSplitHeader({
    required this.title,
    required this.subtitle,
    this.onBack,
    this.backKey = const Key('auth_back_button'),
    this.trailingActionLabel,
    this.trailingActionKey,
    this.onTrailingAction,
    super.key,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onBack;

  /// Key for the circular back control, so each screen keeps its own test key.
  final Key backKey;

  final String? trailingActionLabel;
  final Key? trailingActionKey;
  final VoidCallback? onTrailingAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (onBack != null)
                  EditorialPressable(
                    key: backKey,
                    semanticLabel: 'Volver',
                    haptic: EditorialHaptic.selection,
                    borderRadius: BorderRadius.circular(999),
                    minSize: const Size(48, 48),
                    onPressed: onBack,
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.24),
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: AppColors.white,
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 48),
                const Spacer(),
                if (trailingActionLabel != null && onTrailingAction != null)
                  TextButton(
                    key: trailingActionKey,
                    onPressed: onTrailingAction,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.warmPaper,
                      minimumSize: const Size(48, 48),
                      textStyle: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Text(trailingActionLabel!),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.warmPaper.withValues(alpha: 0.86),
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Editorial pill card button for Google Sign-In with trailing forward arrow.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    required this.onPressed,
    this.loading = false,
    this.label = 'Continuar con Google',
    super.key,
  });

  final VoidCallback? onPressed;
  final bool loading;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return EditorialPressable(
      haptic: EditorialHaptic.medium,
      borderRadius: BorderRadius.circular(999),
      minSize: const Size(double.infinity, 54),
      onPressed: loading ? null : onPressed,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.ink.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            if (loading)
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.deepViolet,
                ),
              )
            else
              const _GoogleGLogo(size: 22),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                loading ? 'Conectando con Google…' : label,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              size: 18,
              color: AppColors.ink.withValues(alpha: 0.55),
            ),
          ],
        ),
      ),
    );
  }
}

/// Subtle horizontal divider separating email/password from Google Sign-In.
class AuthSectionDivider extends StatelessWidget {
  const AuthSectionDivider({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Divider(
            height: 1,
            color: AppColors.ink.withValues(alpha: 0.14),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.ink.withValues(alpha: 0.62),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Expanded(
          child: Divider(
            height: 1,
            color: AppColors.ink.withValues(alpha: 0.14),
          ),
        ),
      ],
    );
  }
}

/// Small editorial label shown above auth fields so the control keeps its
/// meaning after the placeholder disappears.
class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.ink.withValues(alpha: 0.8),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Shared soft pill-like input decoration for auth forms on warmPaper.
InputDecoration authInputDecoration(
  BuildContext context, {
  required String hintText,
}) {
  final theme = Theme.of(context);

  OutlineInputBorder border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return InputDecoration(
    hintText: hintText,
    hintStyle: theme.textTheme.bodyLarge?.copyWith(
      color: AppColors.ink.withValues(alpha: 0.42),
    ),
    filled: true,
    fillColor: AppColors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    border: border(AppColors.ink.withValues(alpha: 0.08)),
    enabledBorder: border(AppColors.ink.withValues(alpha: 0.08)),
    focusedBorder: border(AppColors.deepViolet, width: 1.5),
    errorBorder: border(AppColors.passCoral),
    focusedErrorBorder: border(AppColors.passCoral, width: 1.5),
    errorMaxLines: 2,
    errorStyle: theme.textTheme.bodySmall?.copyWith(color: AppColors.passCoral),
  );
}

class _GoogleGLogo extends StatelessWidget {
  const _GoogleGLogo({this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: const CustomPaint(painter: _GoogleGLogoPainter()),
      ),
    );
  }
}

class _GoogleGLogoPainter extends CustomPainter {
  const _GoogleGLogoPainter();

  static const _blue = Color(0xFF4285F4);
  static const _red = Color(0xFFEA4335);
  static const _yellow = Color(0xFFFBBC05);
  static const _green = Color(0xFF34A853);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final strokeWidth = size.width * 0.21;
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    Paint arcPaint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // Red top arc (-142 deg to -42 deg)
    canvas.drawArc(rect, _rad(-142), _rad(100), false, arcPaint(_red));
    // Yellow left arc (138 deg to 218 deg)
    canvas.drawArc(rect, _rad(138), _rad(80), false, arcPaint(_yellow));
    // Green bottom arc (40 deg to 138 deg)
    canvas.drawArc(rect, _rad(40), _rad(98), false, arcPaint(_green));
    // Blue right-bottom arc (-5 deg to 42 deg)
    canvas.drawArc(rect, _rad(-5), _rad(47), false, arcPaint(_blue));

    // Blue horizontal crossbar of the "G"
    final barPaint = Paint()
      ..color = _blue
      ..style = PaintingStyle.fill;
    final barHeight = strokeWidth * 0.92;
    final barLeft = center.dx - (size.width * 0.01);
    final barRight = size.width * 0.97;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          barLeft,
          center.dy - barHeight / 2,
          barRight,
          center.dy + barHeight / 2,
        ),
        Radius.circular(barHeight * 0.15),
      ),
      barPaint,
    );
  }

  static double _rad(double degrees) => degrees * (math.pi / 180);

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
