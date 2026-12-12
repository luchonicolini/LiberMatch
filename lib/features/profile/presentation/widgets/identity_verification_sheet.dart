import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../data/supabase_verification_repository.dart';
import 'selfie_verification_camera_page.dart';

/// Editorial sheet to check identity verification status and submit a private
/// verification selfie stored in `verification-selfies`.
class IdentityVerificationSheet extends ConsumerStatefulWidget {
  const IdentityVerificationSheet({super.key});

  @override
  ConsumerState<IdentityVerificationSheet> createState() =>
      _IdentityVerificationSheetState();
}

class _IdentityVerificationSheetState
    extends ConsumerState<IdentityVerificationSheet> {
  VerificationStatus _status = VerificationStatus.unverified;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final repo = ref.read(supabaseVerificationRepositoryProvider);
    if (repo == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final status = await repo.fetchStatus();
      if (mounted) {
        setState(() {
          _status = status;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'No pudimos consultar tu estado de verificación.';
        });
      }
    }
  }

  Future<void> _captureAndSubmit() async {
    if (_submitting) return;
    final repo = ref.read(supabaseVerificationRepositoryProvider);
    if (repo == null) {
      setState(() {
        _error =
            'La verificación con selfie requiere conexión con el servidor.';
      });
      return;
    }

    setState(() {
      _error = null;
    });

    final bytes = await Navigator.of(context).push<Uint8List>(
      MaterialPageRoute<Uint8List>(
        builder: (_) => const SelfieVerificationCameraPage(),
      ),
    );

    if (bytes == null || !mounted) return;

    setState(() => _submitting = true);
    try {
      await repo.submitSelfie(bytes: bytes);
      if (!mounted) return;
      setState(() {
        _status = VerificationStatus.pendingReview;
        _submitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selfie enviada. Tu verificación está en revisión.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = 'No pudimos enviar tu selfie. Intentá de nuevo.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.warmPaper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: _loading
              ? const SizedBox(
                  height: 180,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.deepViolet,
                    ),
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.ink.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Verificación de perfil',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Cerrar',
                          onPressed: _submitting
                              ? null
                              : () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _StatusCard(status: _status),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Tu selfie se guarda de forma privada solo para validar que sos la persona de tus fotos. Nunca se publica en tu perfil.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.ink.withValues(alpha: 0.72),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        _error!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.passCoral,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    if (_status != VerificationStatus.verified)
                      FilledButton.icon(
                        onPressed: _submitting ? null : _captureAndSubmit,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.deepViolet,
                          foregroundColor: AppColors.white,
                          minimumSize: const Size.fromHeight(48),
                          shape: const StadiumBorder(),
                        ),
                        icon: _submitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              )
                            : const Icon(Icons.camera_alt_outlined),
                        label: Text(
                          _submitting
                              ? 'Enviando selfie...'
                              : _status == VerificationStatus.pendingReview
                              ? 'Enviar nueva selfie'
                              : 'Tomar selfie para verificar',
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status});

  final VerificationStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final (icon, color, title, subtitle) = switch (status) {
      VerificationStatus.verified => (
        Icons.verified_rounded,
        AppColors.verifiedBlue,
        'Perfil verificado',
        'Tu identidad fue confirmada y tu insignia está activa.',
      ),
      VerificationStatus.pendingReview => (
        Icons.hourglass_top_rounded,
        AppColors.deepViolet,
        'En revisión',
        'Recibimos tu selfie. La validación se actualiza desde el servidor.',
      ),
      VerificationStatus.unverified => (
        Icons.verified_user_outlined,
        AppColors.ink,
        'Sin verificar',
        'Sumá la insignia de perfil verificado con una selfie rápida.',
      ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.68),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
