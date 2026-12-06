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
    expect(find.text('Correo enviado'), findsOneWidget);
    expect(find.text('Revisá tu correo'), findsOneWidget);
  });

  testWidgets('back button leaves the recovery flow through onBack', (
    tester,
  ) async {
    var backCalls = 0;

    await tester.pumpWidget(
      MaterialApp(home: ForgotPasswordPage(onBack: () => backCalls++)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('forgot_password_back')));
    await tester.pumpAndSettle();

    expect(backCalls, 1);
  });

  testWidgets('success state returns through onBack', (tester) async {
    var backCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: ForgotPasswordPage(
          onSubmit: (_) async {},
          onBack: () => backCalls++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('forgot_password_email')),
      'persona@libermatch.app',
    );
    await tester.tap(find.byKey(const Key('forgot_password_submit')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('recovery_email_sent_done')),
    );
    await tester.tap(find.byKey(const Key('recovery_email_sent_done')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('forgot_password_done')));
    await tester.tap(find.byKey(const Key('forgot_password_done')));
    await tester.pumpAndSettle();

    expect(backCalls, 1);
  });

  testWidgets('confirmation sheet can return to login directly', (
    tester,
  ) async {
    var backCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: ForgotPasswordPage(
          onSubmit: (_) async {},
          onBack: () => backCalls++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('forgot_password_email')),
      'persona@libermatch.app',
    );
    await tester.tap(find.byKey(const Key('forgot_password_submit')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('recovery_email_sent_back')),
    );
    await tester.tap(find.byKey(const Key('recovery_email_sent_back')));
    await tester.pumpAndSettle();

    expect(backCalls, 1);
  });

  testWidgets('shows a detailed confirmation sheet after sending', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: ForgotPasswordPage(onSubmit: (_) async {})),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('forgot_password_email')),
      'persona@libermatch.app',
    );
    await tester.tap(find.byKey(const Key('forgot_password_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Correo enviado'), findsOneWidget);
    expect(find.text('persona@libermatch.app'), findsOneWidget);
    expect(find.text('Revisá tu bandeja de entrada'), findsOneWidget);
    expect(find.text('Mirá spam o promociones'), findsOneWidget);
    expect(find.text('El enlace es personal y vence'), findsOneWidget);
    expect(find.text('Entendido'), findsOneWidget);
    expect(find.byKey(const Key('recovery_email_sent_done')), findsOneWidget);
    expect(find.byKey(const Key('recovery_email_sent_back')), findsOneWidget);
  });

  testWidgets('shows the friendly recovery copy and security note', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordPage()));
    await tester.pumpAndSettle();

    expect(find.text('Recuperar acceso'), findsOneWidget);
    expect(find.text('RECUPERACIÓN SEGURA'), findsOneWidget);
    expect(find.text('Un enlace, no tu contraseña.'), findsOneWidget);
    expect(
      find.text('Por seguridad, no confirmamos si el correo existe.'),
      findsOneWidget,
    );
  });

  testWidgets('respects reduced motion', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: ForgotPasswordPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('forgot_password_email')), findsOneWidget);
  });

  testWidgets('does not fake success when the backend is not connected', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordPage()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('forgot_password_email')),
      'persona@libermatch.app',
    );
    await tester.tap(find.byKey(const Key('forgot_password_submit')));
    await tester.pumpAndSettle();

    expect(
      find.text('La recuperación no está disponible en este entorno.'),
      findsOneWidget,
    );
    expect(find.text('Revisá tu correo'), findsNothing);
  });

  testWidgets('supports 200% text scaling in form and success states', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: ForgotPasswordPage(onSubmit: (_) async {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    await tester.enterText(
      find.byKey(const Key('forgot_password_email')),
      'persona@libermatch.app',
    );
    await tester.ensureVisible(find.byKey(const Key('forgot_password_submit')));
    await tester.tap(find.byKey(const Key('forgot_password_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Correo enviado'), findsOneWidget);
    expect(find.text('Revisá tu correo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
