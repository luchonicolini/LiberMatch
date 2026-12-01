import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/shared/widgets/editorial_pressable.dart';

void main() {
  testWidgets('invokes callback and exposes button semantics when enabled', (
    tester,
  ) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditorialPressable(
            key: const ValueKey<String>('editorial-cta'),
            semanticLabel: 'Conectar ahora',
            onPressed: () => tapped = true,
            child: const SizedBox(width: 120, height: 48),
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('Conectar ahora'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('editorial-cta')));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });

  testWidgets('ignores taps when disabled and honors disableAnimations', (
    tester,
  ) async {
    var tapped = false;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: EditorialPressable(
              key: const ValueKey<String>('disabled-cta'),
              enabled: false,
              onPressed: () => tapped = true,
              child: const Text('Deshabilitado'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('disabled-cta')));
    await tester.pump();

    expect(tapped, isFalse);
  });
}
