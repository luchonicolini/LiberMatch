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

  testWidgets('renders the approved editorial My Space structure', (
    tester,
  ) async {
    await tester.pumpWidget(buildProfile());
    await tester.pumpAndSettle();

    expect(find.text('MI ESPACIO'), findsOneWidget);
    expect(find.text('Tu perfil'), findsOneWidget);
    expect(find.text('Sumá tu nombre y una foto para empezar'), findsOneWidget);
    expect(find.text('Faltan datos'), findsOneWidget);
    expect(find.text('Ver cómo me ven'), findsOneWidget);

    expect(find.text('Perfil'), findsOneWidget);
    expect(find.text('Editar información y fotografías'), findsOneWidget);
    expect(find.text('Descubrimiento'), findsOneWidget);
    expect(find.text('Preferencias y disponibilidad'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Cuenta y sesión'), 200);
    expect(find.text('Privacidad y seguridad'), findsOneWidget);
    expect(find.text('Consentimientos y protección'), findsOneWidget);
    expect(find.text('Cuenta y sesión'), findsOneWidget);
    expect(find.text('Acceso y administración de cuenta'), findsOneWidget);

    expect(find.text('Ver mi perfil'), findsNothing);
    expect(find.text('Ajustes'), findsNothing);
    expect(find.text('LiberMatch · v0.1.0 (1)'), findsNothing);
  });

  testWidgets('invokes onSectionSelected for gear, preview, and rows', (
    tester,
  ) async {
    final selected = <String>[];

    await tester.pumpWidget(buildProfile(onSectionSelected: selected.add));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile_settings')));
    await tester.tap(find.byKey(const Key('profile_preview')));
    await tester.ensureVisible(find.byKey(const Key('profile_row_perfil')));
    await tester.tap(find.byKey(const Key('profile_row_perfil')));
    await tester.ensureVisible(
      find.byKey(const Key('profile_row_descubrimiento')),
    );
    await tester.tap(find.byKey(const Key('profile_row_descubrimiento')));
    await tester.ensureVisible(find.byKey(const Key('profile_row_privacidad')));
    await tester.tap(find.byKey(const Key('profile_row_privacidad')));
    await tester.ensureVisible(find.byKey(const Key('profile_row_cuenta')));
    await tester.tap(find.byKey(const Key('profile_row_cuenta')));
    await tester.pumpAndSettle();

    expect(selected, [
      'Ajustes',
      'Vista previa del perfil',
      'Perfil',
      'Descubrimiento',
      'Privacidad y seguridad',
      'Cuenta y sesión',
    ]);
  });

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

  testWidgets('opens preview, edit, privacy, account, and settings sheets', (
    tester,
  ) async {
    await tester.pumpWidget(buildProfile());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile_preview')));
    await tester.pumpAndSettle();
    expect(find.text('Así te ven en LiberMatch'), findsOneWidget);
    expect(find.text('Tu perfil todavía no está listo'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('profile_row_perfil')));
    await tester.tap(find.byKey(const Key('profile_row_perfil')));
    await tester.pumpAndSettle();
    expect(find.text('Editar perfil'), findsOneWidget);
    expect(
      find.textContaining('Los cambios se aplican en esta sesión'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const Key('profile_save_button')));
    await tester.tap(find.byKey(const Key('profile_save_button')));
    await tester.pumpAndSettle();
    expect(find.text('Cambios aplicados en esta sesión.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile_settings')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('settings_test_onboarding_button')),
      findsOneWidget,
    );
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('profile_row_privacidad')));
    await tester.tap(find.byKey(const Key('profile_row_privacidad')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('security_open_terms')), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('profile_row_cuenta')));
    await tester.tap(find.byKey(const Key('profile_row_cuenta')));
    await tester.pumpAndSettle();
    expect(find.text('Cerrar sesión'), findsOneWidget);
  });
}
