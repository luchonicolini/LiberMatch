import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// Tone of an inline auth notice.
enum AuthInlineNoticeTone { error, info, success }

/// Compact inline feedback used by auth screens instead of transient snackbars.
///
/// The icon and the live region make the message understandable without relying
/// on color alone.
class AuthInlineNotice extends StatelessWidget {
  const AuthInlineNotice({
    required this.message,
    this.tone = AuthInlineNoticeTone.error,
    super.key,
  });

  final String message;
  final AuthInlineNoticeTone tone;

  Color get _accent => switch (tone) {
    AuthInlineNoticeTone.error => AppColors.passCoral,
    AuthInlineNoticeTone.info => AppColors.deepViolet,
    AuthInlineNoticeTone.success => AppColors.deepViolet,
  };

  Color get _background => switch (tone) {
    AuthInlineNoticeTone.error => AppColors.passCoral.withValues(alpha: 0.08),
    AuthInlineNoticeTone.info => AppColors.deepViolet.withValues(alpha: 0.06),
    AuthInlineNoticeTone.success => AppColors.lavender.withValues(alpha: 0.22),
  };

  IconData get _icon => switch (tone) {
    AuthInlineNoticeTone.error => Icons.error_outline_rounded,
    AuthInlineNoticeTone.info => Icons.info_outline_rounded,
    AuthInlineNoticeTone.success => Icons.check_circle_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: _background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _accent.withValues(alpha: 0.24)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(_icon, size: 18, color: _accent),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
