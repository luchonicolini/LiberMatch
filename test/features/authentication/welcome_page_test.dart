import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/theme/app_theme.dart';
import 'package:libermatch/features/authentication/presentation/welcome_page.dart';

void main() {
  Future<void> pumpWelcome(
    WidgetTester tester, {
    VoidCallback? onSignIn,
    VoidCallback? onCreateAccount,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: WelcomePage(
          onSignIn: onSignIn ?? () {},
          onCreateAccount: onCreateAccount ?? () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('presents the brand headline with two account paths', (
    tester,
  ) async {
    await pumpWelcome(tester);

    expect(find.text('Conectar desde\nlo que nos une.'), findsOneWidget);
    expect(find.byKey(const Key('welcome_google_sign_in')), findsOneWidget);
    expect(find.byKey(const Key('welcome_create_account')), findsOneWidget);
    expect(find.byKey(const Key('welcome_sign_in')), findsOneWidget);
    expect(find.text('LIBERMATCH'), findsNothing);
    expect(find.text('BIENVENIDA'), findsOneWidget);
    expect(
      find.text('Conocé personas que comparten lo que te importa.'),
      findsOneWidget,
    );
  });

  testWidgets('routes each account path to its callback', (tester) async {
    var signInTaps = 0;
    var createAccountTaps = 0;

    await pumpWelcome(
      tester,
      onSignIn: () => signInTaps++,
      onCreateAccount: () => createAccountTaps++,
    );

    await tester.tap(find.byKey(const Key('welcome_create_account')));
    await tester.tap(find.byKey(const Key('welcome_sign_in')));

    expect(createAccountTaps, 1);
    expect(signInTaps, 1);
  });

  testWidgets('opens the terms and privacy documents from the footer', (
    tester,
  ) async {
    await pumpWelcome(tester);

    await tester.ensureVisible(find.byKey(const Key('welcome_terms')));
    await tester.tap(find.byKey(const Key('welcome_terms')));
    await tester.pumpAndSettle();
    expect(find.text('Términos de uso'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Cerrar Términos de uso'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('welcome_privacy')));
    await tester.tap(find.byKey(const Key('welcome_privacy')));
    await tester.pumpAndSettle();
    expect(find.text('Política de privacidad'), findsOneWidget);
  });

  testWidgets('does not overflow on a small phone with large text', (
    tester,
  ) async {
    await pumpWelcome(tester, size: const Size(360, 640), textScale: 2);

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('welcome_create_account')), findsOneWidget);
    expect(find.byKey(const Key('welcome_sign_in')), findsOneWidget);
  });

  testWidgets('respects reduced motion', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: WelcomePage(onSignIn: () {}, onCreateAccount: () {}),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('welcome_create_account')), findsOneWidget);
    expect(find.text('Conectar desde\nlo que nos une.'), findsOneWidget);
  });
}
