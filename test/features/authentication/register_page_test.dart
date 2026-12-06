import 'dart:async';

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
    await tester.pumpAndSettle();
  }

  Future<void> fillValidForm(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(const Key('register_email')),
      'valentina@correo.com',
    );
    await tester.enterText(
      find.byKey(const Key('register_password')),
      'secreto123',
    );
    await tester.ensureVisible(
      find.byKey(const Key('register_confirm_password')),
    );
    await tester.enterText(
      find.byKey(const Key('register_confirm_password')),
      'secreto123',
    );
    await tester.ensureVisible(
      find.byKey(const Key('register_terms_checkbox')),
    );
    await tester.tap(find.byKey(const Key('register_terms_checkbox')));
    await tester.pumpAndSettle();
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

    await tester.ensureVisible(find.byKey(const Key('register_google_button')));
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
    await tester.ensureVisible(
      find.byKey(const Key('register_confirm_password')),
    );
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
      await tester.ensureVisible(
        find.byKey(const Key('register_confirm_password')),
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

  testWidgets('shows editorial progress and advances with the form', (
    tester,
  ) async {
    await pumpRegister(tester);

    expect(find.text('01 — CUENTA'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('register_email')),
      'valentina@correo.com',
    );
    await tester.pumpAndSettle();
    expect(find.text('02 — SEGURIDAD'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('register_password')),
      'secreto123',
    );
    await tester.ensureVisible(
      find.byKey(const Key('register_confirm_password')),
    );
    await tester.enterText(
      find.byKey(const Key('register_confirm_password')),
      'secreto123',
    );
    await tester.pumpAndSettle();
    expect(find.text('03 — TÉRMINOS'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('register_terms_checkbox')),
    );
    await tester.tap(find.byKey(const Key('register_terms_checkbox')));
    await tester.pumpAndSettle();
    expect(find.text('TODO LISTO'), findsOneWidget);
  });

  testWidgets('keeps progress sequential when terms are checked first', (
    tester,
  ) async {
    await pumpRegister(tester);

    await tester.ensureVisible(
      find.byKey(const Key('register_terms_checkbox')),
    );
    await tester.tap(find.byKey(const Key('register_terms_checkbox')));
    await tester.pumpAndSettle();

    expect(find.text('01 — CUENTA'), findsOneWidget);
    expect(find.text('0/3'), findsOneWidget);
    expect(find.text('02 — SEGURIDAD'), findsNothing);
  });

  testWidgets('steps back when an earlier requirement is cleared', (
    tester,
  ) async {
    await pumpRegister(tester);
    await fillValidForm(tester);

    expect(find.text('TODO LISTO'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('register_email')));
    await tester.enterText(find.byKey(const Key('register_email')), '');
    await tester.pumpAndSettle();

    expect(find.text('01 — CUENTA'), findsOneWidget);
    expect(find.text('0/3'), findsOneWidget);
  });

  testWidgets('keeps a valid eight-character password and shows guidance', (
    tester,
  ) async {
    String? submittedPassword;

    await pumpRegister(
      tester,
      onSubmit: (_, password) async => submittedPassword = password,
    );

    await tester.enterText(
      find.byKey(const Key('register_email')),
      'valentina@correo.com',
    );
    await tester.enterText(
      find.byKey(const Key('register_password')),
      'abcdefgh',
    );
    await tester.ensureVisible(
      find.byKey(const Key('register_confirm_password')),
    );
    await tester.enterText(
      find.byKey(const Key('register_confirm_password')),
      'abcdefgh',
    );
    await tester.ensureVisible(
      find.byKey(const Key('register_terms_checkbox')),
    );
    await tester.tap(find.byKey(const Key('register_terms_checkbox')));
    await tester.ensureVisible(find.byKey(const Key('register_submit')));
    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pumpAndSettle();

    expect(submittedPassword, 'abcdefgh');
    expect(find.text('Débil'), findsOneWidget);
    expect(find.text('Agregá una mayúscula.'), findsOneWidget);
  });

  testWidgets('shows a loading state and ignores repeated submissions', (
    tester,
  ) async {
    var calls = 0;
    final completer = Completer<void>();

    await pumpRegister(
      tester,
      onSubmit: (_, _) async {
        calls++;
        await completer.future;
      },
    );

    await fillValidForm(tester);
    await tester.ensureVisible(find.byKey(const Key('register_submit')));
    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pump();

    expect(find.text('Creando cuenta…'), findsOneWidget);

    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pump();
    expect(calls, 1);

    completer.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('shows field labels and a sign-in footer', (tester) async {
    await pumpRegister(tester);

    expect(find.text('Correo electrónico'), findsOneWidget);
    expect(find.text('Contraseña'), findsOneWidget);
    expect(find.text('Confirmar contraseña'), findsOneWidget);
    expect(find.text('¿Ya tenés cuenta?'), findsOneWidget);
    expect(find.byKey(const Key('register_footer_sign_in')), findsOneWidget);
  });

  testWidgets('prefills the email when returning to fix it', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const RegisterPage(initialEmail: 'otro@correo.com'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('otro@correo.com'), findsOneWidget);
  });

  testWidgets('back leaves registration through onBack', (tester) async {
    var backCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: RegisterPage(onBack: () => backCalls++),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('auth_back_button')));
    await tester.pumpAndSettle();

    expect(backCalls, 1);
  });

  testWidgets('shows an inline error when registration is not connected', (
    tester,
  ) async {
    await pumpRegister(tester);
    await fillValidForm(tester);

    await tester.ensureVisible(find.byKey(const Key('register_submit')));
    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('register_error')), findsOneWidget);
    expect(
      find.text(
        'El registro no está disponible en este entorno. Intentá más tarde.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('respects reduced motion', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: RegisterPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('register_email')), findsOneWidget);
  });

  testWidgets('supports 200% text scaling without overflow', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: RegisterPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
