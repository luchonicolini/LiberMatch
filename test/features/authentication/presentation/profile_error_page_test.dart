import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/theme/app_theme.dart';
import 'package:libermatch/features/authentication/presentation/profile_error_page.dart';

void main() {
  testWidgets('ProfileErrorPage renders illustration, message, and actions', (
    tester,
  ) async {
    var retried = false;
    var signedOut = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ProfileErrorPage(
          message: 'No pudimos cargar tu perfil. Revisá tu conexión.',
          onRetry: () => retried = true,
          onSignOut: () => signedOut = true,
        ),
      ),
    );

    expect(find.text('No pudimos cargar tu perfil'), findsOneWidget);
    expect(
      find.text('No pudimos cargar tu perfil. Revisá tu conexión.'),
      findsOneWidget,
    );
    expect(find.byType(Image), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pump();
    expect(retried, isTrue);

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pump();
    expect(signedOut, isTrue);
  });

  testWidgets('ProfileErrorPage does not overflow at 2.0 text scale', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: ProfileErrorPage(
            message:
                'No pudimos cargar tu perfil. Revisá tu conexión e intentá nuevamente.',
            onRetry: () {},
            onSignOut: () {},
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
