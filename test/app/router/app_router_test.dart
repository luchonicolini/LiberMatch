import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/app.dart';
import 'package:libermatch/app/configuration/app_config.dart';
import 'package:libermatch/app/configuration/app_config_provider.dart';
import 'package:libermatch/app/router/app_router.dart';
import 'package:libermatch/app/router/app_routes.dart';
import 'package:libermatch/features/authentication/domain/access_state.dart';
import 'package:libermatch/features/onboarding/presentation/onboarding_page.dart';

import '../../helpers/test_app.dart';

void main() {
  group('createAppRouter', () {
    test('exposes named locations for every conceptual destination', () {
      final router = createAppRouter();
      addTearDown(router.dispose);

      expect(router.namedLocation(AppRoutes.loginName), AppRoutes.login);
      expect(router.namedLocation(AppRoutes.ageGateName), AppRoutes.ageGate);
      expect(
        router.namedLocation(AppRoutes.onboardingName),
        AppRoutes.onboarding,
      );
      expect(
        router.namedLocation(AppRoutes.discoveryName),
        AppRoutes.discovery,
      );
      expect(router.namedLocation(AppRoutes.likesName), AppRoutes.likes);
      expect(
        router.namedLocation(AppRoutes.messagingName),
        AppRoutes.messaging,
      );
      expect(router.namedLocation(AppRoutes.profileName), AppRoutes.profile);
    });
  });

  group('AccessState.isAtLeast18', () {
    final reference = DateTime(2026, 12, 1);

    test('returns true on exact 18th birthday and older', () {
      expect(
        AccessState.isAtLeast18(
          DateTime(2008, 12, 1),
          referenceDate: reference,
        ),
        isTrue,
      );
      expect(
        AccessState.isAtLeast18(
          DateTime(2000, 1, 15),
          referenceDate: reference,
        ),
        isTrue,
      );
    });

    test('returns false one day before 18th birthday and younger', () {
      expect(
        AccessState.isAtLeast18(
          DateTime(2008, 12, 2),
          referenceDate: reference,
        ),
        isFalse,
      );
      expect(
        AccessState.isAtLeast18(
          DateTime(2012, 5, 10),
          referenceDate: reference,
        ),
        isFalse,
      );
    });
  });

  group('access and age-gate guards', () {
    testWidgets(
      'starts on /welcome, opens /login, and jumps to /onboarding in test mode without restrictions',
      (tester) async {
        await tester.pumpWidget(const ProviderScope(child: LiberMatchApp()));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('welcome_sign_in')), findsOneWidget);
        await tester.tap(find.byKey(const Key('welcome_sign_in')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('login_submit')), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const Key('login_google_button')),
        );
        await tester.tap(find.byKey(const Key('login_google_button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('login_submit')), findsNothing);
        expect(find.byType(OnboardingPage), findsOneWidget);

        await tester.tap(find.byKey(const Key('onboarding_back_button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('login_submit')), findsOneWidget);
        expect(find.byType(OnboardingPage), findsNothing);
      },
    );

    testWidgets(
      'opens password recovery and returns to login with the back button',
      (tester) async {
        await tester.pumpWidget(const ProviderScope(child: LiberMatchApp()));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('welcome_sign_in')));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('¿Olvidaste tu contraseña?'));
        await tester.tap(find.text('¿Olvidaste tu contraseña?'));
        await tester.pumpAndSettle();

        expect(find.text('Recuperar acceso'), findsOneWidget);

        await tester.tap(find.byKey(const Key('forgot_password_back')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('login_submit')), findsOneWidget);
        expect(find.text('Recuperar acceso'), findsNothing);
      },
    );

    testWidgets(
      'starts on /welcome and blocks /discovery when unauthenticated and gate enabled',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [requireAuthGateProvider.overrideWithValue(true)],
            child: const LiberMatchApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('welcome_sign_in')), findsOneWidget);
        expect(find.text('Valentina 28'), findsNothing);

        final container = ProviderScope.containerOf(
          tester.element(find.byType(LiberMatchApp)),
        );
        container.read(appRouterProvider).go(AppRoutes.discovery);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('welcome_sign_in')), findsOneWidget);
        expect(find.text('Valentina 28'), findsNothing);
      },
    );

    testWidgets(
      'redirects to /age-gate when authenticated without 18+ confirmation and blocks under-18',
      (tester) async {
        await tester.pumpWidget(
          buildTestApp(
            requireAuthGate: true,
            accessState: const AccessState(
              isAuthenticated: true,
              isAgeVerified18Plus: false,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Confirmá tu mayoría de edad'), findsOneWidget);
        expect(find.text('Valentina 28'), findsNothing);

        await tester.enterText(find.byKey(const Key('age_gate_day')), '10');
        await tester.enterText(find.byKey(const Key('age_gate_month')), '05');
        await tester.enterText(find.byKey(const Key('age_gate_year')), '2012');
        await tester.tap(find.byKey(const Key('age_gate_submit')));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'LiberMatch es exclusiva para personas mayores de 18 años.',
          ),
          findsOneWidget,
        );
        expect(find.text('Valentina 28'), findsNothing);
      },
    );

    testWidgets(
      'allows entering /discovery after passing login and 18+ age gate',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [requireAuthGateProvider.overrideWithValue(true)],
            child: const LiberMatchApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('welcome_sign_in')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('login_email')),
          'valentina@correo.com',
        );
        await tester.enterText(
          find.byKey(const Key('login_password')),
          'secreto123',
        );
        await tester.ensureVisible(find.byKey(const Key('login_submit')));
        await tester.tap(find.byKey(const Key('login_submit')));
        await tester.pumpAndSettle();

        expect(find.text('Confirmá tu mayoría de edad'), findsOneWidget);

        await tester.enterText(find.byKey(const Key('age_gate_day')), '15');
        await tester.enterText(find.byKey(const Key('age_gate_month')), '03');
        await tester.enterText(find.byKey(const Key('age_gate_year')), '1998');
        await tester.tap(find.byKey(const Key('age_gate_submit')));
        await tester.pumpAndSettle();

        expect(find.text('Paso 01 / 11'), findsOneWidget);
        expect(find.text('Bienvenido a LiberMatch'), findsOneWidget);
      },
    );
  });

  group('navigation when authenticated and 18+', () {
    testWidgets('starts on the Discover destination', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Valentina 28'), findsOneWidget);
    });

    testWidgets('switches between all four destinations', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.favorite_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Les gustaste (2)'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chat_bubble_outline));
      await tester.pumpAndSettle();
      expect(find.text('Conversaciones'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      expect(find.text('Ver cómo me ven'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.explore_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Valentina 28'), findsOneWidget);
    });
  });

  group('requireAuthGateProvider fail-closed', () {
    test('enforces auth gate in production even without Supabase keys', () {
      final prodContainer = ProviderContainer(
        overrides: [
          appConfigProvider.overrideWithValue(
            const AppConfig(environment: AppEnvironment.production),
          ),
        ],
      );
      addTearDown(prodContainer.dispose);
      expect(prodContainer.read(requireAuthGateProvider), isTrue);

      final devContainer = ProviderContainer(
        overrides: [
          appConfigProvider.overrideWithValue(
            const AppConfig(environment: AppEnvironment.development),
          ),
        ],
      );
      addTearDown(devContainer.dispose);
      expect(devContainer.read(requireAuthGateProvider), isFalse);
    });
  });
}
