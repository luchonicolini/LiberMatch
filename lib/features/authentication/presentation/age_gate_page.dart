import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  bool _isUnderageError = false;

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _setError(String message, {bool underage = false}) {
    HapticFeedback.lightImpact();
    setState(() {
      _errorMessage = message;
      _isUnderageError = underage;
    });
  }

  void _clearErrorOnEdit() {
    if (_errorMessage == null) return;
    setState(() {
      _errorMessage = null;
      _isUnderageError = false;
    });
  }

  void _submit() {
    final day = int.tryParse(_dayController.text.trim());
    final month = int.tryParse(_monthController.text.trim());
    final year = int.tryParse(_yearController.text.trim());

    if (day == null || month == null || year == null) {
      _setError('Ingresá una fecha de nacimiento válida (DD/MM/AAAA).');
      return;
    }

    if (year < 1900 || month < 1 || month > 12 || day < 1 || day > 31) {
      _setError('Revisá el día, mes y año ingresados.');
      return;
    }

    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      _setError('La fecha ingresada no existe en el calendario.');
      return;
    }

    if (parsed.isAfter(DateTime.now())) {
      _setError('La fecha de nacimiento no puede ser futura.');
      return;
    }

    final eligible = AccessState.isAtLeast18(parsed);
    if (!eligible) {
      _setError(
        'LiberMatch es exclusiva para personas mayores de 18 años.',
        underage: true,
      );
      widget.onConfirmBirthDate(parsed);
      return;
    }

    _clearErrorOnEdit();
    widget.onConfirmBirthDate(parsed);
  }

  InputDecoration _dateFieldDecoration(String label, String hint) {
    final hasError = _errorMessage != null;
    final baseBorderColor = hasError
        ? AppColors.passCoral.withValues(alpha: 0.7)
        : AppColors.ink.withValues(alpha: 0.14);

    return InputDecoration(
      labelText: label,
      hintText: hint,
      counterText: '',
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: baseBorderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: baseBorderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: hasError ? AppColors.passCoral : AppColors.deepViolet,
          width: 1.5,
        ),
      ),
    );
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
                      onChanged: (_) => _clearErrorOnEdit(),
                      decoration: _dateFieldDecoration('Día', 'DD'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextField(
                      key: const Key('age_gate_month'),
                      controller: _monthController,
                      keyboardType: TextInputType.number,
                      maxLength: 2,
                      onChanged: (_) => _clearErrorOnEdit(),
                      decoration: _dateFieldDecoration('Mes', 'MM'),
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
                      onChanged: (_) => _clearErrorOnEdit(),
                      decoration: _dateFieldDecoration('Año', 'AAAA'),
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: _errorMessage == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Semantics(
                          liveRegion: true,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.passCoral.withValues(
                                  alpha: 0.38,
                                ),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.passCoral.withValues(
                                    alpha: 0.08,
                                  ),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.passCoral.withValues(
                                      alpha: 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    _isUnderageError
                                        ? Icons.block_rounded
                                        : Icons.calendar_today_outlined,
                                    size: 18,
                                    color: AppColors.passCoral,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm + 2),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _isUnderageError
                                            ? 'Acceso exclusivo +18'
                                            : 'Revisá la fecha ingresada',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              color: AppColors.ink,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _errorMessage!,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: AppColors.ink.withValues(
                                                alpha: 0.78,
                                              ),
                                              height: 1.35,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ),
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
