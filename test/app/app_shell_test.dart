import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets(
    'renders the editorial application shell with four destinations',
    (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.text('Descubrir'), findsOneWidget);
      expect(find.text('Conexiones'), findsOneWidget);
      expect(find.text('Mensajes'), findsOneWidget);
      expect(find.text('Mi espacio'), findsOneWidget);
    },
  );
}
