import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import 'widgets/auth_editorial_widgets.dart';
import 'widgets/auth_inline_notice.dart';
import 'widgets/auth_motion.dart';
import 'widgets/email_sent_mark.dart';

/// Editorial confirmation screen shown when Supabase requires the person to
/// confirm their email before issuing a session (ACC-03).
///
/// It replaces the previous bare page with the same split header + warm-paper
/// sheet used by Login and Register, makes the destination address obvious,
/// explains where to look, allows resending with a cooldown, checks whether the
/// confirmation already arrived, and always offers a way back.
class EmailConfirmationPage extends StatefulWidget {
  const EmailConfirmationPage({
    super.key,
    required this.email,
    required this.onResendEmail,
    required this.onBackToLogin,
    this.onCheckConfirmation,
    this.onUseAnotherEmail,
    this.onBack,
  });

  final String email;
  final Future<void> Function() onResendEmail;

  /// Leaves the pending state and returns to Login.
  final Future<void> Function() onBackToLogin;

  /// Returns `true` when a session now exists (the email was confirmed).
  final Future<bool> Function()? onCheckConfirmation;

  /// Leaves the pending state and returns to Register to fix the address.
  final Future<void> Function()? onUseAnotherEmail;

  /// Header back action. Defaults to [onBackToLogin].
  final Future<void> Function()? onBack;

  @override
  State<EmailConfirmationPage> createState() => _EmailConfirmationPageState();
}

class _EmailConfirmationPageState extends State<EmailConfirmationPage>
    with SingleTickerProviderStateMixin {
  static const int _resendCooldownSeconds = 60;

  late final AnimationController _entryController;
  late final Animation<double> _headerReveal;
  late final Animation<double> _markReveal;
  late final Animation<double> _bodyReveal;
  late final Animation<double> _actionsReveal;

  bool _entryStarted = false;
  bool _resending = false;
  bool _checking = false;
  int _cooldownRemaining = 0;
  Timer? _cooldownTimer;
  String? _feedback;
  AuthInlineNoticeTone _feedbackTone = AuthInlineNoticeTone.info;

  bool get _busy => _resending || _checking;

  bool get _canResend => !_busy && _cooldownRemaining == 0;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: AppMotion.pageTransition,
    );
    _headerReveal = _reveal(0, 0.4);
    _markReveal = _reveal(0.08, 0.52);
    _bodyReveal = _reveal(0.16, 0.7);
    _actionsReveal = _reveal(0.26, 0.86);
  }

  Animation<double> _reveal(double begin, double end) {
    return CurvedAnimation(
      parent: _entryController,
      curve: Interval(begin, end, curve: AppMotion.editorialCurve),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entryStarted) return;
    _entryStarted = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _entryController.value = 1;
    } else {
      _entryController.forward();
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _entryController.dispose();
    super.dispose();
  }

  void _setFeedback(String message, AuthInlineNoticeTone tone) {
    setState(() {
      _feedback = message;
      _feedbackTone = tone;
    });
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _cooldownRemaining = _resendCooldownSeconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _cooldownRemaining -= 1;
        if (_cooldownRemaining <= 0) {
          _cooldownRemaining = 0;
          timer.cancel();
        }
      });
    });
  }

  Future<void> _handleResend() async {
    if (!_canResend) return;

    setState(() {
      _resending = true;
      _feedback = null;
    });

    try {
      await widget.onResendEmail();
      if (!mounted) return;
      _setFeedback(
        'Te reenviamos el correo de confirmación. Revisá tu bandeja y la carpeta de spam.',
        AuthInlineNoticeTone.success,
      );
      _startCooldown();
    } catch (_) {
      if (!mounted) return;
      _setFeedback(
        'No pudimos reenviar el correo. Revisá tu conexión e intentá de nuevo.',
        AuthInlineNoticeTone.error,
      );
    } finally {
      if (mounted) {
        setState(() => _resending = false);
      }
    }
  }

  Future<void> _handleCheck() async {
    if (_busy) return;

    setState(() {
      _checking = true;
      _feedback = null;
    });

    try {
      final confirmed = await widget.onCheckConfirmation?.call() ?? false;
      if (!mounted) return;
      if (confirmed) {
        _setFeedback(
          '¡Listo! Confirmamos tu correo. Entrando a tu cuenta…',
          AuthInlineNoticeTone.success,
        );
      } else {
        _setFeedback(
          'Todavía no detectamos la confirmación. Abrí el enlace desde este dispositivo o volvé a ingresar con tu contraseña.',
          AuthInlineNoticeTone.info,
        );
      }
    } catch (_) {
      if (!mounted) return;
      _setFeedback(
        'No pudimos verificar la confirmación. Revisá tu conexión e intentá de nuevo.',
        AuthInlineNoticeTone.error,
      );
    } finally {
      if (mounted) {
        setState(() => _checking = false);
      }
    }
  }

  Future<void> _leave(Future<void> Function()? action) async {
    if (action != null) {
      await action();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _leave(widget.onBack ?? widget.onBackToLogin);
      },
      child: Scaffold(
        backgroundColor: AppColors.warmPaper,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: AppColors.deepViolet,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthReveal(
                      animation: _headerReveal,
                      child: AuthSplitHeader(
                        title: 'Confirmá tu correo',
                        subtitle: 'Activá tu cuenta en un solo paso.',
                        onBack: () =>
                            _leave(widget.onBack ?? widget.onBackToLogin),
                        backKey: const Key('email_confirmation_back'),
                        trailingActionLabel: 'Ingresar',
                        trailingActionKey: const Key(
                          'email_confirmation_header_sign_in',
                        ),
                        onTrailingAction: () => _leave(widget.onBackToLogin),
                      ),
                    ),
                    Container(
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.warmPaper,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.xs,
                        AppSpacing.lg,
                        AppSpacing.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AuthReveal(
                            animation: _markReveal,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0.86, end: 1),
                              duration: AppMotion.resolve(
                                context,
                                AppMotion.medium,
                              ),
                              curve: AppMotion.editorialCurve,
                              builder: (context, value, child) =>
                                  Transform.scale(scale: value, child: child),
                              child: const EmailSentMark(size: 84),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AuthReveal(
                            animation: _bodyReveal,
                            child: _buildBody(context),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AuthReveal(
                            animation: _actionsReveal,
                            child: _buildActions(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'CORREO ENVIADO',
          style: AppTypography.mono(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: AppColors.ink.withValues(alpha: 0.56),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(
            'Revisá tu bandeja de entrada',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Enviamos un enlace de confirmación a:',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.ink.withValues(alpha: 0.72),
            height: 1.5,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          key: const Key('email_confirmation_email'),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.ink.withValues(alpha: 0.08)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.alternate_email_rounded,
                size: 18,
                color: AppColors.deepViolet,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.email,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const _VerificationTip(
          icon: Icons.inbox_outlined,
          title: 'Buscá el correo de LiberMatch',
          body: 'El asunto incluye “Confirmá tu correo”.',
        ),
        const _VerificationTip(
          icon: Icons.folder_open_outlined,
          title: 'Revisá spam, promociones o actualizaciones',
          body: 'A veces los filtros lo mueven de lugar.',
        ),
        const _VerificationTip(
          icon: Icons.schedule_rounded,
          title: 'El enlace es personal y vence',
          body: 'No lo compartas. Si expiró, reenvialo desde acá.',
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Cuando abras el enlace, la app se actualiza automáticamente.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.ink.withValues(alpha: 0.62),
            height: 1.4,
          ),
        ),
        if (_feedback != null) ...[
          const SizedBox(height: AppSpacing.sm),
          AuthInlineNotice(
            key: const Key('email_confirmation_feedback'),
            message: _feedback!,
            tone: _feedbackTone,
          ),
        ],
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    final theme = Theme.of(context);
    final resendLabel = _cooldownRemaining > 0
        ? 'Reenviar en ${_cooldownRemaining}s'
        : 'Reenviar correo';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthPrimaryButton(
          key: const Key('email_confirmation_check'),
          loading: _checking,
          label: 'Ya confirmé mi correo',
          loadingLabel: 'Verificando…',
          onPressed: _busy ? null : _handleCheck,
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          key: const Key('email_confirmation_resend'),
          onPressed: _canResend ? _handleResend : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.deepViolet,
            minimumSize: const Size(double.infinity, 52),
            side: BorderSide(color: AppColors.ink.withValues(alpha: 0.14)),
            shape: const StadiumBorder(),
            textStyle: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          icon: _resending
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.deepViolet,
                  ),
                )
              : const Icon(Icons.refresh_rounded, size: 18),
          label: Text(_resending ? 'Reenviando…' : resendLabel),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '¿Usaste otro correo?',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.ink.withValues(alpha: 0.62),
              ),
            ),
            TextButton(
              key: const Key('email_confirmation_change_email'),
              onPressed: _busy
                  ? null
                  : () => _leave(
                      widget.onUseAnotherEmail ?? widget.onBackToLogin,
                    ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.deepViolet,
                minimumSize: const Size(48, 44),
                textStyle: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Cambiar correo'),
            ),
          ],
        ),
        TextButton(
          key: const Key('email_confirmation_back_to_login'),
          onPressed: _busy ? null : () => _leave(widget.onBackToLogin),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.deepViolet,
            minimumSize: const Size(48, 44),
            textStyle: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          child: const Text('Volver a ingresar'),
        ),
      ],
    );
  }
}

class _VerificationTip extends StatelessWidget {
  const _VerificationTip({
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
