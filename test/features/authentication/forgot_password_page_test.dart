import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:libermatch/features/authentication/presentation/forgot_password_page.dart';

void main() {
  testWidgets('ForgotPasswordPage validates email and shows success state', (
    tester,
  ) async {
    String? submittedEmail;

    await tester.pumpWidget(
      MaterialApp(
        home: ForgotPasswordPage(
          onSubmit: (email) async {
            submittedEmail = email;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('forgot_password_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Ingresá tu correo electrónico.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('forgot_password_email')),
      'persona@libermatch.app',
    );
    await tester.tap(find.byKey(const Key('forgot_password_submit')));
    await tester.pumpAndSettle();

    expect(submittedEmail, 'persona@libermatch.app');
    expect(find.text('Revisá tu correo'), findsOneWidget);
  });
}
