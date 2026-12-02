import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/widgets/editorial_pressable.dart';
import '../../../shared/widgets/libermatch_logo.dart';
import '../../safety/presentation/widgets/legal_document_sheet.dart';

/// Editorial Welcome screen (ACC-01).
///
/// A single full-bleed illustration, one brand headline and one primary
/// action. Signing in stays available as a secondary text action so the two
/// paths no longer compete for attention.
class WelcomePage extends StatelessWidget {
  const WelcomePage({
    required this.onSignIn,
    required this.onCreateAccount,
    super.key,
  });

  final VoidCallback onSignIn;
  final VoidCallback onCreateAccount;

  static const String _heroAsset = 'assets/branding/welcome_hero.jpg';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final heroHeight = (constraints.maxHeight * 0.36)
                .clamp(200.0, 320.0)
                .toDouble();

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _WelcomeHero(height: heroHeight),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.lg,
                          AppSpacing.lg,
                          0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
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
                              'Una comunidad para conocer personas con afinidades compartidas.',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: AppColors.ink.withValues(alpha: 0.72),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.xl,
                          AppSpacing.lg,
                          AppSpacing.sm,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            EditorialPressable(
                              key: const Key('welcome_create_account'),
                              semanticLabel: 'Crear cuenta',
                              haptic: EditorialHaptic.medium,
                              borderRadius: BorderRadius.circular(999),
                              minSize: const Size(0, 56),
                              onPressed: onCreateAccount,
                              child: Container(
                                constraints: const BoxConstraints(
                                  minHeight: 56,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: 14,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColors.deepViolet,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: ExcludeSemantics(
                                  child: Text(
                                    'Crear cuenta',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          color: AppColors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            EditorialPressable(
                              key: const Key('welcome_sign_in'),
                              semanticLabel: 'Ya tengo cuenta, ingresar',
                              haptic: EditorialHaptic.selection,
                              borderRadius: BorderRadius.circular(999),
                              minSize: const Size(0, 52),
                              onPressed: onSignIn,
                              child: Container(
                                constraints: const BoxConstraints(
                                  minHeight: 52,
                                ),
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
                                          text: 'Ya tengo cuenta · ',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: AppColors.ink.withValues(
                                                  alpha: 0.66,
                                                ),
                                              ),
                                        ),
                                        TextSpan(
                                          text: 'Ingresar',
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                                color: AppColors.ink,
                                                fontWeight: FontWeight.w700,
                                                decoration:
                                                    TextDecoration.underline,
                                                decorationColor: AppColors.ink
                                                    .withValues(alpha: 0.4),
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
}

/// Full-bleed top illustration that dissolves into the paper background with
/// no card frame, so the screen reads as one continuous surface.
class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      image: true,
      label:
          'Ilustración editorial de dos personas compartiendo un café en LiberMatch',
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              WelcomePage._heroAsset,
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.2),
              excludeFromSemantics: true,
              errorBuilder: (context, _, _) => ColoredBox(
                color: AppColors.lavender.withValues(alpha: 0.28),
                child: const Center(child: LiberMatchLogo(size: 72)),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: height * 0.42,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.warmPaper.withValues(alpha: 0),
                        AppColors.warmPaper.withValues(alpha: 0.85),
                        AppColors.warmPaper,
                      ],
                      stops: const [0, 0.62, 1],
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
              child: Text(
                'Solo +18',
                style: AppTypography.mono(
                  fontSize: 11,
                  letterSpacing: 0.6,
                  color: mutedInk,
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
