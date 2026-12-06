import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/theme/app_theme.dart';
import 'package:libermatch/features/authentication/presentation/email_confirmation_page.dart';

void main() {
  Widget buildPage({
    Future<void> Function()? onResendEmail,
    Future<bool> Function()? onCheckConfirmation,
    Future<void> Function()? onBackToLogin,
    Future<void> Function()? onUseAnotherEmail,
    Future<void> Function()? onBack,
  }) {
    return MaterialApp(
      theme: AppTheme.light,
      home: EmailConfirmationPage(
        email: 'valentina@correo.com',
        onResendEmail: onResendEmail ?? () async {},
        onBackToLogin: onBackToLogin ?? () async {},
        onCheckConfirmation: onCheckConfirmation,
        onUseAnotherEmail: onUseAnotherEmail,
        onBack: onBack,
      ),
    );
  }

  Future<void> pumpPage(
    WidgetTester tester, {
    Future<void> Function()? onResendEmail,
    Future<bool> Function()? onCheckConfirmation,
    Future<void> Function()? onBackToLogin,
    Future<void> Function()? onUseAnotherEmail,
    Future<void> Function()? onBack,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildPage(
        onResendEmail: onResendEmail,
        onCheckConfirmation: onCheckConfirmation,
        onBackToLogin: onBackToLogin,
        onUseAnotherEmail: onUseAnotherEmail,
        onBack: onBack,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the destination email and where to look for it', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('Confirmá tu correo'), findsOneWidget);
    expect(find.text('Revisá tu bandeja de entrada'), findsOneWidget);
    expect(find.text('valentina@correo.com'), findsOneWidget);
    expect(find.text('Buscá el correo de LiberMatch'), findsOneWidget);
    expect(
      find.text('Revisá spam, promociones o actualizaciones'),
      findsOneWidget,
    );
    expect(find.text('El enlace es personal y vence'), findsOneWidget);
    expect(find.text('Ya confirmé mi correo'), findsOneWidget);
    expect(find.byKey(const Key('email_confirmation_resend')), findsOneWidget);
  });

  testWidgets('resends the email, confirms it, and starts a cooldown', (
    tester,
  ) async {
    var resendCalls = 0;

    await pumpPage(tester, onResendEmail: () async => resendCalls++);

    await tester.ensureVisible(
      find.byKey(const Key('email_confirmation_resend')),
    );
    await tester.tap(find.byKey(const Key('email_confirmation_resend')));
    await tester.pumpAndSettle();

    expect(resendCalls, 1);
    expect(
      find.textContaining('Te reenviamos el correo de confirmación.'),
      findsOneWidget,
    );
    expect(find.text('Reenviar en 60s'), findsOneWidget);

    await tester.pump(const Duration(seconds: 61));
    await tester.pumpAndSettle();

    expect(find.text('Reenviar correo'), findsOneWidget);
  });

  testWidgets('shows a recoverable error when resending fails', (tester) async {
    await pumpPage(
      tester,
      onResendEmail: () async => throw StateError('offline'),
    );

    await tester.ensureVisible(
      find.byKey(const Key('email_confirmation_resend')),
    );
    await tester.tap(find.byKey(const Key('email_confirmation_resend')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('No pudimos reenviar el correo.'),
      findsOneWidget,
    );
  });

  testWidgets('explains when the confirmation has not arrived yet', (
    tester,
  ) async {
    await pumpPage(tester, onCheckConfirmation: () async => false);

    await tester.ensureVisible(
      find.byKey(const Key('email_confirmation_check')),
    );
    await tester.tap(find.byKey(const Key('email_confirmation_check')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Todavía no detectamos la confirmación.'),
      findsOneWidget,
    );
  });

  testWidgets('confirms when the email was already verified', (tester) async {
    await pumpPage(tester, onCheckConfirmation: () async => true);

    await tester.ensureVisible(
      find.byKey(const Key('email_confirmation_check')),
    );
    await tester.tap(find.byKey(const Key('email_confirmation_check')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Confirmamos tu correo.'), findsOneWidget);
  });

  testWidgets('always offers a way back', (tester) async {
    var backCalls = 0;
    var loginCalls = 0;
    var changeEmailCalls = 0;

    await pumpPage(
      tester,
      onBack: () async => backCalls++,
      onBackToLogin: () async => loginCalls++,
      onUseAnotherEmail: () async => changeEmailCalls++,
    );

    await tester.tap(find.byKey(const Key('email_confirmation_back')));
    await tester.pumpAndSettle();
    expect(backCalls, 1);

    await tester.ensureVisible(
      find.byKey(const Key('email_confirmation_change_email')),
    );
    await tester.tap(find.byKey(const Key('email_confirmation_change_email')));
    await tester.pumpAndSettle();
    expect(changeEmailCalls, 1);

    await tester.ensureVisible(
      find.byKey(const Key('email_confirmation_back_to_login')),
    );
    await tester.tap(find.byKey(const Key('email_confirmation_back_to_login')));
    await tester.pumpAndSettle();
    expect(loginCalls, 1);
  });

  testWidgets('the system back action also leaves the pending screen', (
    tester,
  ) async {
    var backCalls = 0;

    await pumpPage(tester, onBack: () async => backCalls++);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(backCalls, 1);
  });

  testWidgets('respects reduced motion', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: EmailConfirmationPage(
            email: 'valentina@correo.com',
            onResendEmail: () async {},
            onBackToLogin: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('valentina@correo.com'), findsOneWidget);
  });

  testWidgets('supports 200% text scaling without overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: EmailConfirmationPage(
            email: 'valentina@correo.com',
            onResendEmail: () async {},
            onBackToLogin: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
