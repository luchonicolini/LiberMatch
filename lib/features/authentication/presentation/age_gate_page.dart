import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/editorial_pressable.dart';
import '../domain/access_state.dart';

/// Editorial 18+ eligibility gate shown after authentication when age has not
/// been confirmed yet (`docs/PRODUCT.md`, `docs/SECURITY.md`).
class AgeGatePage extends StatefulWidget {
  const AgeGatePage({
    required this.onConfirmBirthDate,
    this.onSignOut,
    super.key,
  });

  /// Called with the selected birth date. Should return `true` when eligible.
  final bool Function(DateTime birthDate) onConfirmBirthDate;

  /// Optional sign-out action to return to login.
  final VoidCallback? onSignOut;

  @override
  State<AgeGatePage> createState() => _AgeGatePageState();
}

class _AgeGatePageState extends State<AgeGatePage> {
  final _dayController = TextEditingController();
  final _monthController = TextEditingController();
  final _yearController = TextEditingController();

  String? _errorMessage;

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _submit() {
    final day = int.tryParse(_dayController.text.trim());
    final month = int.tryParse(_monthController.text.trim());
    final year = int.tryParse(_yearController.text.trim());

    if (day == null || month == null || year == null) {
      setState(() {
        _errorMessage = 'Ingresá una fecha de nacimiento válida (DD/MM/AAAA).';
      });
      return;
    }

    if (year < 1900 || month < 1 || month > 12 || day < 1 || day > 31) {
      setState(() {
        _errorMessage = 'Revisá el día, mes y año ingresados.';
      });
      return;
    }

    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      setState(() {
        _errorMessage = 'La fecha ingresada no existe en el calendario.';
      });
      return;
    }

    if (parsed.isAfter(DateTime.now())) {
      setState(() {
        _errorMessage = 'La fecha de nacimiento no puede ser futura.';
      });
      return;
    }

    final eligible = AccessState.isAtLeast18(parsed);
    if (!eligible) {
      setState(() {
        _errorMessage =
            'LiberMatch es exclusiva para personas mayores de 18 años.';
      });
      widget.onConfirmBirthDate(parsed);
      return;
    }

    setState(() => _errorMessage = null);
    widget.onConfirmBirthDate(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.warmPaper,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CONTROL DE ACCESO · +18',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.deepViolet,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Confirmá tu mayoría de edad',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'LiberMatch es una comunidad exclusiva para personas mayores de '
                '18 años. Tu fecha de nacimiento se usa únicamente para validar '
                'tu elegibilidad y no se muestra en tu perfil.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.ink.withValues(alpha: 0.78),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('age_gate_day'),
                      controller: _dayController,
                      keyboardType: TextInputType.number,
                      maxLength: 2,
                      decoration: const InputDecoration(
                        labelText: 'Día',
                        hintText: 'DD',
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextField(
                      key: const Key('age_gate_month'),
                      controller: _monthController,
                      keyboardType: TextInputType.number,
                      maxLength: 2,
                      decoration: const InputDecoration(
                        labelText: 'Mes',
                        hintText: 'MM',
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      key: const Key('age_gate_year'),
                      controller: _yearController,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      decoration: const InputDecoration(
                        labelText: 'Año',
                        hintText: 'AAAA',
                        counterText: '',
                      ),
                    ),
                  ),
                ],
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  liveRegion: true,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.terracotta.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.terracotta),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              EditorialPressable(
                key: const Key('age_gate_submit'),
                haptic: EditorialHaptic.medium,
                borderRadius: BorderRadius.circular(999),
                onPressed: _submit,
                child: Container(
                  width: double.infinity,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.deepViolet,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Continuar',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (widget.onSignOut != null) ...[
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: EditorialPressable(
                    key: const Key('age_gate_sign_out'),
                    minSize: const Size(48, 48),
                    onPressed: widget.onSignOut,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Text(
                        'Volver al inicio de sesión',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.deepViolet,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
