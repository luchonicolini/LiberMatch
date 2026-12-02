import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/theme/app_theme.dart';
import 'package:libermatch/features/authentication/presentation/register_page.dart';

void main() {
  Widget buildRegister({
    Future<void> Function(String email, String password)? onSubmit,
    Future<void> Function()? onGoogleSignIn,
  }) {
    return MaterialApp(
      theme: AppTheme.light,
      home: RegisterPage(onSubmit: onSubmit, onGoogleSignIn: onGoogleSignIn),
    );
  }

  Future<void> pumpRegister(
    WidgetTester tester, {
    Future<void> Function(String email, String password)? onSubmit,
    Future<void> Function()? onGoogleSignIn,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildRegister(onSubmit: onSubmit, onGoogleSignIn: onGoogleSignIn),
    );
  }

  testWidgets('requires terms acceptance before Google or email registration', (
    tester,
  ) async {
    var googleCalled = false;
    var emailCalled = false;

    await pumpRegister(
      tester,
      onGoogleSignIn: () async => googleCalled = true,
      onSubmit: (_, _) async => emailCalled = true,
    );

    final checkbox = tester.widget<Checkbox>(
      find.byKey(const Key('register_terms_checkbox')),
    );
    expect(checkbox.value, isFalse);

    await tester.tap(find.byKey(const Key('register_google_button')));
    await tester.pump();
    expect(
      find.text(
        'Debés aceptar los Términos y Política de privacidad para continuar.',
      ),
      findsOneWidget,
    );
    expect(googleCalled, isFalse);

    await tester.ensureVisible(find.byKey(const Key('register_submit')));
    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pump();
    expect(emailCalled, isFalse);
  });

  testWidgets('validates password length and confirmation match', (
    tester,
  ) async {
    await pumpRegister(tester);

    await tester.enterText(
      find.byKey(const Key('register_email')),
      'valentina@correo.com',
    );
    await tester.enterText(find.byKey(const Key('register_password')), '1234');
    await tester.enterText(
      find.byKey(const Key('register_confirm_password')),
      '5678',
    );
    await tester.ensureVisible(find.byKey(const Key('register_submit')));
    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pump();

    expect(find.text('Usá al menos 8 caracteres.'), findsOneWidget);
    expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);
  });

  testWidgets(
    'submits trimmed email and password when valid and terms checked',
    (tester) async {
      String? submittedEmail;
      String? submittedPassword;

      await pumpRegister(
        tester,
        onSubmit: (email, password) async {
          submittedEmail = email;
          submittedPassword = password;
        },
      );

      await tester.enterText(
        find.byKey(const Key('register_email')),
        '  valentina@correo.com  ',
      );
      await tester.enterText(
        find.byKey(const Key('register_password')),
        'secreto123',
      );
      await tester.enterText(
        find.byKey(const Key('register_confirm_password')),
        'secreto123',
      );
      await tester.ensureVisible(
        find.byKey(const Key('register_terms_checkbox')),
      );
      await tester.tap(find.byKey(const Key('register_terms_checkbox')));
      await tester.ensureVisible(find.byKey(const Key('register_submit')));
      await tester.tap(find.byKey(const Key('register_submit')));
      await tester.pumpAndSettle();

      expect(submittedEmail, 'valentina@correo.com');
      expect(submittedPassword, 'secreto123');
    },
  );

  testWidgets('supports 200% text scaling without overflow', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
        child: buildRegister(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
