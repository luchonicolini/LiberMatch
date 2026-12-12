import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:libermatch/features/settings/presentation/settings_page.dart';

void main() {
  testWidgets(
    'SettingsPage renders sections and toggles discovery visibility',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: SettingsPage())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Configuración'), findsOneWidget);
      expect(find.text('Mostrar mi perfil en Descubrimiento'), findsOneWidget);
      expect(find.text('Visibilidad y descubrimiento'), findsOneWidget);
      expect(find.text('Centro de seguridad'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Cuenta'), 200);
      expect(find.text('Cuenta'), findsOneWidget);
      expect(find.text('Preguntas frecuentes y ayuda'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Cerrar sesión'), 200);
      expect(find.text('Cerrar sesión'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('settings_discovery_toggle')),
        -200,
      );

      final toggleFinder = find.byKey(const Key('settings_discovery_toggle'));
      expect(toggleFinder, findsOneWidget);
      await tester.ensureVisible(toggleFinder);
      await tester.pumpAndSettle();
      await tester.tap(toggleFinder);
      await tester.pumpAndSettle();

      expect(
        find.text('Tu perfil está pausado en Descubrimiento.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('SettingsPage confirms sign out and invokes callback', (
    tester,
  ) async {
    var signedOut = false;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: SettingsPage(onSignOut: () => signedOut = true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final signOutTile = find.byKey(const Key('settings_sign_out'));
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(signOutTile);
    await tester.pumpAndSettle();

    expect(
      find.text('¿Querés cerrar sesión en este dispositivo?'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
    await tester.pumpAndSettle();

    expect(signedOut, isTrue);
  });
}
