import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../shared/widgets/editorial_pressable.dart';
import '../../domain/entities/discovery_profile.dart';
import '../widgets/discovery_action_bar.dart';
import '../widgets/discovery_badges.dart';

/// Full editorial profile view ("Ver historia completa") opened from the
/// Discovery card with shared-portrait Hero continuity and elastic stretch.
class DiscoveryProfileDetailPage extends StatelessWidget {
  const DiscoveryProfileDetailPage({
    required this.profile,
    required this.counterLabel,
    required this.onPass,
    required this.onConnect,
    this.initialPhotoIndex = 0,
    super.key,
  });

  final DiscoveryProfile profile;
  final int initialPhotoIndex;
  final String counterLabel;
  final VoidCallback onPass;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final safeIndex = initialPhotoIndex.clamp(0, profile.photos.length - 1);
    final heroPhoto = profile.photos[safeIndex];

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverAppBar(
                expandedHeight: 440,
                stretch: true,
                pinned: false,
                automaticallyImplyLeading: false,
                backgroundColor: AppColors.deepViolet,
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'discovery-portrait-${profile.id}',
                        child: EditorialPortraitBackdrop(photo: heroPhoto),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.42, 1.0],
                            colors: [
                              Colors.transparent,
                              AppColors.ink.withValues(alpha: 0.78),
                            ],
                          ),
                        ),
                      ),
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              EditorialGlassIconButton(
                                icon: Icons.chevron_left,
                                semanticLabel: 'Volver',
                                iconSize: 26,
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: DailyCounterPill(label: counterLabel),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: AppSpacing.lg,
                        right: AppSpacing.lg,
                        bottom: 44,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${profile.name} ${profile.age}',
                              style: theme.textTheme.displaySmall?.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              profile.locationLabel,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.white.withValues(alpha: 0.92),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: const Offset(0, -24),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.warmPaper,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.md,
                      124,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: profile.intentions.asMap().entries.map((
                            entry,
                          ) {
                            final isPrimary = entry.key == 0;
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isPrimary
                                    ? AppColors.deepViolet
                                    : AppColors.lavender.withValues(
                                        alpha: 0.25,
                                      ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                entry.value.label,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontSize: 13,
                                  color: isPrimary
                                      ? AppColors.white
                                      : AppColors.ink,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        if (profile.isFounderGold || profile.isVerified) ...[
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.md,
                            runSpacing: AppSpacing.sm,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (profile.isFounderGold)
                                const FounderGoldBadge(),
                              if (profile.isVerified)
                                const VerifiedAccountBadge(showLabel: true),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        _EditorialSectionCard(
                          indexLabel: '01',
                          title: 'Sobre mí',
                          body: profile.fullBio,
                        ),
                        if (profile.promptQuestion != null &&
                            profile.promptAnswer != null) ...[
                          const SizedBox(height: AppSpacing.md),
                          _EditorialPromptCard(
                            indexLabel: '02',
                            question: profile.promptQuestion!,
                            answer: profile.promptAnswer!,
                          ),
                        ],
                        if (profile.interests.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: AppColors.ink.withValues(alpha: 0.06),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      '03',
                                      style: AppTypography.mono(
                                        fontSize: 11,
                                        color: AppColors.deepViolet.withValues(
                                          alpha: 0.65,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Intereses',
                                      style: theme.textTheme.labelLarge
                                          ?.copyWith(
                                            color: AppColors.deepViolet,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.sm,
                                  children: profile.interests
                                      .map(
                                        (interest) => Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 7,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.warmPaper,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            interest,
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  color: AppColors.ink,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        Center(
                          child: EditorialPressable(
                            haptic: EditorialHaptic.selection,
                            minSize: const Size(48, 48),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'El flujo de reporte y bloqueo se habilitará '
                                    'en el módulo de seguridad.',
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.flag_outlined,
                                    size: 17,
                                    color: AppColors.ink.withValues(
                                      alpha: 0.65,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Reportar o bloquear perfil',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: AppColors.ink.withValues(
                                        alpha: 0.65,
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
                ),
              ),
            ],
          ),
          Positioned(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.md,
            child: SafeArea(
              top: false,
              child: DiscoveryActionBar(
                variant: DiscoveryActionBarVariant.floatingSheet,
                onPass: () {
                  Navigator.of(context).pop();
                  onPass();
                },
                onConnect: () {
                  Navigator.of(context).pop();
                  onConnect();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorialSectionCard extends StatelessWidget {
  const _EditorialSectionCard({
    required this.indexLabel,
    required this.title,
    required this.body,
  });

  final String indexLabel;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                indexLabel,
                style: AppTypography.mono(
                  fontSize: 11,
                  color: AppColors.deepViolet.withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.deepViolet,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            body,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.ink,
              height: 1.54,
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorialPromptCard extends StatelessWidget {
  const _EditorialPromptCard({
    required this.indexLabel,
    required this.question,
    required this.answer,
  });

  final String indexLabel;
  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.lavender.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            indexLabel,
            style: AppTypography.mono(
              fontSize: 11,
              color: AppColors.deepViolet.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            question,
            style: AppTypography.editorialItalic(
              fontSize: 24,
              color: AppColors.deepViolet,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            answer,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.ink,
              height: 1.52,
            ),
          ),
        ],
      ),
    );
  }
}
