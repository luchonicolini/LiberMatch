import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/widgets/editorial_pressable.dart';
import '../../../shared/widgets/libermatch_logo.dart';
import '../../safety/presentation/widgets/legal_document_sheet.dart';
import 'widgets/auth_motion.dart';

/// Editorial cover for ACC-01 (Bienvenida).
///
/// The screen reads as a magazine cover: a warm full-bleed image with a
/// discreet wordmark, a monospaced index that ties it to the numbered auth
/// screens, one large brand headline and a single primary action. Signing in
/// stays as a secondary text action so the two paths do not compete.
class WelcomePage extends StatefulWidget {
  const WelcomePage({
    required this.onSignIn,
    required this.onCreateAccount,
    super.key,
  });

  final VoidCallback onSignIn;
  final VoidCallback onCreateAccount;

  /// Interim visual. The layout is asset-agnostic: replace this single value
  /// with the approved editorial photograph when the licensed asset lands.
  static const String coverAsset = 'assets/branding/welcome_hero.jpg';

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _coverReveal;
  late final Animation<double> _copyReveal;
  late final Animation<double> _actionsReveal;

  bool _entryStarted = false;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: AppMotion.pageTransition,
    );
    _coverReveal = _reveal(0, 0.5);
    _copyReveal = _reveal(0.14, 0.74);
    _actionsReveal = _reveal(0.3, 0.96);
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.warmPaper,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.warmPaper,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final heroHeight = (constraints.maxHeight * 0.38)
                .clamp(240.0, 360.0)
                .toDouble();

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthReveal(
                        animation: _coverReveal,
                        beginOffset: Offset.zero,
                        child: _WelcomeCover(
                          height: heroHeight,
                          asset: WelcomePage.coverAsset,
                        ),
                      ),
                      AuthReveal(
                        animation: _copyReveal,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.sm,
                            AppSpacing.lg,
                            0,
                          ),
                          child: _buildCopy(theme),
                        ),
                      ),
                      const Spacer(),
                      AuthReveal(
                        animation: _actionsReveal,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.lg,
                            AppSpacing.lg,
                            AppSpacing.sm,
                          ),
                          child: _buildActions(theme),
                        ),
                      ),
                      const _WelcomeLegalFooter(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCopy(ThemeData theme) {
    final mutedInk = AppColors.ink.withValues(alpha: 0.55);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '01',
              style: AppTypography.mono(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: mutedInk,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              width: 28,
              height: 1,
              color: AppColors.ink.withValues(alpha: 0.24),
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                'BIENVENIDA',
                style: AppTypography.mono(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.8,
                  color: mutedInk,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          header: true,
          child: Text(
            'Conectar desde\nlo que nos une.',
            style: theme.textTheme.displaySmall?.copyWith(
              color: AppColors.ink,
              height: 1.02,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Conocé personas que comparten lo que te importa.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.ink.withValues(alpha: 0.72),
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildActions(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthPrimaryButton(
          key: const Key('welcome_create_account'),
          label: 'Crear cuenta',
          loadingLabel: 'Creando cuenta…',
          loading: false,
          onPressed: widget.onCreateAccount,
        ),
        const SizedBox(height: AppSpacing.xs),
        EditorialPressable(
          key: const Key('welcome_sign_in'),
          semanticLabel: 'Ya tengo cuenta, ingresar',
          haptic: EditorialHaptic.selection,
          borderRadius: BorderRadius.circular(999),
          minSize: const Size(0, 52),
          onPressed: widget.onSignIn,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 14,
            ),
            child: ExcludeSemantics(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '¿Ya tenés cuenta?  ',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.ink.withValues(alpha: 0.66),
                      ),
                    ),
                    TextSpan(
                      text: 'Ingresá',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.ink.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Full-bleed cover that dissolves into the paper background at the top and
/// bottom, so the screen reads as one continuous editorial surface.
class _WelcomeCover extends StatelessWidget {
  const _WelcomeCover({required this.height, required this.asset});

  final double height;
  final String asset;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      image: true,
      label:
          'Imagen editorial de dos personas compartiendo una conversación en LiberMatch',
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              asset,
              fit: BoxFit.cover,
              alignment: const Alignment(0.28, -0.08),
              excludeFromSemantics: true,
              errorBuilder: (context, _, _) => ColoredBox(
                color: AppColors.lavender.withValues(alpha: 0.28),
                child: const Center(child: LiberMatchLogo(size: 72)),
              ),
            ),
            // Soft paper veil under the status bar and wordmark.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 148,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.warmPaper.withValues(alpha: 0.96),
                        AppColors.warmPaper.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Dissolve the image into the paper where the copy begins.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: height * 0.52,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.warmPaper.withValues(alpha: 0),
                        AppColors.warmPaper.withValues(alpha: 0.88),
                        AppColors.warmPaper,
                      ],
                      stops: const [0, 0.66, 1],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: Row(
                    children: [
                      const LiberMatchLogo(size: 26, borderRadius: 7),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          'LIBERMATCH',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.mono(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2.2,
                            color: AppColors.ink.withValues(alpha: 0.82),
                          ),
                        ),
                      ),
                    ],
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

/// Discreet legal strip: age notice plus the two documents that already exist
/// in the product, so the welcome screen does not duplicate the terms
/// acceptance that belongs to account creation.
class _WelcomeLegalFooter extends StatelessWidget {
  const _WelcomeLegalFooter();

  @override
  Widget build(BuildContext context) {
    final mutedInk = AppColors.ink.withValues(alpha: 0.68);

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.ink.withValues(alpha: 0.1)),
        ),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Semantics(
              label: 'Solo para mayores de 18 años',
              excludeSemantics: true,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.ink.withValues(alpha: 0.22),
                  ),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '+18',
                  style: AppTypography.mono(
                    fontSize: 10,
                    letterSpacing: 0.6,
                    color: mutedInk,
                  ),
                ),
              ),
            ),
          ),
          ExcludeSemantics(
            child: Text('·', style: TextStyle(color: mutedInk)),
          ),
          _LegalLink(
            key: const Key('welcome_terms'),
            label: 'Términos',
            type: LegalDocumentType.termsOfUse,
          ),
          ExcludeSemantics(
            child: Text('·', style: TextStyle(color: mutedInk)),
          ),
          _LegalLink(
            key: const Key('welcome_privacy'),
            label: 'Privacidad',
            type: LegalDocumentType.privacyPolicy,
          ),
        ],
      ),
    );
  }
}

class _LegalLink extends StatelessWidget {
  const _LegalLink({required this.label, required this.type, super.key});

  final String label;
  final LegalDocumentType type;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return EditorialPressable(
      semanticLabel: 'Leer $label',
      haptic: EditorialHaptic.selection,
      borderRadius: BorderRadius.circular(8),
      minSize: const Size(48, 44),
      onPressed: () => LegalDocumentSheet.show(context, type),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: ExcludeSemantics(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.ink.withValues(alpha: 0.78),
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.ink.withValues(alpha: 0.35),
            ),
          ),
        ),
      ),
    );
  }
}
