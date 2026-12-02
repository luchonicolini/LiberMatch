import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/editorial_pressable.dart';
import '../../../onboarding/domain/entities/onboarding_profile.dart';

/// Editorial preview of how other community members see the user's profile.
///
/// Read-only. Shows only fields the public profile can display, never birth
/// date, distance preferences, `looking_for`, consents, or account data.
class ProfilePreviewSheet extends StatelessWidget {
  const ProfilePreviewSheet({super.key, required this.profile});

  final OnboardingProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasProfile = profile.name.trim().length >= 2;
    final displayName = hasProfile ? profile.name.trim() : 'Tu perfil';
    final age = _computeAge(profile.birthDate);
    final city = profile.city.trim();
    final primarySlot = profile.photoSlots.isNotEmpty
        ? profile.photoSlots.first
        : null;
    final pendingPhoto = primarySlot?.isPendingReview ?? false;
    final bio = profile.bio.trim();
    final intentionLabel = profile.intentions.isNotEmpty
        ? profile.intentions.first.label
        : null;

    final habits = <String>[
      if (profile.exerciseHabit != null) 'Entreno: ${profile.exerciseHabit}',
      if (profile.petsHabit != null) 'Mascotas: ${profile.petsHabit}',
      if (profile.drinkHabit != null) 'Bebida: ${profile.drinkHabit}',
      if (profile.smokeHabit != null) 'Tabaco: ${profile.smokeHabit}',
    ];

    final hasAnyContent =
        bio.isNotEmpty ||
        profile.promptAnswer.trim().isNotEmpty ||
        habits.isNotEmpty ||
        profile.interests.isNotEmpty ||
        intentionLabel != null;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        decoration: const BoxDecoration(
          color: AppColors.warmPaper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.ink.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Así te ven en LiberMatch',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  EditorialPressable(
                    semanticLabel: 'Cerrar vista previa',
                    haptic: EditorialHaptic.selection,
                    borderRadius: BorderRadius.circular(999),
                    minSize: const Size(48, 48),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Icon(
                      Icons.close_rounded,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 220,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.terracotta, AppColors.lavender],
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (primarySlot != null &&
                              primarySlot.hasVisualMedia &&
                              !pendingPhoto) ...[
                            _PreviewHeroBackground(slot: primarySlot),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    AppColors.ink.withValues(alpha: 0.12),
                                    AppColors.ink.withValues(alpha: 0.68),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Wrap(
                                  spacing: AppSpacing.xs,
                                  runSpacing: AppSpacing.xs,
                                  children: [
                                    if (profile.photoSlots.isNotEmpty)
                                      _PreviewHeroBadge(
                                        label:
                                            '${profile.photoSlots.length} foto${profile.photoSlots.length == 1 ? '' : 's'}',
                                      ),
                                    if (pendingPhoto)
                                      const _PreviewHeroBadge(
                                        label: 'Foto en revisión',
                                      ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      age != null
                                          ? '$displayName, $age'
                                          : displayName,
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                            color: AppColors.white,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    if (city.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        city,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: AppColors.white.withValues(
                                                alpha: 0.92,
                                              ),
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (!hasAnyContent)
                      _PreviewSectionCard(
                        title: 'Tu perfil todavía no está listo',
                        child: Text(
                          hasProfile
                              ? 'Sumá una presentación, tus intereses y una foto '
                                    'para que la comunidad pueda conocerte.'
                              : 'Completá tu nombre, tu presentación y al menos '
                                    'una foto para que la comunidad pueda conocerte.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    if (intentionLabel != null ||
                        profile.educationOrOccupation.trim().isNotEmpty) ...[
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          if (intentionLabel != null)
                            _PreviewPill(
                              label: intentionLabel,
                              highlighted: true,
                            ),
                          if (profile.educationOrOccupation.trim().isNotEmpty)
                            _PreviewPill(
                              label: profile.educationOrOccupation.trim(),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    if (bio.isNotEmpty) ...[
                      _PreviewSectionCard(
                        title: 'Sobre mí',
                        child: Text(
                          bio,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (profile.promptAnswer.trim().isNotEmpty) ...[
                      _PreviewSectionCard(
                        title: profile.promptQuestion,
                        child: Text(
                          profile.promptAnswer.trim(),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (habits.isNotEmpty) ...[
                      _PreviewSectionCard(
                        title: 'Hábitos',
                        child: Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: habits
                              .map((h) => _PreviewPill(label: h))
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (profile.interests.isNotEmpty) ...[
                      _PreviewSectionCard(
                        title: 'Intereses',
                        child: Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: profile.interests
                              .map((i) => _PreviewPill(label: i))
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

int? _computeAge(DateTime? birthDate) {
  if (birthDate == null) return null;
  final now = DateTime.now();
  var age = now.year - birthDate.year;
  final hadBirthday =
      now.month > birthDate.month ||
      (now.month == birthDate.month && now.day >= birthDate.day);
  if (!hadBirthday) age--;
  return age;
}

class _PreviewSectionCard extends StatelessWidget {
  const _PreviewSectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.ink.withValues(alpha: 0.62),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

class _PreviewHeroBadge extends StatelessWidget {
  const _PreviewHeroBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.ink,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PreviewHeroBackground extends StatelessWidget {
  const _PreviewHeroBackground({required this.slot});

  final ProfilePhotoSlot slot;

  @override
  Widget build(BuildContext context) {
    final bytes = slot.bytes;
    if (bytes != null && bytes.isNotEmpty) {
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
    }

    final signedUrl = slot.signedUrl;
    if (signedUrl != null && signedUrl.isNotEmpty) {
      return Image.network(
        signedUrl,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
    }

    return const SizedBox.shrink();
  }
}

class _PreviewPill extends StatelessWidget {
  const _PreviewPill({required this.label, this.highlighted = false});

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.deepViolet
            : AppColors.lavender.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: highlighted ? AppColors.white : AppColors.ink,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
