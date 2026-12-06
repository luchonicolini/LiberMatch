import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:libermatch/app/theme/app_theme.dart';
import 'package:libermatch/features/discovery/presentation/widgets/discovery_loading_view.dart';

void main() {
  testWidgets('DiscoveryLoadingView renders editorial loading state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: DiscoveryLoadingView()),
      ),
    );

    expect(find.text('DESCUBRIR · EN CURSO'), findsOneWidget);
    expect(find.text('Buscando perfiles\ncerca tuyo'), findsOneWidget);
    expect(
      find.text('Estamos preparando nuevas conexiones según tus preferencias.'),
      findsOneWidget,
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('DiscoveryLoadingView handles reduced motion and 2x text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const MediaQuery(
          data: MediaQueryData(
            disableAnimations: true,
            textScaler: TextScaler.linear(2.0),
          ),
          child: Scaffold(body: DiscoveryLoadingView()),
        ),
      ),
    );

    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Buscando perfiles\ncerca tuyo'), findsOneWidget);
  });
}
