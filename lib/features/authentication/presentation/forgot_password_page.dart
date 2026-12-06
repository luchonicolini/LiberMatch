import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import 'widgets/auth_editorial_widgets.dart';
import 'widgets/auth_inline_notice.dart';
import 'widgets/auth_motion.dart';
import 'widgets/email_sent_mark.dart';
import 'widgets/recovery_email_sent_sheet.dart';

/// Editorial password recovery screen (ACC-05).
///
/// Reuses the split deep-violet header and warm-paper sheet from Login and
/// Register, adds a friendly recovery mark, and animates the form → success
/// transition. The copy never confirms whether an email is registered.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key, this.onSubmit, this.onBack});

  /// Called with the trimmed email after local validation.
  final Future<void> Function(String email)? onSubmit;

  /// Called when the person leaves the recovery flow.
  ///
  /// The router wires this explicitly because the page can be reached without
  /// a route to pop (for example, from a deep link).
  final VoidCallback? onBack;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage>
    with SingleTickerProviderStateMixin {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  late final AnimationController _entryController;
  late final Animation<double> _headerReveal;
  late final Animation<double> _markReveal;
  late final Animation<double> _formReveal;

  bool _entryStarted = false;
  bool _busy = false;
  bool _sent = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: AppMotion.pageTransition,
    );
    _headerReveal = _reveal(0, 0.42);
    _markReveal = _reveal(0.08, 0.5);
    _formReveal = _reveal(0.18, 0.62);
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
    _entryController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Ingresá tu correo electrónico.';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Ingresá un correo válido.';
    }
    return null;
  }

  void _goBack() {
    final onBack = widget.onBack;
    if (onBack != null) {
      onBack();
      return;
    }
    if (context.canPop()) {
      context.pop();
    }
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _busy = true;
      _errorMessage = null;
    });

    final email = _emailController.text.trim();
    var sentNow = false;

    try {
      final onSubmit = widget.onSubmit;
      if (onSubmit == null) {
        if (!mounted) return;
        setState(() {
          _errorMessage = 'La recuperación no está disponible en este entorno.';
        });
        return;
      }
      await onSubmit(email);
      if (!mounted) return;
      sentNow = true;
      setState(() => _sent = true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'No pudimos enviar el enlace. Intentá nuevamente.';
      });
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }

    if (!sentNow || !mounted) return;
    await showRecoveryEmailSentSheet(
      context,
      email: email,
      onBackToLogin: _goBack,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                      title: 'Recuperar acceso',
                      subtitle:
                          'No te preocupes: te ayudamos a volver a tu cuenta.',
                      onBack: _goBack,
                      backKey: const Key('forgot_password_back'),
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
                    child: AnimatedSwitcher(
                      duration: AppMotion.resolve(context, AppMotion.medium),
                      switchInCurve: AppMotion.standardCurve,
                      switchOutCurve: AppMotion.standardCurve,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.04),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: _sent
                          ? KeyedSubtree(
                              key: const ValueKey('forgot-password-success'),
                              child: _buildSuccessState(context),
                            )
                          : KeyedSubtree(
                              key: const ValueKey('forgot-password-form'),
                              child: _buildFormState(context),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormState(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthReveal(animation: _markReveal, child: const _RecoveryMark()),
          const SizedBox(height: AppSpacing.lg),
          AuthReveal(
            animation: _formReveal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Escribí el correo con el que te registraste y te enviaremos un enlace para crear una contraseña nueva.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.74),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  key: const Key('forgot_password_email'),
                  controller: _emailController,
                  enabled: !_busy,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  enableSuggestions: false,
                  style: theme.textTheme.bodyLarge,
                  onFieldSubmitted: (_) => _submit(),
                  validator: _validateEmail,
                  decoration: authInputDecoration(
                    context,
                    hintText: 'Correo electrónico',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.lock_outline_rounded,
                        size: 14,
                        color: AppColors.ink.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Por seguridad, no confirmamos si el correo existe.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.ink.withValues(alpha: 0.62),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Semantics(
                    liveRegion: true,
                    child: AuthInlineNotice(message: _errorMessage!),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                AuthPrimaryButton(
                  key: const Key('forgot_password_submit'),
                  loading: _busy,
                  label: 'Enviar enlace',
                  loadingLabel: 'Enviando enlace…',
                  onPressed: _busy ? null : _submit,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessState(BuildContext context) {
    final theme = Theme.of(context);
    final email = _emailController.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.86, end: 1),
          duration: AppMotion.resolve(context, AppMotion.medium),
          curve: AppMotion.editorialCurve,
          builder: (context, value, child) =>
              Transform.scale(scale: value, child: child),
          child: const EmailSentMark(),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Revisá tu correo',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: AppColors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Si $email está asociado a una cuenta, vas a recibir un enlace para restablecer tu contraseña. Revisá también la carpeta de spam.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.ink.withValues(alpha: 0.74),
            height: 1.5,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.ink.withValues(alpha: 0.08)),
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
                  'Nunca te vamos a pedir tu contraseña por correo.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.74),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AuthPrimaryButton(
          key: const Key('forgot_password_done'),
          loading: false,
          label: 'Volver al inicio de sesión',
          loadingLabel: 'Volviendo…',
          onPressed: _goBack,
        ),
      ],
    );
  }
}

/// Friendly, non-generic recovery mark that introduces the flow.
class _RecoveryMark extends StatelessWidget {
  const _RecoveryMark();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: 'Recuperación segura: te enviamos un enlace, no tu contraseña.',
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.lavender.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.deepViolet.withValues(alpha: 0.16),
              ),
            ),
            child: const Icon(
              Icons.key_rounded,
              size: 26,
              color: AppColors.deepViolet,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RECUPERACIÓN SEGURA',
                  style: AppTypography.mono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: AppColors.ink.withValues(alpha: 0.56),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Un enlace, no tu contraseña.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.72),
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
