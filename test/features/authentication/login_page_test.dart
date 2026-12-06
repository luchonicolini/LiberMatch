import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/theme/app_theme.dart';
import 'package:libermatch/features/authentication/data/auth_repository.dart';
import 'package:libermatch/features/authentication/presentation/login_page.dart';

void main() {
  Widget buildLogin({
    Future<void> Function(String email, String password)? onSubmit,
    Future<void> Function(String email)? onResendConfirmation,
    Future<void> Function()? onGoogleSignIn,
    VoidCallback? onBack,
  }) {
    return MaterialApp(
      theme: AppTheme.light,
      home: LoginPage(
        onSubmit: onSubmit,
        onResendConfirmation: onResendConfirmation,
        onGoogleSignIn: onGoogleSignIn,
        onBack: onBack,
        showPrototypeNote: true,
      ),
    );
  }

  Future<void> pumpLogin(
    WidgetTester tester, {
    Future<void> Function(String email, String password)? onSubmit,
    Future<void> Function(String email)? onResendConfirmation,
    Future<void> Function()? onGoogleSignIn,
    VoidCallback? onBack,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildLogin(
        onSubmit: onSubmit,
        onResendConfirmation: onResendConfirmation,
        onGoogleSignIn: onGoogleSignIn,
        onBack: onBack,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows required errors when submitting an empty form', (
    tester,
  ) async {
    await pumpLogin(tester);

    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();

    expect(find.text('Ingresá tu correo electrónico.'), findsOneWidget);
    expect(find.text('Ingresá tu contraseña.'), findsOneWidget);
  });

  testWidgets('rejects a malformed email without submitting', (tester) async {
    var submitted = false;

    await pumpLogin(
      tester,
      onSubmit: (_, _) async {
        submitted = true;
      },
    );

    await tester.enterText(find.byKey(const Key('login_email')), 'valentina@');
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'secreto123',
    );
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();

    expect(
      find.text('Revisá el correo: falta el formato nombre@dominio.com.'),
      findsOneWidget,
    );
    expect(submitted, isFalse);
  });

  testWidgets('submits a trimmed email and the password', (tester) async {
    String? submittedEmail;
    String? submittedPassword;

    await pumpLogin(
      tester,
      onSubmit: (email, password) async {
        submittedEmail = email;
        submittedPassword = password;
      },
    );

    await tester.enterText(
      find.byKey(const Key('login_email')),
      '  valentina@correo.com  ',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'secreto123',
    );
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(submittedEmail, 'valentina@correo.com');
    expect(submittedPassword, 'secreto123');
  });

  testWidgets('toggles password visibility', (tester) async {
    await pumpLogin(tester);

    EditableText passwordText() => tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('login_password')),
        matching: find.byType(EditableText),
      ),
    );

    expect(passwordText().obscureText, isTrue);

    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pump();

    expect(passwordText().obscureText, isFalse);
    expect(find.byTooltip('Ocultar contraseña'), findsOneWidget);
  });

  testWidgets('shows progress while the submit handler is running', (
    tester,
  ) async {
    final completer = Completer<void>();

    await pumpLogin(tester, onSubmit: (_, _) => completer.future);

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'valentina@correo.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'secreto123',
    );
    await tester.ensureVisible(find.byKey(const Key('login_submit')));
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Ingresando…'), findsOneWidget);

    completer.complete();
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('login_submit')),
        matching: find.text('Ingresar'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('invokes onGoogleSignIn and supports 200% text scaling', (
    tester,
  ) async {
    var googleTapped = false;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
        child: MaterialApp(
          theme: AppTheme.light,
          home: LoginPage(
            onGoogleSignIn: () async {
              googleTapped = true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const Key('login_google_button')));
    await tester.tap(find.byKey(const Key('login_google_button')));
    await tester.pumpAndSettle();

    expect(googleTapped, isTrue);
  });

  testWidgets(
    'opens password recovery when the forgot-password link is tapped',
    (tester) async {
      var openedRecovery = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: LoginPage(
            onForgotPassword: () {
              openedRecovery = true;
            },
          ),
        ),
      );

      await tester.ensureVisible(find.text('¿Olvidaste tu contraseña?'));
      await tester.tap(find.text('¿Olvidaste tu contraseña?'));
      await tester.pump();

      expect(openedRecovery, isTrue);
    },
  );

  testWidgets('shows labels and places Google below the email form', (
    tester,
  ) async {
    await pumpLogin(tester);

    expect(find.text('Correo electrónico'), findsOneWidget);
    expect(find.text('Contraseña'), findsOneWidget);
    expect(find.text('¿No tenés cuenta?'), findsOneWidget);
    expect(
      find.byKey(const Key('login_footer_create_account')),
      findsOneWidget,
    );

    final emailTop = tester.getTopLeft(find.byKey(const Key('login_email'))).dy;
    final googleTop = tester
        .getTopLeft(find.byKey(const Key('login_google_button')))
        .dy;
    expect(googleTop, greaterThan(emailTop));
  });

  testWidgets('shows an inline error when login is not connected', (
    tester,
  ) async {
    await pumpLogin(tester);

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'valentina@correo.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'secreto123',
    );
    await tester.ensureVisible(find.byKey(const Key('login_submit')));
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login_error')), findsOneWidget);
    expect(
      find.text(
        'El ingreso no está disponible en este entorno. Intentá más tarde.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows an inline error when Google fails', (tester) async {
    await pumpLogin(
      tester,
      onGoogleSignIn: () async => throw StateError('offline'),
    );

    await tester.ensureVisible(find.byKey(const Key('login_google_button')));
    await tester.tap(find.byKey(const Key('login_google_button')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('No pudimos continuar con Google.'),
      findsOneWidget,
    );
  });

  testWidgets('back leaves login through onBack', (tester) async {
    var backCalls = 0;

    await pumpLogin(tester, onBack: () => backCalls++);

    await tester.tap(find.byKey(const Key('auth_back_button')));
    await tester.pumpAndSettle();

    expect(backCalls, 1);
  });

  testWidgets('respects reduced motion', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: LoginPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('login_email')), findsOneWidget);
  });

  testWidgets('offers resend confirmation and uses the unconfirmed email', (
    tester,
  ) async {
    String? resentEmail;

    await pumpLogin(
      tester,
      onSubmit: (_, _) async {
        throw const EmailNotConfirmedException('person@example.com');
      },
      onResendConfirmation: (email) async {
        resentEmail = email;
      },
    );

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'person@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'password123',
    );
    await tester.ensureVisible(find.byKey(const Key('login_submit')));
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Reenviar'), findsOneWidget);

    await tester.tap(find.text('Reenviar'));
    await tester.pumpAndSettle();

    expect(resentEmail, 'person@example.com');
    expect(
      find.text('Te reenviamos el correo de confirmación.'),
      findsOneWidget,
    );
  });
}
