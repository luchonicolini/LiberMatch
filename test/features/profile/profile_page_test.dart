import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/theme/app_theme.dart';
import 'package:libermatch/features/profile/presentation/profile_page.dart';

void main() {
  Widget buildProfile({ValueChanged<String>? onSectionSelected}) {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light,
        home: ProfilePage(onSectionSelected: onSectionSelected),
      ),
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
      expect(find.text('Perfil completo'), findsOneWidget);
      expect(find.text('Ver cómo me ven'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Retrato de perfil de Valentina'),
        findsOneWidget,
      );
      expect(find.text('Tu perfil'), findsOneWidget);
      expect(find.text('Preferencias'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Cuenta'), 200);
      expect(find.text('Cuenta'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('LiberMatch · v0.1.0 (1)'),
        200,
      );
      expect(find.text('LiberMatch · v0.1.0 (1)'), findsOneWidget);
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
      find.byKey(const Key('profile_row_Ajustes')),
      200,
    );
    await tester.tap(find.byKey(const Key('profile_row_Ajustes')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('settings_test_onboarding_button')),
      findsOneWidget,
    );
  });
}
