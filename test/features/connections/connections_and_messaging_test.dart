import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets(
    'creates a match from Discovery and opens chat from Match dialog',
    (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('discovery-connect-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Conexión de prueba'), findsOneWidget);
      await tester.tap(find.text('Enviar un mensaje'));
      await tester.pumpAndSettle();

      expect(find.text('Valentina 28'), findsOneWidget);
      expect(find.text('PRUEBA'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField),
        '¡Hola Valentina! Qué bueno coincidir.',
      );
      await tester.tap(find.bySemanticsLabel('Enviar mensaje'));
      await tester.pumpAndSettle();

      expect(
        find.text('¡Hola Valentina! Qué bueno coincidir.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('displays seeded conversation in Messaging and opens ChatPage', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.chat_bubble_outline));
    await tester.pumpAndSettle();

    expect(find.text('Sofía'), findsOneWidget);
    expect(find.text('PRUEBA'), findsOneWidget);
    await tester.tap(find.text('Sofía'));
    await tester.pumpAndSettle();

    expect(find.text('¡Hola! Qué bueno coincidir por acá.'), findsOneWidget);
    expect(find.text('PRUEBA'), findsOneWidget);
    expect(find.text('Mi espacio'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Sofía'), findsOneWidget);
  });

  testWidgets('accepting an incoming like creates a match and opens chat', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.favorite_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Lucía, 26'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_rounded), findsAtLeastNWidgets(2));
    expect(find.text('PRUEBA'), findsNWidgets(2));
    final luciaCard = find.byKey(
      const ValueKey<String>('like-card-like-lucia'),
    );
    await tester.ensureVisible(luciaCard);
    await tester.pumpAndSettle();
    await tester.tap(luciaCard);
    await tester.pumpAndSettle();

    expect(find.text('Sobre mí'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('discovery-connect-button')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Conexión de prueba'), findsOneWidget);
    await tester.tap(find.text('Enviar un mensaje'));
    await tester.pumpAndSettle();

    expect(find.text('Lucía 26'), findsOneWidget);
    expect(find.text('PRUEBA'), findsOneWidget);
  });

  testWidgets('switches to Vieron tu perfil tab and shows recent visitors', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.favorite_outline_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vieron tu perfil (2)'));
    await tester.pumpAndSettle();

    expect(find.text('Julieta, 25'), findsOneWidget);
    expect(find.text('PRUEBA'), findsNWidgets(2));
    expect(find.text('Hace 2 h'), findsOneWidget);
    expect(find.text('Nicolás, 30'), findsOneWidget);
  });

  testWidgets(
    'slides conversation row to mark read or delete with confirmation',
    (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.chat_bubble_outline));
      await tester.pumpAndSettle();

      final rowFinder = find.byKey(
        const ValueKey<String>('chat_slidable_match-sofia'),
      );
      expect(rowFinder, findsOneWidget);

      // Swipe right to reveal "Leído" action.
      await tester.drag(rowFinder, const Offset(240, 0));
      await tester.pumpAndSettle();
      expect(find.text('Leído'), findsOneWidget);
      await tester.tap(find.text('Leído'));
      await tester.pumpAndSettle();

      // Swipe left to reveal "Bloquear" and "Borrar" actions.
      await tester.drag(rowFinder, const Offset(-260, 0));
      await tester.pumpAndSettle();
      expect(find.text('Bloquear'), findsOneWidget);
      expect(find.text('Borrar'), findsOneWidget);

      await tester.tap(find.text('Borrar'));
      await tester.pumpAndSettle();
      expect(find.text('¿Borrar chat con Sofía?'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Borrar'));
      await tester.pumpAndSettle();

      expect(find.text('Sofía'), findsNothing);
    },
  );
}
