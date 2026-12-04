import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/editorial_pressable.dart';
import '../data/auth_repository.dart';
import 'widgets/auth_editorial_widgets.dart';

/// Editorial login screen (ACC-04) with deep-violet split header and rounded
/// warm-paper form sheet, supporting email/password and Google Sign-In.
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

class _LoginPageState extends State<LoginPage> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _obscurePassword = true;
  bool _autovalidate = false;
  bool _submitting = false;
  bool _googleSubmitting = false;

  bool get _busy => _submitting || _googleSubmitting;

  @override
  void dispose() {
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
    _showMessage('Recuperación de acceso: disponible al conectar el backend.');
  }

  void _handleCreateAccount() {
    final onCreateAccount = widget.onCreateAccount;
    if (onCreateAccount != null) {
      onCreateAccount();
      return;
    }
    _showMessage('Creación de cuenta disponible al conectar el flujo.');
  }

  Future<void> _handleGoogleSignIn() async {
    if (_busy) return;
    setState(() => _googleSubmitting = true);

    try {
      final onGoogleSignIn = widget.onGoogleSignIn;
      if (onGoogleSignIn == null) {
        if (!mounted) return;
        _showMessage('Google Auth: listo para conectar con Supabase.');
        return;
      }
      await onGoogleSignIn();
    } on AuthCancelledException {
      return;
    } catch (_) {
      if (!mounted) return;
      _showMessage('No pudimos continuar con Google. Intentá de nuevo.');
    } finally {
      if (mounted) {
        setState(() => _googleSubmitting = false);
      }
    }
  }

  Future<void> _submit() async {
    if (_busy) return;

    setState(() => _autovalidate = true);
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);

    try {
      final onSubmit = widget.onSubmit;
      if (onSubmit == null) {
        if (!mounted) return;
        _showMessage('Prototipo: la autenticación todavía no está conectada.');
        return;
      }

      await onSubmit(_emailController.text.trim(), _passwordController.text);
    } on EmailNotConfirmedException catch (error) {
      if (!mounted) return;
      final onResend = widget.onResendConfirmation;
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text(
              'Tu correo todavía no está confirmado. Revisá tu bandeja de entrada.',
            ),
            action: onResend == null
                ? null
                : SnackBarAction(
                    label: 'Reenviar',
                    onPressed: () async {
                      try {
                        await onResend(error.email);
                        if (!mounted) return;
                        _showMessage(
                          'Te reenviamos el correo de confirmación.',
                        );
                      } catch (_) {
                        if (!mounted) return;
                        _showMessage(
                          'No pudimos reenviar el correo. Intentá de nuevo.',
                        );
                      }
                    },
                  ),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      _showMessage(
        'No pudimos ingresar. Revisá tu conexión e intentá de nuevo.',
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(message)));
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
                  AuthSplitHeader(
                    title: 'Ingresar',
                    subtitle:
                        'Volvé a conectar con tu comunidad y retomá tus conversaciones.',
                    onBack: widget.onBack,
                    trailingActionLabel: 'Crear cuenta',
                    trailingActionKey: const Key('login_create_account'),
                    onTrailingAction: _busy ? null : _handleCreateAccount,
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
                        GoogleSignInButton(
                          key: const Key('login_google_button'),
                          label: 'Ingresar con Google',
                          loading: _googleSubmitting,
                          onPressed: _busy ? null : _handleGoogleSignIn,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const AuthSectionDivider(label: 'o con correo'),
                        const SizedBox(height: AppSpacing.lg),
                        _buildForm(context),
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
                hintText: 'Correo electrónico',
              ),
              validator: _validateEmail,
              onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('login_password'),
              controller: _passwordController,
              focusNode: _passwordFocus,
              enabled: !_busy,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              style: theme.textTheme.bodyLarge,
              decoration: authInputDecoration(context, hintText: 'Contraseña')
                  .copyWith(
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
              onFieldSubmitted: (_) => _submit(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _busy ? null : _handleForgotPassword,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.deepViolet,
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                ),
                child: const Text('¿Olvidaste tu contraseña?'),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            EditorialPressable(
              key: const Key('login_submit'),
              haptic: EditorialHaptic.medium,
              borderRadius: BorderRadius.circular(999),
              minSize: const Size(double.infinity, 54),
              onPressed: _busy ? null : _submit,
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 54),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 12,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.deepViolet,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: _submitting
                    ? const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Ingresando…',
                            style: TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        'Ingresar',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
