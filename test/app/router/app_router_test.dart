import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/router/app_router.dart';
import 'package:libermatch/app/router/app_routes.dart';

import '../../helpers/test_app.dart';

void main() {
  group('createAppRouter', () {
    test('exposes named locations for every conceptual destination', () {
      final router = createAppRouter();
      addTearDown(router.dispose);

      expect(
        router.namedLocation(AppRoutes.discoveryName),
        AppRoutes.discovery,
      );
      expect(
        router.namedLocation(AppRoutes.connectionsName),
        AppRoutes.connections,
      );
      expect(
        router.namedLocation(AppRoutes.messagingName),
        AppRoutes.messaging,
      );
      expect(router.namedLocation(AppRoutes.profileName), AppRoutes.profile);
    });
  });

  group('navigation', () {
    testWidgets('starts on the Discover destination', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.textContaining('Explorar perfiles'), findsOneWidget);
      expect(find.text('Implementación pendiente'), findsOneWidget);
    });

    testWidgets('switches between all four destinations', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.group_outlined));
      await tester.pumpAndSettle();
      expect(find.textContaining('Consultar matches'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chat_bubble_outline));
      await tester.pumpAndSettle();
      expect(find.textContaining('Acceder a conversaciones'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Consultar y gestionar el perfil propio'),
        findsOneWidget,
      );

      await tester.tap(find.byIcon(Icons.explore_outlined));
      await tester.pumpAndSettle();
      expect(find.textContaining('Explorar perfiles'), findsOneWidget);
    });
  });
}
