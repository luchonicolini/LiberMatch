import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/editorial_pressable.dart';
import '../../domain/entities/report_reason.dart';

/// Opens the editorial safety sheet to report a profile or conversation.
Future<ReportSubmission?> showReportProfileSheet(
  BuildContext context, {
  required String profileName,
}) {
  return showModalBottomSheet<ReportSubmission>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ReportProfileSheet(profileName: profileName),
  );
}

/// Modal bottom sheet with reason selection, optional details, and
/// confirmation state (`docs/PRODUCT.md`, `docs/SECURITY.md`).
class ReportProfileSheet extends StatefulWidget {
  const ReportProfileSheet({required this.profileName, super.key});

  final String profileName;

  @override
  State<ReportProfileSheet> createState() => _ReportProfileSheetState();
}

class _ReportProfileSheetState extends State<ReportProfileSheet> {
  final TextEditingController _detailsController = TextEditingController();

  ReportReason? _selectedReason;
  bool _submitted = false;
  bool _alsoBlock = true;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  void _submitReport() {
    if (_selectedReason == null) return;
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
  }

  void _finish() {
    final reason = _selectedReason;
    if (reason == null) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pop(
      ReportSubmission(
        reason: reason,
        details: _detailsController.text.trim(),
        alsoBlock: _alsoBlock,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.warmPaper,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: _submitted
                ? _buildConfirmation(context, theme)
                : _buildForm(context, theme),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, ThemeData theme) {
    final canSubmit = _selectedReason != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.ink.withValues(alpha: 0.16),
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
                  'Reportar a ${widget.profileName}',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              EditorialPressable(
                key: const Key('report_close_button'),
                semanticLabel: 'Cerrar',
                minSize: const Size(48, 48),
                borderRadius: BorderRadius.circular(999),
                onPressed: () => Navigator.of(context).pop(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.ink.withValues(alpha: 0.08),
                    ),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tu reporte es confidencial. ${widget.profileName} no recibirá ninguna notificación.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.72),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final reason in ReportReason.values) ...[
                  _ReasonOptionTile(
                    reason: reason,
                    selected: _selectedReason == reason,
                    onTap: () => setState(() => _selectedReason = reason),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Detalle adicional (opcional)',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.72),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                TextField(
                  key: const Key('report_details_field'),
                  controller: _detailsController,
                  maxLines: 3,
                  maxLength: 300,
                  decoration: InputDecoration(
                    hintText:
                        'Contanos qué ocurrió para ayudar al equipo de moderación.',
                    filled: true,
                    fillColor: AppColors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: AppColors.ink.withValues(alpha: 0.12),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: AppColors.ink.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: EditorialPressable(
            key: const Key('report_submit_button'),
            haptic: EditorialHaptic.medium,
            borderRadius: BorderRadius.circular(999),
            minSize: const Size(double.infinity, 52),
            onPressed: canSubmit ? _submitReport : null,
            child: Container(
              width: double.infinity,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: canSubmit
                    ? AppColors.passCoral
                    : AppColors.ink.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Enviar reporte',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: canSubmit
                      ? AppColors.white
                      : AppColors.ink.withValues(alpha: 0.45),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmation(BuildContext context, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.deepViolet.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shield_outlined,
              color: AppColors.deepViolet,
              size: 24,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Reporte enviado',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Gracias por cuidar la comunidad. Revisaremos el caso de forma confidencial.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.ink.withValues(alpha: 0.75),
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.ink.withValues(alpha: 0.08)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Bloquear también a ${widget.profileName}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Switch.adaptive(
                  key: const Key('report_also_block_switch'),
                  value: _alsoBlock,
                  activeTrackColor: AppColors.deepViolet,
                  onChanged: (value) => setState(() => _alsoBlock = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          EditorialPressable(
            key: const Key('report_done_button'),
            haptic: EditorialHaptic.medium,
            borderRadius: BorderRadius.circular(999),
            minSize: const Size(double.infinity, 52),
            onPressed: _finish,
            child: Container(
              width: double.infinity,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.deepViolet,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Listo',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReasonOptionTile extends StatelessWidget {
  const _ReasonOptionTile({
    required this.reason,
    required this.selected,
    required this.onTap,
  });

  final ReportReason reason;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return EditorialPressable(
      key: Key('report_reason_${reason.id}'),
      semanticLabel: reason.label,
      selected: selected,
      haptic: EditorialHaptic.selection,
      borderRadius: BorderRadius.circular(16),
      minSize: const Size(double.infinity, 50),
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppColors.deepViolet
                : AppColors.ink.withValues(alpha: 0.08),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                reason.label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.ink,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 20,
              color: selected
                  ? AppColors.deepViolet
                  : AppColors.ink.withValues(alpha: 0.35),
            ),
          ],
        ),
      ),
    );
  }
}
