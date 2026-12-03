import '../../onboarding/domain/entities/onboarding_profile.dart';

enum ProfileCompletionTarget { photos, editProfile }

/// Real profile completion calculator based on persisted/drafted required fields
/// (`docs/MI_ESPACIO_IA.md` §4). Optional fields never penalize completion.
class ProfileCompletion {
  const ProfileCompletion._({
    required this.completedCount,
    required this.totalCount,
    required this.missingHint,
    required this.nextTarget,
  });

  final int completedCount;
  final int totalCount;
  final String? missingHint;
  final ProfileCompletionTarget nextTarget;

  bool get isComplete => completedCount >= totalCount;

  int get percent => ((completedCount / totalCount) * 100).round();

  static ProfileCompletion evaluate(OnboardingProfile profile) {
    final hasName = profile.name.trim().length >= 2;
    final hasPhoto =
        profile.photoSlots.isNotEmpty || profile.photoLabels.isNotEmpty;
    final hasBio = profile.bio.trim().isNotEmpty;
    final hasIntention = profile.intentions.isNotEmpty;
    final hasCity = profile.city.trim().length >= 2;
    final hasInterests = profile.interests.length >= 2;

    var count = 0;
    if (hasName) count++;
    if (hasPhoto) count++;
    if (hasBio) count++;
    if (hasIntention) count++;
    if (hasCity) count++;
    if (hasInterests) count++;

    String? hint;
    var target = ProfileCompletionTarget.editProfile;

    if (!hasPhoto) {
      hint = 'Sumá al menos 1 foto para que tu perfil se pueda mostrar.';
      target = ProfileCompletionTarget.photos;
    } else if (!hasBio) {
      hint = 'Escribí una bio breve para contar quién sos.';
    } else if (!hasInterests) {
      hint = 'Elegí al menos 2 intereses para mejorar tus afinidades.';
    } else if (!hasName) {
      hint = 'Agregá tu nombre visible.';
    } else if (!hasIntention) {
      hint = 'Indicá qué tipo de vínculo estás buscando.';
    } else if (!hasCity) {
      hint = 'Indicá tu ciudad o zona general.';
    }

    return ProfileCompletion._(
      completedCount: count,
      totalCount: 6,
      missingHint: hint,
      nextTarget: target,
    );
  }
}
