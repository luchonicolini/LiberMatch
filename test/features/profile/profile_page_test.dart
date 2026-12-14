import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:libermatch/app/router/app_routes.dart';
import 'package:libermatch/app/theme/app_theme.dart';
import 'package:libermatch/features/discovery/domain/entities/discovery_profile.dart';
import 'package:libermatch/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:libermatch/features/profile/domain/profile_completion.dart';
import 'package:libermatch/features/profile/presentation/profile_page.dart';
import 'package:libermatch/features/settings/presentation/settings_page.dart';

void main() {
  Widget buildProfile({ValueChanged<String>? onSectionSelected}) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => ProfilePage(onSectionSelected: onSectionSelected),
        ),
        GoRoute(
          path: AppRoutes.settings,
          builder: (_, _) => const SettingsPage(),
        ),
      ],
    );
    return ProviderScope(
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
  }

  testWidgets(
    'renders editorial My Space header, identity card, and sections',
    (tester) async {
      await tester.pumpWidget(buildProfile());
      await tester.pumpAndSettle();

      expect(find.text('Mi espacio'), findsOneWidget);
      expect(find.text('Valentina, 29'), findsOneWidget);
      expect(find.text('Palermo, CABA'), findsOneWidget);
      expect(find.text('Perfil completo'), findsNothing);
      expect(find.text('Ver mi perfil'), findsNothing);
      expect(find.text('Perfil en preparación'), findsOneWidget);
      expect(find.text('Ver cómo me ven'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Retrato de perfil de Valentina'),
        findsOneWidget,
      );
      expect(find.text('Mi cuenta'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Privacidad y visibilidad'),
        200,
      );
      expect(find.text('Seguridad'), findsWidgets);
      await tester.scrollUntilVisible(find.text('Preferencias'), 200);
      expect(find.text('Preferencias'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Soporte'), 200);
      expect(find.text('Soporte'), findsOneWidget);
    },
  );

  testWidgets(
    'invokes onSectionSelected when tapping preview, settings, or rows',
    (tester) async {
      final selected = <String>[];

      await tester.pumpWidget(buildProfile(onSectionSelected: selected.add));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('profile_settings')));
      await tester.tap(find.byKey(const Key('profile_preview')));
      await tester.ensureVisible(
        find.byKey(const Key('profile_row_Editar perfil')),
      );
      await tester.tap(find.byKey(const Key('profile_row_Editar perfil')));
      await tester.pumpAndSettle();

      expect(selected, ['Ajustes', 'Vista previa del perfil', 'Editar perfil']);
    },
  );

  testWidgets(
    'maintains accessible touch targets and 200% text scaling without overflow',
    (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: buildProfile(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      final settingsSize = tester.getSize(
        find.byKey(const Key('profile_settings')),
      );
      expect(settingsSize.width, greaterThanOrEqualTo(48));
      expect(settingsSize.height, greaterThanOrEqualTo(48));

      final previewSize = tester.getSize(
        find.byKey(const Key('profile_preview')),
      );
      expect(previewSize.height, greaterThanOrEqualTo(48));
    },
  );

  testWidgets('opens profile preview, edit profile, and settings sheets', (
    tester,
  ) async {
    await tester.pumpWidget(buildProfile());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile_preview')));
    await tester.pumpAndSettle();
    expect(find.text('Así te ven en LiberMatch'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('profile_row_Editar perfil')),
    );
    await tester.tap(find.byKey(const Key('profile_row_Editar perfil')));
    await tester.pumpAndSettle();
    expect(find.text('Guardar cambios'), findsOneWidget);
    await tester.ensureVisible(find.text('Guardar cambios'));
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('profile_settings')),
      -200,
    );
    await tester.tap(find.byKey(const Key('profile_settings')));
    await tester.pumpAndSettle();
    expect(find.text('Configuración'), findsOneWidget);
  });

  test(
    'ProfileCompletion calculates real percentage and ignores optional fields',
    () {
      const empty = OnboardingProfile(photoLabels: []);
      final emptyEval = ProfileCompletion.evaluate(empty);
      expect(emptyEval.isComplete, isFalse);
      expect(emptyEval.percent, 17); // city defaults to Buenos Aires, CABA
      expect(emptyEval.nextTarget, ProfileCompletionTarget.photos);

      const complete = OnboardingProfile(
        name: 'Valentina',
        photoLabels: ['Foto principal'],
        bio: 'Café y arquitectura.',
        intentions: {ConnectionIntention.seriousRelationship},
        city: 'Buenos Aires, CABA',
        interests: ['Café', 'Lectura'],
      );
      final completeEval = ProfileCompletion.evaluate(complete);
      expect(completeEval.isComplete, isTrue);
      expect(completeEval.percent, 100);
    },
  );
}
