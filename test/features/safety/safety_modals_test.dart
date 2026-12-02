import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/theme/app_theme.dart';
import 'package:libermatch/features/connections/presentation/state/connections_controller.dart';
import 'package:libermatch/features/discovery/data/repositories/mock_discovery_repository.dart';
import 'package:libermatch/features/discovery/domain/entities/discovery_preferences.dart';
import 'package:libermatch/features/discovery/presentation/pages/discovery_profile_detail_page.dart';
import 'package:libermatch/features/messaging/presentation/pages/chat_page.dart';
import 'package:libermatch/features/safety/domain/entities/report_reason.dart';
import 'package:libermatch/features/safety/presentation/widgets/block_profile_dialog.dart';
import 'package:libermatch/features/safety/presentation/widgets/report_profile_sheet.dart';

void main() {
  testWidgets(
    'ReportProfileSheet requires a reason, accepts optional details, and confirms',
    (tester) async {
      ReportSubmission? result;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showReportProfileSheet(
                    context,
                    profileName: 'Valentina',
                  );
                },
                child: const Text('Abrir reporte'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir reporte'));
      await tester.pumpAndSettle();

      expect(find.text('Reportar a Valentina'), findsOneWidget);

      // Submit without selecting a reason does nothing.
      await tester.tap(find.byKey(const Key('report_submit_button')));
      await tester.pumpAndSettle();
      expect(find.text('Reporte enviado'), findsNothing);

      await tester.tap(find.byKey(const Key('report_reason_harassment')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('report_details_field')),
        'Mensajes ofensivos repetidos',
      );
      await tester.tap(find.byKey(const Key('report_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Reporte enviado'), findsOneWidget);
      expect(find.text('Bloquear también a Valentina'), findsOneWidget);

      await tester.tap(find.byKey(const Key('report_done_button')));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.reason, ReportReason.harassment);
      expect(result!.details, 'Mensajes ofensivos repetidos');
      expect(result!.alsoBlock, isTrue);
    },
  );

  testWidgets(
    'BlockProfileDialog returns true on confirm and false on cancel',
    (tester) async {
      bool? result;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showBlockProfileDialog(
                    context,
                    profileName: 'Mateo',
                  );
                },
                child: const Text('Abrir bloqueo'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir bloqueo'));
      await tester.pumpAndSettle();
      expect(find.text('¿Bloquear a Mateo?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('block_cancel_button')));
      await tester.pumpAndSettle();
      expect(result, isFalse);

      await tester.tap(find.text('Abrir bloqueo'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('block_confirm_button')));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    },
  );

  testWidgets(
    'DiscoveryProfileDetailPage opens Block dialog and passes profile on confirm',
    (tester) async {
      var passed = false;
      final profile = const MockDiscoveryRepository()
          .fetchProfiles(DiscoveryPreferences.defaults())
          .first;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => DiscoveryProfileDetailPage(
                        profile: profile,
                        onPass: () => passed = true,
                        onConnect: () {},
                      ),
                    ),
                  );
                },
                child: const Text('Ver detalle'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Ver detalle'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Bloquear a Valentina'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bloquear a Valentina'));
      await tester.pumpAndSettle();

      expect(find.text('¿Bloquear a Valentina?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('block_confirm_button')));
      await tester.pumpAndSettle();

      expect(passed, isTrue);
      expect(find.text('Ver detalle'), findsOneWidget);
    },
  );

  testWidgets(
    'ChatPage opens Report sheet from safety menu and removes connection when alsoBlock is enabled',
    (tester) async {
      late ProviderContainer container;

      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              container = ProviderScope.containerOf(context);
              return MaterialApp(
                theme: AppTheme.light,
                home: Scaffold(
                  body: Builder(
                    builder: (innerContext) => TextButton(
                      onPressed: () {
                        Navigator.of(innerContext).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                const ChatPage(matchId: 'match-sofia'),
                          ),
                        );
                      },
                      child: const Text('Abrir chat'),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Abrir chat'));
      await tester.pumpAndSettle();

      expect(container.read(connectionsControllerProvider), isNotEmpty);

      await tester.tap(find.byKey(const Key('chat_safety_menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reportar a Sofía'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('report_reason_spam_or_scam')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('report_submit_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('report_done_button')));
      await tester.pumpAndSettle();

      expect(container.read(connectionsControllerProvider), isEmpty);
      expect(find.text('Abrir chat'), findsOneWidget);
    },
  );

  testWidgets(
    'Safety modals support 200% text scaling without layout overflow',
    (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: BlockProfileDialog(profileName: 'Valentina'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
