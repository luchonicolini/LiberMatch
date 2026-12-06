import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import 'auth_motion.dart';
import 'email_sent_mark.dart';

/// Shows the detailed confirmation sheet after a recovery email is sent.
Future<void> showRecoveryEmailSentSheet(
  BuildContext context, {
  required String email,
  required VoidCallback onBackToLogin,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.ink.withValues(alpha: 0.45),
    builder: (sheetContext) {
      return RecoveryEmailSentSheet(
        email: email,
        onDone: () => Navigator.of(sheetContext).pop(),
        onBackToLogin: () {
          Navigator.of(sheetContext).pop();
          onBackToLogin();
        },
      );
    },
  );
}

/// Editorial, detailed “check your inbox” confirmation.
///
/// Explains where to look, that the link expires, and that it must not be
/// shared, without revealing whether the account exists.
class RecoveryEmailSentSheet extends StatelessWidget {
  const RecoveryEmailSentSheet({
    required this.email,
    required this.onDone,
    required this.onBackToLogin,
    super.key,
  });

  final String email;
  final VoidCallback onDone;
  final VoidCallback onBackToLogin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.warmPaper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.ink.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const Center(child: EmailSentMark(size: 76)),
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  header: true,
                  child: Text(
                    'Correo enviado',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Te enviamos un enlace para restablecer tu contraseña a:',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.72),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.ink.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text(
                    email,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const _SheetTip(
                  icon: Icons.inbox_outlined,
                  title: 'Revisá tu bandeja de entrada',
                  body: 'El correo puede tardar unos minutos en llegar.',
                ),
                const _SheetTip(
                  icon: Icons.folder_open_outlined,
                  title: 'Mirá spam o promociones',
                  body: 'A veces los filtros lo mueven de lugar.',
                ),
                const _SheetTip(
                  icon: Icons.schedule_rounded,
                  title: 'El enlace es personal y vence',
                  body: 'No lo compartas. Si expira, pedí uno nuevo.',
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.deepViolet.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.shield_outlined,
                          size: 18,
                          color: AppColors.deepViolet,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Por seguridad, no confirmamos si el correo está registrado. Si no llega en unos minutos, podés volver a intentarlo.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.ink.withValues(alpha: 0.74),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AuthPrimaryButton(
                  key: const Key('recovery_email_sent_done'),
                  loading: false,
                  label: 'Entendido',
                  loadingLabel: '',
                  onPressed: onDone,
                ),
                const SizedBox(height: AppSpacing.xs),
                TextButton(
                  key: const Key('recovery_email_sent_back'),
                  onPressed: onBackToLogin,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.deepViolet,
                    minimumSize: const Size(48, 44),
                    textStyle: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Volver al inicio de sesión'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetTip extends StatelessWidget {
  const _SheetTip({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.lavender.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.deepViolet),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.68),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
