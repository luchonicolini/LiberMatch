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

      expect(find.text('¡Conectaron!'), findsOneWidget);
      await tester.tap(find.text('Enviar un mensaje'));
      await tester.pumpAndSettle();

      expect(find.text('Valentina 28'), findsOneWidget);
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
    await tester.tap(find.text('Sofía'));
    await tester.pumpAndSettle();

    expect(find.text('¡Hola! Qué bueno coincidir por acá.'), findsOneWidget);
  });
}
