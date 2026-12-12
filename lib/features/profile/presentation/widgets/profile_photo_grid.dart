import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/editorial_network_image.dart';
import '../../../../shared/widgets/editorial_pressable.dart';
import '../../../onboarding/domain/entities/onboarding_profile.dart';
import '../../../onboarding/presentation/state/onboarding_controller.dart';

/// Shared 3x2 editorial photo slot grid used in Onboarding Step 9 and Mi espacio.
///
/// Supports real gallery selection + server-side EXIF-stripped Storage uploads
/// when Supabase is configured, and preserves local slot preview when running
/// offline or in widget tests.
class ProfilePhotoGrid extends ConsumerStatefulWidget {
  const ProfilePhotoGrid({super.key, this.uploadImmediately = false});

  /// When `true` (e.g. in Mi espacio after onboarding is complete), picked
  /// photos are uploaded immediately via the `profile-photos` Edge Function.
  final bool uploadImmediately;

  @override
  ConsumerState<ProfilePhotoGrid> createState() => _ProfilePhotoGridState();
}

class _ProfilePhotoGridState extends ConsumerState<ProfilePhotoGrid> {
  bool _isBusy = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.uploadImmediately) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(onboardingControllerProvider.notifier)
            .refreshOwnRemotePhotos();
      });
    }
  }

  Future<void> _handleAddPhoto() async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(onboardingControllerProvider.notifier)
          .pickAndAddPhoto(uploadImmediately: widget.uploadImmediately);
    } on PlatformException {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'No pudimos abrir la galería. Revisá los permisos de fotos en tu dispositivo.';
      });
    } on StateError catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Ocurrió un problema al cargar la foto. Intentá nuevamente.';
      });
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _handleRemovePhoto(int index) async {
    if (_isBusy) return;
    HapticFeedback.selectionClick();
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(onboardingControllerProvider.notifier)
          .removePhotoSlotAt(index);
    } on StateError catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'No pudimos eliminar la foto en este momento. Intentá nuevamente.';
      });
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = ref.watch(onboardingControllerProvider).profile;
    final photoCount = profile.photoLabels.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(
            children: [
              Icon(
                Icons.drag_indicator_rounded,
                size: 16,
                color: AppColors.ink.withValues(alpha: 0.56),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Mantené presionado para reordenar · Mínimo 1 foto',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.65),
                  ),
                ),
              ),
            ],
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.78,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
          ),
          itemCount: 6,
          itemBuilder: (_, index) {
            final hasPhoto = index < photoCount;
            final slot = index < profile.photoSlots.length
                ? profile.photoSlots[index]
                : null;

            if (hasPhoto) {
              final tile = _FilledPhotoTile(
                label: profile.photoLabels[index],
                slot: slot,
                canDelete: photoCount > 1 && !_isBusy,
                onDelete: () => _handleRemovePhoto(index),
              );

              return DragTarget<int>(
                onWillAcceptWithDetails: (details) =>
                    !_isBusy && details.data != index,
                onAcceptWithDetails: (details) {
                  HapticFeedback.mediumImpact();
                  ref
                      .read(onboardingControllerProvider.notifier)
                      .reorderPhotoSlot(details.data, index);
                },
                builder: (context, candidateData, rejectedData) {
                  final isTargeted = candidateData.isNotEmpty;
                  return LongPressDraggable<int>(
                    data: index,
                    feedback: Material(
                      color: Colors.transparent,
                      child: SizedBox(
                        width: 104,
                        height: 132,
                        child: Opacity(opacity: 0.9, child: tile),
                      ),
                    ),
                    childWhenDragging: Opacity(opacity: 0.35, child: tile),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: isTargeted
                          ? BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.deepViolet,
                                width: 2,
                              ),
                            )
                          : null,
                      child: tile,
                    ),
                  );
                },
              );
            }

            final showSpinnerInThisSlot = _isBusy && index == photoCount;
            return EditorialPressable(
              key: ValueKey<String>('photo-add-slot-$index'),
              semanticLabel: 'Agregar foto en espacio ${index + 1}',
              haptic: EditorialHaptic.selection,
              borderRadius: BorderRadius.circular(18),
              onPressed: _isBusy ? null : _handleAddPhoto,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.lavender.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.deepViolet.withValues(alpha: 0.28),
                  ),
                ),
                child: Center(
                  child: showSpinnerInThisSlot
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.deepViolet,
                            ),
                          ),
                        )
                      : const CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.white,
                          child: Icon(
                            Icons.add_rounded,
                            size: 20,
                            color: AppColors.deepViolet,
                          ),
                        ),
                ),
              ),
            );
          },
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.passCoral.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.passCoral.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 18,
                  color: AppColors.passCoral,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _FilledPhotoTile extends StatelessWidget {
  const _FilledPhotoTile({
    required this.label,
    required this.slot,
    required this.canDelete,
    required this.onDelete,
  });

  final String label;
  final ProfilePhotoSlot? slot;
  final bool canDelete;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasVisual = slot != null && slot!.hasVisualMedia;

    final placeholderBody = Padding(
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.photo_rounded, color: AppColors.deepViolet),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.deepViolet.withValues(alpha: 0.35)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasVisual)
            _SlotVisualImage(slot: slot!, fallback: placeholderBody)
          else
            placeholderBody,
          if (hasVisual)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(8, 16, 8, 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.ink.withValues(alpha: 0.0),
                      AppColors.ink.withValues(alpha: 0.72),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (slot!.isPendingReview)
                      Container(
                        margin: const EdgeInsets.only(bottom: 3),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warmPaper.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'En revisión',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 9.5,
                            color: AppColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10.5,
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (canDelete)
            Positioned(
              top: 4,
              right: 4,
              child: Semantics(
                button: true,
                label: 'Eliminar $label',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onDelete,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.92),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AppColors.passCoral,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SlotVisualImage extends StatelessWidget {
  const _SlotVisualImage({required this.slot, required this.fallback});

  final ProfilePhotoSlot slot;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final bytes = slot.bytes;
    if (bytes != null && bytes.isNotEmpty) {
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    final signedUrl = slot.signedUrl;
    if (signedUrl != null && signedUrl.isNotEmpty) {
      return EditorialNetworkImage(
        url: signedUrl,
        placeholder: fallback,
        errorWidget: fallback,
      );
    }

    return fallback;
  }
}
