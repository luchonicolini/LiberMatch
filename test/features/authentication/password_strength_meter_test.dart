import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/theme/app_theme.dart';
import 'package:libermatch/features/authentication/domain/password_strength.dart';
import 'package:libermatch/features/authentication/presentation/widgets/password_strength_meter.dart';

void main() {
  Widget buildMeter(String password, {bool reduceMotion = false}) {
    return MaterialApp(
      theme: AppTheme.light,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Scaffold(
          body: PasswordStrengthMeter(assessment: assessPassword(password)),
        ),
      ),
    );
  }

  testWidgets('shows the strength label and non-blocking advice', (
    tester,
  ) async {
    await tester.pumpWidget(buildMeter('abcdefgh'));
    await tester.pumpAndSettle();

    expect(find.text('Débil'), findsOneWidget);
    expect(find.text('Agregá una mayúscula.'), findsOneWidget);
    expect(find.text('Agregá un número.'), findsOneWidget);
  });

  testWidgets('hides advice when the password is strong', (tester) async {
    await tester.pumpWidget(buildMeter('Abcdefghij1!'));
    await tester.pumpAndSettle();

    expect(find.text('Fuerte'), findsOneWidget);
    expect(find.text('Agregá una mayúscula.'), findsNothing);
    expect(find.text('Agregá un número.'), findsNothing);
  });

  testWidgets('renders nothing for an empty password', (tester) async {
    await tester.pumpWidget(buildMeter(''));
    await tester.pumpAndSettle();

    expect(find.text('Débil'), findsNothing);
    expect(find.text('Fuerte'), findsNothing);
  });

  testWidgets('respects reduced motion', (tester) async {
    await tester.pumpWidget(buildMeter('abcdefgh', reduceMotion: true));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Débil'), findsOneWidget);
  });
}
