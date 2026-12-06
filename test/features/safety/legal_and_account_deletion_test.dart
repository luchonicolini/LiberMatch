import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/configuration/app_config.dart';
import 'package:libermatch/app/configuration/app_config_provider.dart';
import 'package:libermatch/app/theme/app_theme.dart';
import 'package:libermatch/features/authentication/data/auth_repository.dart';
import 'package:libermatch/features/authentication/domain/access_state.dart';
import 'package:libermatch/features/authentication/presentation/register_page.dart';
import 'package:libermatch/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:libermatch/features/profile/presentation/widgets/profile_edit_sheets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository implements AuthRepository {
  int deleteAccountCalls = 0;

  @override
  Future<bool> refreshSession() async => false;

  @override
  Stream<AuthChangeEvent> get authEvents => const Stream.empty();

  @override
  AccessState currentSessionAccessState() =>
      AccessState.authenticatedAdult(birthDate: DateTime(1995, 6, 12));

  @override
  Future<AccessState> fetchCurrentUserAccessState() async =>
      AccessState.authenticatedAdult(birthDate: DateTime(1995, 6, 12));

  @override
  Future<OnboardingProfile?> fetchOnboardingProfile() async => null;

  @override
  Future<void> updateDiscoveryEnabled(bool enabled) async {}

  @override
  Future<void> resendConfirmationEmail(String email) async {}

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<AccessState> updatePassword(String newPassword) async =>
      currentSessionAccessState();

  @override
  Future<AccessState> signInWithEmail(String email, String password) async =>
      currentSessionAccessState();

  @override
  Future<AccessState> signUpWithEmail(String email, String password) async =>
      currentSessionAccessState();

  @override
  Future<AccessState> signInWithGoogle() async => currentSessionAccessState();

  @override
  Future<void> saveOnboardingProfile(OnboardingProfile profile) async {}

  @override
  Future<void> deleteAccount() async {
    deleteAccountCalls += 1;
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  group('Play Store legal & account deletion compliance', () {
    testWidgets(
      'RegisterPage opens Terms and Privacy legal sheets without overflow at 200% scale',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.light,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(2.0)),
                child: child!,
              ),
              home: const RegisterPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('register_open_terms')),
        );
        await tester.tap(find.byKey(const Key('register_open_terms')));
        await tester.pumpAndSettle();

        expect(
          find.text('1. Servicio exclusivo para mayores de 18 años'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.byKey(const Key('register_open_privacy')),
        );
        await tester.tap(find.byKey(const Key('register_open_privacy')));
        await tester.pumpAndSettle();

        expect(
          find.text('1. Minimización de datos (Ley 25.326)'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('SecurityCenterSheet opens +18 and CSAE safety standards', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: SecurityCenterSheet()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const Key('security_open_csae_standards')),
      );
      await tester.tap(find.byKey(const Key('security_open_csae_standards')));
      await tester.pumpAndSettle();

      expect(find.text('2. Tolerancia cero ante CSAE / CSAM'), findsOneWidget);
    });

    testWidgets(
      'AccountAccessSheet invokes server deleteAccount on confirmation',
      (tester) async {
        final fakeAuth = _FakeAuthRepository();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(
                const AppConfig(
                  environment: AppEnvironment.production,
                  supabaseUrl: 'https://vvdlyaczgthxrpjdywax.supabase.co',
                  supabaseAnonKey: 'sb_publishable_test_key',
                ),
              ),
              authRepositoryProvider.overrideWithValue(fakeAuth),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const AccountAccessSheet(),
                    ),
                    child: const Text('Abrir acceso'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Abrir acceso'));
        await tester.pumpAndSettle();

        expect(find.text('Eliminar mi cuenta y datos'), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const Key('account_delete_button')),
        );
        await tester.tap(find.byKey(const Key('account_delete_button')));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key('account_confirm_delete_button')),
        );
        await tester.pumpAndSettle();

        expect(fakeAuth.deleteAccountCalls, 1);
      },
    );

    testWidgets(
      'SettingsSheet hides Onboarding test shortcut in production environment',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(
                const AppConfig(environment: AppEnvironment.production),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const Scaffold(body: SettingsSheet()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('settings_test_onboarding_button')),
          findsNothing,
        );
      },
    );
  });
}
