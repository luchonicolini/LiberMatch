import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('renders initial Discovery profile and opens detail view', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('LiberMatch'), findsNothing);
    expect(find.byIcon(Icons.tune), findsOneWidget);
    expect(find.text('Valentina 28'), findsOneWidget);
    expect(find.text('A menos de 5 km'), findsOneWidget);
    expect(find.bySemanticsLabel('Cuenta verificada'), findsNothing);
    expect(
      find.bySemanticsLabel('Perfil de prueba, no es una persona real'),
      findsOneWidget,
    );
    expect(find.text('Founder Gold'), findsNothing);
    expect(find.text('Relación seria'), findsNothing);
    expect(find.text('Ver más'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('discovery-rewind-button')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('discovery-pass-button')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('discovery-connect-button')),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.keyboard_arrow_up));
    await tester.pumpAndSettle();

    expect(find.text('Sobre mí'), findsOneWidget);
    expect(find.text('Cuenta verificada'), findsNothing);
    expect(find.text('PRUEBA'), findsWidgets);
    expect(find.text('Founder Gold'), findsNothing);
    expect(find.text('A menos de 5 km · CABA'), findsOneWidget);
    expect(find.text('Relación seria'), findsOneWidget);
  });

  testWidgets('advances through profiles until reaching empty state', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Advance past all 3 default mock profiles (Valentina triggers Match modal)
    await tester.tap(
      find.byKey(const ValueKey<String>('discovery-connect-button')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Conexión de prueba'), findsOneWidget);
    await tester.tap(find.text('Seguir descubriendo'));
    await tester.pumpAndSettle();

    expect(find.text('Mateo 31'), findsOneWidget);
    expect(find.bySemanticsLabel('Cuenta verificada'), findsNothing);
    expect(
      find.bySemanticsLabel('Perfil de prueba, no es una persona real'),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('discovery-pass-button')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Camila 26'), findsOneWidget);
    expect(find.bySemanticsLabel('Cuenta verificada'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey<String>('discovery-connect-button')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sin más perfiles\npor hoy'), findsOneWidget);
    expect(find.text('Ajustar preferencias'), findsOneWidget);
  });

  testWidgets('opens discovery preferences bottom sheet from card', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();

    expect(find.text('Preferencias'), findsOneWidget);
    expect(find.text('Exploración'), findsOneWidget);
    expect(find.text('Rango de edad'), findsOneWidget);
    expect(find.text('Intenciones de conexión'), findsOneWidget);
    expect(find.text('Distancia máxima'), findsOneWidget);
    expect(find.text('Activar exploración'), findsOneWidget);
    expect(find.text('Visibilidad y confianza'), findsOneWidget);
    expect(find.text('Solo perfiles verificados'), findsOneWidget);
    expect(find.text('Aplicar preferencias'), findsOneWidget);
  });

  testWidgets('supports Tinder-style horizontal swipe left and right', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Valentina 28'), findsOneWidget);

    await tester.drag(find.text('Valentina 28'), const Offset(220, 0));
    await tester.pumpAndSettle();
    expect(find.text('Conexión de prueba'), findsOneWidget);
    await tester.tap(find.text('Seguir descubriendo'));
    await tester.pumpAndSettle();
    expect(find.text('Mateo 31'), findsOneWidget);

    await tester.drag(find.text('Mateo 31'), const Offset(-220, 0));
    await tester.pumpAndSettle();
    expect(find.text('Camila 26'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('discovery-rewind-button')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mateo 31'), findsOneWidget);
  });

  testWidgets(
    'filters verified-only profiles and restores deck from empty state',
    (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();

      final verifiedSwitch = find.ancestor(
        of: find.text('Solo perfiles verificados'),
        matching: find.byType(Row),
      );
      await tester.scrollUntilVisible(
        find.text('Solo perfiles verificados'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(
        find.descendant(of: verifiedSwitch, matching: find.byType(Switch)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Aplicar preferencias'));
      await tester.pumpAndSettle();

      // Valentina (verified) -> pass -> Mateo (verified) -> pass -> empty state
      // (Camila is unverified and filtered out).
      expect(find.text('Valentina 28'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('discovery-pass-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Mateo 31'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('discovery-pass-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sin más perfiles\npor hoy'), findsOneWidget);

      await tester.tap(find.text('Volver a ver perfiles de prueba'));
      await tester.pumpAndSettle();
      expect(find.text('Valentina 28'), findsOneWidget);
    },
  );

  testWidgets(
    'shows empty state when discovery is disabled and opens preferences from it',
    (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Activar exploración'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      final discoverySwitch = find.ancestor(
        of: find.text('Activar exploración'),
        matching: find.byType(Row),
      );
      await tester.tap(
        find.descendant(of: discoverySwitch, matching: find.byType(Switch)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Aplicar preferencias'));
      await tester.pumpAndSettle();

      expect(find.text('Sin más perfiles\npor hoy'), findsOneWidget);

      await tester.tap(find.text('Ajustar preferencias'));
      await tester.pumpAndSettle();
      expect(find.text('Preferencias'), findsOneWidget);
    },
  );

  testWidgets(
    'exposes semantics, 48x48+ touch targets, and supports 200% text scaling',
    (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: buildTestApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel('Retroceder'), findsOneWidget);
      expect(find.bySemanticsLabel('Pasar'), findsOneWidget);
      expect(find.bySemanticsLabel('Conectar'), findsOneWidget);
      expect(find.bySemanticsLabel('Cuenta verificada'), findsNothing);
      expect(
        find.bySemanticsLabel('Perfil de prueba, no es una persona real'),
        findsOneWidget,
      );

      for (final key in const [
        'discovery-rewind-button',
        'discovery-pass-button',
        'discovery-connect-button',
      ]) {
        final size = tester.getSize(find.byKey(ValueKey<String>(key)));
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
    },
  );
}
