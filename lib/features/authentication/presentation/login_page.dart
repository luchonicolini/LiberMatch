import 'package:flutter/material.dart';

/// Login screen (ACC-04) defined in `docs/UX_ONBOARDING_PROFILE.md`.
///
/// Presentation only: authentication, recovery and navigation are injected as
/// callbacks so the UI does not depend on a backend or session model that is
/// still an open product decision (Q-01).
class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    this.onSubmit,
    this.onForgotPassword,
    this.onCreateAccount,
    this.onBack,
    this.showPrototypeNote = false,
  });

  /// Called with the trimmed email and the raw password after local validation.
  ///
  /// When null, the screen reports that authentication is not connected yet.
  final Future<void> Function(String email, String password)? onSubmit;

  /// Opens the account recovery flow (ACC-05).
  final VoidCallback? onForgotPassword;

  /// Opens account creation (ACC-02).
  final VoidCallback? onCreateAccount;

  /// Returns to the previous screen. Defaults to [Navigator.maybePop].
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
    if (!_submitting) {
      _passwordFocus.requestFocus();
    }
  }

  void _handleBack() {
    final onBack = widget.onBack;
    if (onBack != null) {
      onBack();
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _handleForgotPassword() {
    final onForgotPassword = widget.onForgotPassword;
    if (onForgotPassword != null) {
      onForgotPassword();
      return;
    }
    _showMessage('Recuperación de acceso: pantalla ACC-05 pendiente.');
  }

  void _handleCreateAccount() {
    final onCreateAccount = widget.onCreateAccount;
    if (onCreateAccount != null) {
      onCreateAccount();
      return;
    }
    _showMessage('Creación de cuenta: pantalla ACC-02 pendiente.');
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }

    setState(() => _autovalidate = true);
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);

    try {
      final onSubmit = widget.onSubmit;
      if (onSubmit == null) {
        if (!mounted) {
          return;
        }
        _showMessage('Prototipo: la autenticación todavía no está conectada.');
        return;
      }

      await onSubmit(_emailController.text.trim(), _passwordController.text);
    } catch (_) {
      if (!mounted) {
        return;
      }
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
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildTopBar(context),
                        const SizedBox(height: 26),
                        _buildHeadline(context),
                        const SizedBox(height: 30),
                        _buildForm(context),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        IconButton.outlined(
          onPressed: _handleBack,
          tooltip: 'Volver',
          icon: const Icon(Icons.arrow_back, size: 18),
          style: IconButton.styleFrom(
            foregroundColor: colors.onSurface,
            side: BorderSide(color: colors.outlineVariant),
            minimumSize: const Size(44, 44),
            shape: const CircleBorder(),
          ),
        ),
        const Spacer(),
        Text(
          '02 — ACCESO',
          style: theme.textTheme.labelSmall?.copyWith(
            letterSpacing: 2,
            fontWeight: FontWeight.w500,
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildHeadline(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Volvé a '),
              TextSpan(
                text: 'conectar',
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
              const TextSpan(text: '.'),
            ],
          ),
          style: theme.textTheme.displaySmall?.copyWith(
            fontSize: 42,
            height: 0.98,
            letterSpacing: -0.8,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Text(
            'Ingresá con tu correo para retomar tus conexiones y conversaciones.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.55,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Form(
      key: _formKey,
      autovalidateMode: _autovalidate
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildFieldLabel(context, 'CORREO ELECTRÓNICO'),
            const SizedBox(height: 8),
            TextFormField(
              key: const Key('login_email'),
              controller: _emailController,
              enabled: !_submitting,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              enableSuggestions: false,
              style: theme.textTheme.bodyLarge,
              decoration: _inputDecoration(
                context,
                hintText: 'nombre@correo.com',
              ),
              validator: _validateEmail,
              onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            const SizedBox(height: 18),
            _buildFieldLabel(context, 'CONTRASEÑA'),
            const SizedBox(height: 8),
            TextFormField(
              key: const Key('login_password'),
              controller: _passwordController,
              focusNode: _passwordFocus,
              enabled: !_submitting,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              style: theme.textTheme.bodyLarge,
              decoration: _inputDecoration(context, hintText: 'Tu contraseña')
                  .copyWith(
                    suffixIcon: IconButton(
                      onPressed: _submitting ? null : _togglePasswordVisibility,
                      tooltip: _obscurePassword
                          ? 'Mostrar contraseña'
                          : 'Ocultar contraseña',
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              validator: _validatePassword,
              onFieldSubmitted: (_) => _submit(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _submitting ? null : _handleForgotPassword,
                style: TextButton.styleFrom(
                  foregroundColor: colors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 10,
                  ),
                  minimumSize: const Size(0, 44),
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 12.5,
                  ),
                ),
                child: const Text('¿Olvidaste tu contraseña?'),
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 54,
              child: FilledButton(
                key: const Key('login_submit'),
                onPressed: _submitting ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  disabledBackgroundColor: colors.primary.withValues(
                    alpha: 0.9,
                  ),
                  disabledForegroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2),
                  ),
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 14.5,
                  ),
                ),
                child: _submitting
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.onPrimary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text('Ingresando…'),
                        ],
                      )
                    : const Text('Ingresar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '¿No tenés cuenta?',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              TextButton(
                onPressed: _submitting ? null : _handleCreateAccount,
                style: TextButton.styleFrom(
                  foregroundColor: colors.onSurface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 8,
                  ),
                  minimumSize: const Size(0, 44),
                  textStyle: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Crear cuenta'),
              ),
            ],
          ),
          if (widget.showPrototypeNote)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'PROTOTIPO · SIN AUTENTICACIÓN REAL',
                style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.4,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(BuildContext context, String text) {
    final theme = Theme.of(context);

    return Text(
      text,
      style: theme.textTheme.labelSmall?.copyWith(
        letterSpacing: 1.6,
        fontWeight: FontWeight.w500,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String hintText,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return InputDecoration(
      hintText: hintText,
      hintStyle: theme.textTheme.bodyLarge?.copyWith(
        color: colors.onSurfaceVariant,
      ),
      filled: true,
      fillColor: colors.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: _inputBorder(colors.outline),
      enabledBorder: _inputBorder(colors.outline),
      focusedBorder: _inputBorder(colors.primary, width: 1.5),
      errorBorder: _inputBorder(colors.error),
      focusedErrorBorder: _inputBorder(colors.error, width: 1.5),
      errorMaxLines: 2,
      errorStyle: theme.textTheme.bodySmall?.copyWith(color: colors.error),
    );
  }

  OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(2),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
