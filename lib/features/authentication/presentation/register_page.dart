import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../safety/presentation/widgets/legal_document_sheet.dart';
import '../data/auth_repository.dart';
import '../domain/password_strength.dart';
import 'widgets/auth_editorial_widgets.dart';
import 'widgets/auth_inline_notice.dart';
import 'widgets/auth_motion.dart';
import 'widgets/auth_step_progress.dart';
import 'widgets/password_strength_meter.dart';

/// Editorial registration screen (ACC-02) with deep-violet split header and
/// rounded warm-paper form sheet.
///
/// The form stays on one scrollable screen so password managers and autofill
/// keep working, while an editorial step indicator and staggered reveals give
/// it a progressive, animated feel.
class RegisterPage extends StatefulWidget {
  const RegisterPage({
    super.key,
    this.onSubmit,
    this.onGoogleSignIn,
    this.onSignIn,
    this.onBack,
    this.initialEmail,
  });

  /// Called with trimmed email and raw password after validation.
  final Future<void> Function(String email, String password)? onSubmit;

  /// Called when the user registers via Google Sign-In.
  final Future<void> Function()? onGoogleSignIn;

  /// Navigates back to the login screen.
  final VoidCallback? onSignIn;

  /// Optional back action.
  final VoidCallback? onBack;

  /// Prefills the email when the person returns to fix a wrong address.
  final String? initialEmail;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with SingleTickerProviderStateMixin {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const int _minPasswordLength = 8;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  late final AnimationController _entryController;
  late final Listenable _formListenable;
  late final Animation<double> _headerReveal;
  late final Animation<double> _progressReveal;
  late final Animation<double> _emailReveal;
  late final Animation<double> _passwordReveal;
  late final Animation<double> _confirmReveal;
  late final Animation<double> _termsReveal;
  late final Animation<double> _legalReveal;
  late final Animation<double> _ctaReveal;
  late final Animation<double> _googleReveal;

  bool _entryStarted = false;
  bool _obscurePassword = true;
  bool _acceptedTerms = false;
  bool _showTermsError = false;
  bool _autovalidate = false;
  bool _submitting = false;
  bool _googleSubmitting = false;
  String? _errorMessage;

  bool get _busy => _submitting || _googleSubmitting;

  bool get _emailValid => _emailPattern.hasMatch(_emailController.text.trim());

  bool get _passwordValid =>
      _passwordController.text.length >= _minPasswordLength;

  bool get _confirmMatches =>
      _confirmController.text.isNotEmpty &&
      _confirmController.text == _passwordController.text;

  /// Sequential progress: a step only counts once every previous step is done.
  /// This avoids lighting up "Cuenta" when only the terms box was checked.
  int get _completedSteps {
    if (!_emailValid) return 0;
    if (!(_passwordValid && _confirmMatches)) return 1;
    if (!_acceptedTerms) return 2;
    return 3;
  }

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(
      text: widget.initialEmail?.trim() ?? '',
    );
    _entryController = AnimationController(
      vsync: this,
      duration: AppMotion.pageTransition,
    );
    _formListenable = Listenable.merge([
      _emailController,
      _passwordController,
      _confirmController,
    ]);
    _headerReveal = _reveal(0, 0.42);
    _progressReveal = _reveal(0.04, 0.46);
    _emailReveal = _reveal(0.08, 0.5);
    _passwordReveal = _reveal(0.16, 0.58);
    _confirmReveal = _reveal(0.24, 0.66);
    _termsReveal = _reveal(0.32, 0.74);
    _legalReveal = _reveal(0.38, 0.8);
    _ctaReveal = _reveal(0.46, 0.9);
    _googleReveal = _reveal(0.54, 1);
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

    setState(() {
      _googleSubmitting = true;
      _errorMessage = null;
    });
    try {
      final onGoogleSignIn = widget.onGoogleSignIn;
      if (onGoogleSignIn == null) {
        if (!mounted) return;
        setState(() {
          _errorMessage =
              'Google no está disponible en este entorno. Probá con tu correo.';
        });
        return;
      }
      await onGoogleSignIn();
    } on AuthCancelledException {
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'No pudimos continuar con Google. Intentá de nuevo o usá tu correo.';
      });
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
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final onSubmit = widget.onSubmit;
      if (onSubmit == null) {
        if (!mounted) return;
        setState(() {
          _errorMessage =
              'El registro no está disponible en este entorno. Intentá más tarde.';
        });
        return;
      }
      await onSubmit(_emailController.text.trim(), _passwordController.text);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'No pudimos crear la cuenta. Revisá tu conexión e intentá de nuevo.';
      });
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
                  AuthReveal(
                    animation: _headerReveal,
                    child: AuthSplitHeader(
                      title: 'Crear cuenta',
                      subtitle:
                          'Sumate en menos de un minuto. Exclusivo para mayores de 18 años.',
                      onBack:
                          widget.onBack ??
                          () => Navigator.of(context).maybePop(),
                      trailingActionLabel: 'Ingresar',
                      trailingActionKey: const Key('register_sign_in'),
                      onTrailingAction: _busy
                          ? null
                          : (widget.onSignIn ??
                                () => Navigator.of(context).maybePop()),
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
                        _buildForm(context),
                        const SizedBox(height: AppSpacing.lg),
                        AuthReveal(
                          animation: _googleReveal,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const AuthSectionDivider(label: 'o'),
                              const SizedBox(height: AppSpacing.lg),
                              GoogleSignInButton(
                                key: const Key('register_google_button'),
                                loading: _googleSubmitting,
                                onPressed: _busy ? null : _handleGoogleSignIn,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              _buildFooter(context),
                            ],
                          ),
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

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);
    final onSignIn = widget.onSignIn ?? () => Navigator.of(context).maybePop();

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '¿Ya tenés cuenta?',
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.ink.withValues(alpha: 0.62),
          ),
        ),
        TextButton(
          key: const Key('register_footer_sign_in'),
          onPressed: _busy ? null : onSignIn,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.deepViolet,
            minimumSize: const Size(48, 44),
            textStyle: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          child: const Text('Ingresá'),
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    final theme = Theme.of(context);
    final errorDuration = AppMotion.resolve(context, AppMotion.fast);

    return Form(
      key: _formKey,
      autovalidateMode: _autovalidate
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthReveal(
              animation: _progressReveal,
              child: AnimatedBuilder(
                animation: _formListenable,
                builder: (context, _) =>
                    AuthStepProgress(completedSteps: _completedSteps),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthReveal(
              animation: _emailReveal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthFieldLabel('Correo electrónico'),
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
                      hintText: 'nombre@correo.com',
                    ),
                    validator: _validateEmail,
                    onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Lo usamos solo para tu cuenta.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.ink.withValues(alpha: 0.58),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthReveal(
              animation: _passwordReveal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthFieldLabel('Contraseña'),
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
                          hintText: 'Mínimo 8 caracteres',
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
                ],
              ),
            ),
            AnimatedBuilder(
              animation: _formListenable,
              builder: (context, _) => PasswordStrengthMeter(
                assessment: assessPassword(_passwordController.text),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthReveal(
              animation: _confirmReveal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthFieldLabel('Confirmar contraseña'),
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
                      hintText: 'Repetí tu contraseña',
                    ),
                    validator: _validateConfirmPassword,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthReveal(
              animation: _termsReveal,
              child: InkWell(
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
            ),
            AnimatedSize(
              duration: errorDuration,
              curve: AppMotion.standardCurve,
              alignment: Alignment.topCenter,
              child: _showTermsError
                  ? Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Debés aceptar los Términos y Política de privacidad para continuar.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.passCoral,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 4),
            AuthReveal(
              animation: _legalReveal,
              child: Wrap(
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
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: AppSpacing.sm),
              AuthInlineNotice(
                key: const Key('register_error'),
                message: _errorMessage!,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            AuthReveal(
              animation: _ctaReveal,
              child: AuthPrimaryButton(
                key: const Key('register_submit'),
                loading: _submitting,
                label: 'Crear cuenta',
                loadingLabel: 'Creando cuenta…',
                onPressed: _busy ? null : _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
