import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/editorial_pressable.dart';
import '../../safety/presentation/widgets/legal_document_sheet.dart';
import '../data/auth_repository.dart';
import 'widgets/auth_editorial_widgets.dart';

/// Editorial registration screen (ACC-02) with deep-violet split header and
/// rounded warm-paper form sheet.
class RegisterPage extends StatefulWidget {
  const RegisterPage({
    super.key,
    this.onSubmit,
    this.onGoogleSignIn,
    this.onSignIn,
    this.onBack,
  });

  /// Called with trimmed email and raw password after validation.
  final Future<void> Function(String email, String password)? onSubmit;

  /// Called when the user registers via Google Sign-In.
  final Future<void> Function()? onGoogleSignIn;

  /// Navigates back to the login screen.
  final VoidCallback? onSignIn;

  /// Optional back action.
  final VoidCallback? onBack;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const int _minPasswordLength = 8;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _obscurePassword = true;
  bool _acceptedTerms = false;
  bool _showTermsError = false;
  bool _autovalidate = false;
  bool _submitting = false;
  bool _googleSubmitting = false;

  bool get _busy => _submitting || _googleSubmitting;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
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
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Creá una contraseña.';
    }
    if (password.length < _minPasswordLength) {
      return 'Usá al menos $_minPasswordLength caracteres.';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Repetí tu contraseña.';
    }
    if (value != _passwordController.text) {
      return 'Las contraseñas no coinciden.';
    }
    return null;
  }

  Future<void> _handleGoogleSignIn() async {
    if (_busy) return;
    if (!_acceptedTerms) {
      setState(() => _showTermsError = true);
      return;
    }

    setState(() => _googleSubmitting = true);
    try {
      final onGoogleSignIn = widget.onGoogleSignIn;
      if (onGoogleSignIn == null) {
        if (!mounted) return;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text('Google Auth: listo para conectar con Supabase.'),
          ),
        );
        return;
      }
      await onGoogleSignIn();
    } on AuthCancelledException {
      return;
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('No pudimos continuar con Google. Intentá de nuevo.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _googleSubmitting = false);
      }
    }
  }

  Future<void> _submit() async {
    if (_busy) return;

    setState(() {
      _autovalidate = true;
      _showTermsError = !_acceptedTerms;
    });

    final form = _formKey.currentState;
    if (form == null || !form.validate() || !_acceptedTerms) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);

    try {
      final onSubmit = widget.onSubmit;
      if (onSubmit == null) {
        if (!mounted) return;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text('Prototipo: el registro todavía no está conectado.'),
          ),
        );
        return;
      }
      await onSubmit(_emailController.text.trim(), _passwordController.text);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('No pudimos crear la cuenta. Intentá de nuevo.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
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
                  AuthSplitHeader(
                    title: 'Crear cuenta',
                    subtitle:
                        'Sumate en menos de un minuto. Exclusivo para mayores de 18 años.',
                    onBack:
                        widget.onBack ?? () => Navigator.of(context).maybePop(),
                    trailingActionLabel: 'Ingresar',
                    trailingActionKey: const Key('register_sign_in'),
                    onTrailingAction: _busy
                        ? null
                        : (widget.onSignIn ??
                              () => Navigator.of(context).maybePop()),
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
                        _buildForm(context),
                        const SizedBox(height: AppSpacing.lg),
                        const AuthSectionDivider(label: 'o'),
                        const SizedBox(height: AppSpacing.lg),
                        GoogleSignInButton(
                          key: const Key('register_google_button'),
                          loading: _googleSubmitting,
                          onPressed: _busy ? null : _handleGoogleSignIn,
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
              key: const Key('register_email'),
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
              key: const Key('register_password'),
              controller: _passwordController,
              focusNode: _passwordFocus,
              enabled: !_busy,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              style: theme.textTheme.bodyLarge,
              decoration:
                  authInputDecoration(
                    context,
                    hintText: 'Contraseña (mín. 8 caracteres)',
                  ).copyWith(
                    suffixIcon: IconButton(
                      onPressed: _busy
                          ? null
                          : () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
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
              onFieldSubmitted: (_) => _confirmFocus.requestFocus(),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('register_confirm_password'),
              controller: _confirmController,
              focusNode: _confirmFocus,
              enabled: !_busy,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              style: theme.textTheme.bodyLarge,
              decoration: authInputDecoration(
                context,
                hintText: 'Confirmar contraseña',
              ),
              validator: _validateConfirmPassword,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSpacing.md),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _busy
                  ? null
                  : () {
                      setState(() {
                        _acceptedTerms = !_acceptedTerms;
                        if (_acceptedTerms) {
                          _showTermsError = false;
                        }
                      });
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      key: const Key('register_terms_checkbox'),
                      value: _acceptedTerms,
                      activeColor: AppColors.deepViolet,
                      onChanged: _busy
                          ? null
                          : (value) {
                              setState(() {
                                _acceptedTerms = value ?? false;
                                if (_acceptedTerms) {
                                  _showTermsError = false;
                                }
                              });
                            },
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          'Acepto los Términos de uso y la Política de privacidad, y confirmo que soy mayor de 18 años.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.ink.withValues(alpha: 0.78),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_showTermsError) ...[
              const SizedBox(height: 4),
              Text(
                'Debés aceptar los Términos y Política de privacidad para continuar.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.passCoral,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: 4,
              children: [
                TextButton(
                  key: const Key('register_open_terms'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  onPressed: () => LegalDocumentSheet.show(
                    context,
                    LegalDocumentType.termsOfUse,
                  ),
                  child: const Text('Leer Términos de uso'),
                ),
                TextButton(
                  key: const Key('register_open_privacy'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  onPressed: () => LegalDocumentSheet.show(
                    context,
                    LegalDocumentType.privacyPolicy,
                  ),
                  child: const Text('Leer Política de privacidad'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            EditorialPressable(
              key: const Key('register_submit'),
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
                            'Creando cuenta…',
                            style: TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        'Crear cuenta',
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
