import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../data/auth_repository.dart';
import 'widgets/auth_editorial_widgets.dart';
import 'widgets/auth_inline_notice.dart';
import 'widgets/auth_motion.dart';

/// Editorial login screen (ACC-04).
///
/// Email and password are the primary path, so the form comes first and Google
/// Sign-In sits below a divider as a secondary option. The screen shares the
/// split deep-violet header, warm-paper sheet, field labels, inline notices and
/// motion language used by Register and Password Recovery.
class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    this.onSubmit,
    this.onGoogleSignIn,
    this.onForgotPassword,
    this.onCreateAccount,
    this.onResendConfirmation,
    this.onBack,
    this.showPrototypeNote = false,
  });

  /// Called with the trimmed email and raw password after local validation.
  final Future<void> Function(String email, String password)? onSubmit;

  /// Called when the user chooses Google Sign-In.
  final Future<void> Function()? onGoogleSignIn;

  /// Opens account recovery (ACC-05).
  final VoidCallback? onForgotPassword;

  /// Called when an unconfirmed user requests a new confirmation email.
  final Future<void> Function(String email)? onResendConfirmation;

  /// Opens account creation (ACC-02).
  final VoidCallback? onCreateAccount;

  /// Returns to the previous screen when available.
  final VoidCallback? onBack;

  /// Development-only note. Hidden in product builds.
  final bool showPrototypeNote;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  late final AnimationController _entryController;
  late final Animation<double> _headerReveal;
  late final Animation<double> _formReveal;
  late final Animation<double> _googleReveal;

  bool _entryStarted = false;
  bool _obscurePassword = true;
  bool _autovalidate = false;
  bool _submitting = false;
  bool _googleSubmitting = false;
  bool _resendingConfirmation = false;

  String? _errorMessage;
  AuthInlineNoticeTone _noticeTone = AuthInlineNoticeTone.error;
  String? _unconfirmedEmail;

  bool get _busy => _submitting || _googleSubmitting || _resendingConfirmation;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: AppMotion.pageTransition,
    );
    _headerReveal = _reveal(0, 0.42);
    _formReveal = _reveal(0.1, 0.7);
    _googleReveal = _reveal(0.28, 0.92);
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
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Ingresá tu correo electrónico.';
    }
    if (!_emailPattern.hasMatch(email)) {
      return 'Revisá el correo: falta el formato nombre@dominio.com.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ingresá tu contraseña.';
    }
    return null;
  }

  void _togglePasswordVisibility() {
    setState(() => _obscurePassword = !_obscurePassword);
    if (!_busy) {
      _passwordFocus.requestFocus();
    }
  }

  void _setNotice(
    String message,
    AuthInlineNoticeTone tone, {
    String? unconfirmedEmail,
  }) {
    setState(() {
      _errorMessage = message;
      _noticeTone = tone;
      _unconfirmedEmail = unconfirmedEmail;
    });
  }

  void _clearNotice() {
    if (_errorMessage == null && _unconfirmedEmail == null) return;
    setState(() {
      _errorMessage = null;
      _unconfirmedEmail = null;
    });
  }

  void _handleForgotPassword() {
    final onForgotPassword = widget.onForgotPassword;
    if (onForgotPassword != null) {
      onForgotPassword();
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.push(AppRoutes.forgotPassword);
      return;
    }
    _setNotice(
      'La recuperación de acceso no está disponible en este entorno.',
      AuthInlineNoticeTone.info,
    );
  }

  void _handleCreateAccount() {
    final onCreateAccount = widget.onCreateAccount;
    if (onCreateAccount != null) {
      onCreateAccount();
      return;
    }
    _setNotice(
      'La creación de cuenta no está disponible en este entorno.',
      AuthInlineNoticeTone.info,
    );
  }

  Future<void> _handleGoogleSignIn() async {
    if (_busy) return;
    setState(() {
      _googleSubmitting = true;
      _errorMessage = null;
      _unconfirmedEmail = null;
    });

    try {
      final onGoogleSignIn = widget.onGoogleSignIn;
      if (onGoogleSignIn == null) {
        if (!mounted) return;
        _setNotice(
          'Google no está disponible en este entorno. Usá tu correo.',
          AuthInlineNoticeTone.info,
        );
        return;
      }
      await onGoogleSignIn();
    } on AuthCancelledException {
      return;
    } catch (_) {
      if (!mounted) return;
      _setNotice(
        'No pudimos continuar con Google. Intentá de nuevo o usá tu correo.',
        AuthInlineNoticeTone.error,
      );
    } finally {
      if (mounted) {
        setState(() => _googleSubmitting = false);
      }
    }
  }

  Future<void> _handleResendConfirmation() async {
    final email = _unconfirmedEmail;
    final onResend = widget.onResendConfirmation;
    if (email == null || onResend == null || _busy) return;

    setState(() => _resendingConfirmation = true);

    try {
      await onResend(email);
      if (!mounted) return;
      _setNotice(
        'Te reenviamos el correo de confirmación.',
        AuthInlineNoticeTone.success,
      );
    } catch (_) {
      if (!mounted) return;
      _setNotice(
        'No pudimos reenviar el correo. Intentá de nuevo.',
        AuthInlineNoticeTone.error,
        unconfirmedEmail: email,
      );
    } finally {
      if (mounted) {
        setState(() => _resendingConfirmation = false);
      }
    }
  }

  Future<void> _submit() async {
    if (_busy) return;

    setState(() {
      _autovalidate = true;
      _errorMessage = null;
      _unconfirmedEmail = null;
    });
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);

    try {
      final onSubmit = widget.onSubmit;
      if (onSubmit == null) {
        if (!mounted) return;
        _setNotice(
          'El ingreso no está disponible en este entorno. Intentá más tarde.',
          AuthInlineNoticeTone.info,
        );
        return;
      }

      await onSubmit(_emailController.text.trim(), _passwordController.text);
    } on EmailNotConfirmedException catch (error) {
      if (!mounted) return;
      _setNotice(
        'Tu correo todavía no está confirmado. Revisá tu bandeja de entrada.',
        AuthInlineNoticeTone.info,
        unconfirmedEmail: error.email,
      );
    } catch (_) {
      if (!mounted) return;
      _setNotice(
        'No pudimos ingresar. Revisá tu correo y tu contraseña, o intentá de nuevo.',
        AuthInlineNoticeTone.error,
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
                      title: 'Ingresar',
                      subtitle:
                          'Nos alegra verte de nuevo. Entrá para retomar tus conversaciones.',
                      onBack: widget.onBack,
                      trailingActionLabel: 'Crear cuenta',
                      trailingActionKey: const Key('login_create_account'),
                      onTrailingAction: _busy ? null : _handleCreateAccount,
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
                          animation: _formReveal,
                          child: _buildForm(context),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AuthReveal(
                          animation: _googleReveal,
                          child: _buildGoogleSection(context),
                        ),
                        if (widget.showPrototypeNote) ...[
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'PROTOTIPO · SIN AUTENTICACIÓN REAL',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              letterSpacing: 1.4,
                              color: AppColors.ink.withValues(alpha: 0.55),
                            ),
                          ),
                        ],
                      ],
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

  Widget _buildGoogleSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthSectionDivider(label: 'o continuá con'),
        const SizedBox(height: AppSpacing.lg),
        GoogleSignInButton(
          key: const Key('login_google_button'),
          label: 'Ingresar con Google',
          loading: _googleSubmitting,
          onPressed: _busy ? null : _handleGoogleSignIn,
        ),
        const SizedBox(height: AppSpacing.md),
        _buildFooter(context),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '¿No tenés cuenta?',
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.ink.withValues(alpha: 0.62),
          ),
        ),
        TextButton(
          key: const Key('login_footer_create_account'),
          onPressed: _busy ? null : _handleCreateAccount,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.deepViolet,
            minimumSize: const Size(48, 44),
            textStyle: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          child: const Text('Creá una'),
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: _formKey,
      autovalidateMode: _autovalidate
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthFieldLabel('Correo electrónico'),
            TextFormField(
              key: const Key('login_email'),
              controller: _emailController,
              enabled: !_busy,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              enableSuggestions: false,
              style: theme.textTheme.bodyLarge,
              decoration: authInputDecoration(
                context,
                hintText: 'nombre@correo.com',
              ),
              validator: _validateEmail,
              onChanged: (_) => _clearNotice(),
              onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.md),
            const AuthFieldLabel('Contraseña'),
            TextFormField(
              key: const Key('login_password'),
              controller: _passwordController,
              focusNode: _passwordFocus,
              enabled: !_busy,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              style: theme.textTheme.bodyLarge,
              decoration:
                  authInputDecoration(
                    context,
                    hintText: 'Tu contraseña',
                  ).copyWith(
                    suffixIcon: IconButton(
                      onPressed: _busy ? null : _togglePasswordVisibility,
                      tooltip: _obscurePassword
                          ? 'Mostrar contraseña'
                          : 'Ocultar contraseña',
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                      color: AppColors.ink.withValues(alpha: 0.6),
                    ),
                  ),
              validator: _validatePassword,
              onChanged: (_) => _clearNotice(),
              onFieldSubmitted: (_) => _submit(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _busy ? null : _handleForgotPassword,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.deepViolet,
                  minimumSize: const Size(48, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                ),
                child: const Text('¿Olvidaste tu contraseña?'),
              ),
            ),
            if (_errorMessage != null) ...[
              AuthInlineNotice(
                key: const Key('login_error'),
                message: _errorMessage!,
                tone: _noticeTone,
              ),
              if (_unconfirmedEmail != null &&
                  widget.onResendConfirmation != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const Key('login_resend_confirmation'),
                    onPressed: _busy ? null : _handleResendConfirmation,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.deepViolet,
                      minimumSize: const Size(48, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    icon: _resendingConfirmation
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.deepViolet,
                            ),
                          )
                        : const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(
                      _resendingConfirmation ? 'Reenviando…' : 'Reenviar',
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.xs),
            ],
            const SizedBox(height: AppSpacing.sm),
            AuthPrimaryButton(
              key: const Key('login_submit'),
              loading: _submitting,
              label: 'Ingresar',
              loadingLabel: 'Ingresando…',
              onPressed: _busy ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
