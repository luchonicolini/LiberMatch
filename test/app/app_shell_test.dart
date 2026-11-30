import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('renders the application shell with four destinations', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(find.text('Descubrir'), findsWidgets);
    expect(find.text('Conexiones'), findsOneWidget);
    expect(find.text('Mensajes'), findsOneWidget);
    expect(find.text('Mi espacio'), findsOneWidget);
  });
}
