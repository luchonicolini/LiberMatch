import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('renders initial Discovery profile and opens detail view', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('LiberMatch'), findsOneWidget);
    expect(find.text('Valentina 28'), findsOneWidget);
    expect(find.text('A menos de 5 km · CABA'), findsOneWidget);
    expect(find.text('Founder Gold'), findsOneWidget);
    expect(find.text('Pasar'), findsOneWidget);
    expect(find.text('Conectar'), findsOneWidget);

    await tester.tap(find.text('Ver historia completa'));
    await tester.pumpAndSettle();

    expect(find.text('Sobre mí'), findsOneWidget);
    expect(find.text('Cuenta verificada'), findsOneWidget);
    expect(find.text('Founder Gold'), findsOneWidget);
  });

  testWidgets('advances through profiles until reaching empty state', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Advance past all 3 default mock profiles
    await tester.tap(find.text('Conectar'));
    await tester.pumpAndSettle();
    expect(find.text('Mateo 31'), findsOneWidget);

    await tester.tap(find.text('Pasar'));
    await tester.pumpAndSettle();
    expect(find.text('Camila 26'), findsOneWidget);

    await tester.tap(find.text('Conectar'));
    await tester.pumpAndSettle();

    expect(find.text('Sin más perfiles\npor hoy'), findsOneWidget);
    expect(find.text('Ajustar preferencias'), findsOneWidget);
  });

  testWidgets('opens discovery preferences bottom sheet with coarse distance', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();

    expect(find.text('Preferencias'), findsOneWidget);
    expect(find.text('Rango de edad'), findsOneWidget);
    expect(find.text('Intenciones de conexión'), findsOneWidget);
    expect(find.text('Nunca exacta'), findsOneWidget);
    expect(find.text('Aplicar preferencias'), findsOneWidget);
  });
}
