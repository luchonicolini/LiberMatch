import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/features/authentication/domain/password_strength.dart';

void main() {
  group('assessPassword', () {
    test('empty password has no strength or guidance', () {
      final assessment = assessPassword('');

      expect(assessment.strength, PasswordStrength.empty);
      expect(assessment.strength.score, 0);
      expect(assessment.strength.label, isEmpty);
      expect(assessment.unmet, isEmpty);
    });

    test('short password reports the required minimum', () {
      final assessment = assessPassword('1234');

      expect(assessment.strength, PasswordStrength.weak);
      expect(assessment.unmet, contains('Mínimo 8 caracteres.'));
    });

    test('eight lowercase characters are valid but weak', () {
      final assessment = assessPassword('abcdefgh');

      expect(assessment.strength, PasswordStrength.weak);
      expect(assessment.unmet, isNot(contains('Mínimo 8 caracteres.')));
      expect(assessment.unmet, contains('Agregá una mayúscula.'));
      expect(assessment.unmet, contains('Agregá un número.'));
    });

    test('mixed case and a digit reach good', () {
      final assessment = assessPassword('Abcdefg1');

      expect(assessment.strength, PasswordStrength.good);
      expect(assessment.strength.label, 'Buena');
    });

    test('long mixed password with a symbol is strong without advice', () {
      final assessment = assessPassword('Abcdefghij1!');

      expect(assessment.strength, PasswordStrength.strong);
      expect(assessment.strength.label, 'Fuerte');
      expect(assessment.unmet, isEmpty);
    });
  });
}
