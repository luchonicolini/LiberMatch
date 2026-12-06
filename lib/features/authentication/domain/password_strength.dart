/// Informational password strength for the registration form.
///
/// The only hard rule remains the eight-character minimum validated by the
/// form. Everything here is guidance: it must never block a password the form
/// considers valid.
enum PasswordStrength { empty, weak, fair, good, strong }

extension PasswordStrengthCopy on PasswordStrength {
  /// Short Spanish label shown next to the meter.
  String get label => switch (this) {
    PasswordStrength.empty => '',
    PasswordStrength.weak => 'Débil',
    PasswordStrength.fair => 'Aceptable',
    PasswordStrength.good => 'Buena',
    PasswordStrength.strong => 'Fuerte',
  };

  /// Fraction used to paint the meter.
  double get score => switch (this) {
    PasswordStrength.empty => 0,
    PasswordStrength.weak => 0.25,
    PasswordStrength.fair => 0.5,
    PasswordStrength.good => 0.75,
    PasswordStrength.strong => 1,
  };
}

/// Result of evaluating a password for the informational meter.
class PasswordAssessment {
  const PasswordAssessment({required this.strength, required this.unmet});

  final PasswordStrength strength;

  /// Non-blocking suggestions the password does not satisfy yet.
  final List<String> unmet;

  bool get isEmpty => strength == PasswordStrength.empty;
}

final _lowercase = RegExp(r'[a-z]');
final _uppercase = RegExp(r'[A-Z]');
final _digit = RegExp(r'[0-9]');
final _symbol = RegExp(r'[^A-Za-z0-9]');

/// Evaluates [password] without enforcing any rule beyond the form's minimum.
PasswordAssessment assessPassword(String password) {
  if (password.isEmpty) {
    return const PasswordAssessment(
      strength: PasswordStrength.empty,
      unmet: <String>[],
    );
  }

  var points = 0;
  if (password.length >= 8) points++;
  if (password.length >= 12) points++;
  if (_lowercase.hasMatch(password)) points++;
  if (_uppercase.hasMatch(password)) points++;
  if (_digit.hasMatch(password)) points++;
  if (_symbol.hasMatch(password)) points++;

  final strength = switch (points) {
    0 || 1 || 2 => PasswordStrength.weak,
    3 => PasswordStrength.fair,
    4 => PasswordStrength.good,
    _ => PasswordStrength.strong,
  };

  final unmet = <String>[];
  if (password.length < 8) {
    unmet.add('Mínimo 8 caracteres.');
  } else if (password.length < 12) {
    unmet.add('Sumá caracteres para llegar a 12.');
  }
  if (!_uppercase.hasMatch(password)) {
    unmet.add('Agregá una mayúscula.');
  }
  if (!_digit.hasMatch(password)) {
    unmet.add('Agregá un número.');
  }
  if (!_symbol.hasMatch(password)) {
    unmet.add('Un símbolo suma seguridad.');
  }

  return PasswordAssessment(strength: strength, unmet: unmet);
}
