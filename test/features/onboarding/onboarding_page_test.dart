import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:libermatch/app/router/app_routes.dart';
import 'package:libermatch/features/authentication/data/auth_repository.dart';
import 'package:libermatch/features/authentication/domain/access_state.dart';
import 'package:libermatch/features/authentication/presentation/state/access_controller.dart';
import 'package:libermatch/features/discovery/domain/entities/discovery_profile.dart';
import 'package:libermatch/features/onboarding/data/device_location_service.dart';
import 'package:libermatch/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:libermatch/features/onboarding/presentation/onboarding_page.dart';
import 'package:libermatch/features/onboarding/presentation/state/onboarding_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('OnboardingController', () {
    test('validates 18+ birthdate and revokes affinity label on opt-out', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(onboardingControllerProvider.notifier);

      // Step 0: community rules
      expect(container.read(onboardingControllerProvider).canProceed, isTrue);
      expect(notifier.nextStep(), isTrue);

      // Step 1: name
      expect(container.read(onboardingControllerProvider).canProceed, isFalse);
      notifier.updateName('Luciano');
      expect(container.read(onboardingControllerProvider).canProceed, isTrue);
      expect(notifier.nextStep(), isTrue);

      // Step 2: birthdate must be 18+
      notifier.updateBirthDate(DateTime(DateTime.now().year - 16));
      expect(container.read(onboardingControllerProvider).canProceed, isFalse);

      notifier.updateBirthDate(DateTime(1998, 5, 10));
      expect(container.read(onboardingControllerProvider).canProceed, isTrue);

      // Consent defaults to false and revoking clears label
      expect(
        container
            .read(onboardingControllerProvider)
            .profile
            .politicalAffinityConsent,
        isFalse,
      );
      notifier.setPoliticalAffinityConsent(true);
      notifier.selectPoliticalAffinity('Liberal clásico');
      expect(
        container
            .read(onboardingControllerProvider)
            .profile
            .politicalAffinityLabel,
        'Liberal clásico',
      );

      notifier.setPoliticalAffinityConsent(false);
      expect(
        container
            .read(onboardingControllerProvider)
            .profile
            .politicalAffinityLabel,
        isNull,
      );
    });

    test('allows only one intention to be selected at a time', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(onboardingControllerProvider.notifier);
      final first = ConnectionIntention.values.first;
      final second = ConnectionIntention.values.last;

      notifier.toggleIntention(first);
      expect(container.read(onboardingControllerProvider).profile.intentions, {
        first,
      });

      notifier.toggleIntention(second);
      expect(container.read(onboardingControllerProvider).profile.intentions, {
        second,
      });

      notifier.toggleIntention(second);
      expect(
        container.read(onboardingControllerProvider).profile.intentions,
        isEmpty,
      );
    });

    test(
      'blocks completion on server error and succeeds on retry with manual city',
      () async {
        final fakeAuth = _FailingThenSucceedingAuthRepository();
        final container = ProviderContainer(
          overrides: [authRepositoryProvider.overrideWithValue(fakeAuth)],
        );
        addTearDown(container.dispose);

        final notifier = container.read(onboardingControllerProvider.notifier);
        notifier.updateName('Luciano');
        notifier.updateBirthDate(DateTime(1998, 5, 10));
        notifier.updateCity('Córdoba, CBA');

        expect(
          container.read(onboardingControllerProvider).profile.city,
          'Córdoba, CBA',
        );
        expect(
          container.read(onboardingControllerProvider).profile.locationDetected,
          isTrue,
        );

        final firstAttempt = await notifier.completeOnboarding();
        expect(firstAttempt, isFalse);
        expect(
          container.read(onboardingControllerProvider).saveError,
          isNotNull,
        );
        expect(
          container.read(onboardingControllerProvider).profile.isCompleted,
          isFalse,
        );

        fakeAuth.shouldFail = false;
        final retryAttempt = await notifier.completeOnboarding();
        expect(retryAttempt, isTrue);
        expect(container.read(onboardingControllerProvider).saveError, isNull);
        expect(
          container.read(onboardingControllerProvider).profile.isCompleted,
          isTrue,
        );
      },
    );

    test(
      'inherits birthDate from AccessController and skips duplicate birthdate step',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final confirmedDate = DateTime(1997, 8, 20);
        container
            .read(accessControllerProvider.notifier)
            .confirmBirthDate(confirmedDate);

        final notifier = container.read(onboardingControllerProvider.notifier);
        expect(
          container.read(onboardingControllerProvider).profile.birthDate,
          confirmedDate,
        );

        expect(notifier.nextStep(), isTrue); // 0 -> 1
        notifier.updateName('Luciano');
        expect(notifier.nextStep(), isTrue); // 1 -> 3 (skips step 2)
        expect(container.read(onboardingControllerProvider).currentStep, 3);

        notifier.previousStep(); // 3 -> 1 (skips step 2)
        expect(container.read(onboardingControllerProvider).currentStep, 1);
      },
    );

    test(
      'resets onboarding state when account is deleted or signed out',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final accessNotifier = container.read(
          accessControllerProvider.notifier,
        );
        accessNotifier.confirmBirthDate(DateTime(1998, 5, 10));
        accessNotifier.signInLocally();

        final onboardingNotifier = container.read(
          onboardingControllerProvider.notifier,
        );
        onboardingNotifier.updateName('Luciano');
        expect(
          container.read(onboardingControllerProvider).profile.name,
          'Luciano',
        );

        await accessNotifier.deleteAccount();
        expect(
          container.read(onboardingControllerProvider).profile.name,
          isEmpty,
        );
        expect(container.read(onboardingControllerProvider).currentStep, 0);
      },
    );
  });

  testWidgets('completes full 12-step onboarding wizard and navigates home', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: AppRoutes.onboarding,
      routes: [
        GoRoute(
          path: AppRoutes.onboarding,
          name: AppRoutes.onboardingName,
          builder: (_, _) => const OnboardingPage(),
        ),
        GoRoute(
          path: AppRoutes.discovery,
          name: AppRoutes.discoveryName,
          builder: (_, _) => const Scaffold(body: Text('Discovery Home')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceLocationServiceProvider.overrideWithValue(
            const _FakeDeviceLocationService(),
          ),
          onboardingControllerProvider.overrideWith(
            () => _PreSeededAdultOnboardingController(),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    // Step 1/11: Community rules
    expect(find.text('Bienvenido a LiberMatch'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding-continue-button')),
    );
    await tester.pumpAndSettle();

    // Step 2/11: Name + confirmation dialog
    expect(find.text('¿Cuál es tu nombre?'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey<String>('onboarding-name-input')),
      'Valentina',
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding-continue-button')),
    );
    await tester.pumpAndSettle();
    expect(find.text('¡Hola, Valentina!'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding-confirm-name-go')),
    );
    await tester.pumpAndSettle();

    // Step 3/11: Birthdate (pre-seeded as adult)
    expect(find.text('¿Tu cumple?'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding-continue-button')),
    );
    await tester.pumpAndSettle();

    // Step 4/11: Gender (mandatory)
    expect(find.text('¿Cuál es tu género?'), findsOneWidget);
    await tester.tap(find.text(GenderOption.woman.label));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding-continue-button')),
    );
    await tester.pumpAndSettle();

    // Step 5/11: Looking for
    expect(find.text('¿A quiénes te interesa ver?'), findsOneWidget);
    await tester.tap(find.text(LookingForOption.men.label));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding-continue-button')),
    );
    await tester.pumpAndSettle();

    // Step 6/11: Intentions
    expect(find.text('¿Qué estás buscando?'), findsOneWidget);
    expect(find.text('💘'), findsOneWidget);
    await tester.tap(find.text(ConnectionIntention.seriousRelationship.label));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding-continue-button')),
    );
    await tester.pumpAndSettle();

    // Step 7/12: Study / occupation (skippable)
    expect(find.text('Estudios y ocupación'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('onboarding-top-skip')));
    await tester.pumpAndSettle();

    // Step 8/11: Habits (select one and continue)
    expect(find.text('Hablemos sobre hábitos'), findsOneWidget);
    await tester.tap(find.text('A menudo'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding-continue-button')),
    );
    await tester.pumpAndSettle();

    // Step 9/11: Photos 3x2 grid (mandatory, not skippable)
    expect(find.text('Agregá fotos recientes'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('onboarding-top-skip')),
      findsNothing,
    );
    expect(find.text('1/6'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding-continue-button')),
    );
    await tester.pumpAndSettle();

    // Step 10/12: Interests (skippable, optional up to 6)
    expect(find.text('Tus intereses'), findsOneWidget);
    expect(find.text('0/6'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('onboarding-top-skip')),
      findsOneWidget,
    );
    await tester.tap(find.text('Café'));
    await tester.pumpAndSettle();
    expect(find.text('1/6'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding-continue-button')),
    );
    await tester.pumpAndSettle();

    // Step 11/12: Story & featured prompt (skippable)
    expect(find.text('Tu historia'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('onboarding-top-skip')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding-prompt-selector')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('No son vacaciones si no...'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('onboarding-prompt-input')),
      'Hay un buen café de especialidad cerca.',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('onboarding-bio-input')),
      'Ilustradora y fan del café de especialidad.',
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding-continue-button')),
    );
    await tester.pumpAndSettle();

    // Step 12/12: Device location + optional affinity
    expect(find.text('Ciudad y afinidad'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding-detect-location')),
    );
    await tester.pumpAndSettle();

    final switchWidget = tester.widget<Switch>(
      find.byKey(const ValueKey<String>('onboarding-affinity-switch')),
    );
    expect(switchWidget.value, isFalse);

    await tester.tap(
      find.byKey(const ValueKey<String>('onboarding-skip-button')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Discovery Home'), findsOneWidget);
  });
}

class _FakeDeviceLocationService extends DeviceLocationService {
  const _FakeDeviceLocationService();

  @override
  Future<DeviceLocationResult> detectLocation() async {
    return const DeviceLocationSuccess(
      city: 'Palermo, CABA',
      latitude: -34.58,
      longitude: -58.42,
    );
  }
}

class _PreSeededAdultOnboardingController extends OnboardingController {
  @override
  OnboardingState build() {
    return OnboardingState(
      currentStep: 0,
      profile: OnboardingProfile(
        birthDate: DateTime(1998, 5, 10),
        city: 'Buenos Aires, CABA',
      ),
    );
  }
}

class _FailingThenSucceedingAuthRepository implements AuthRepository {
  bool shouldFail = true;

  @override
  Future<bool> refreshSession() async => false;

  @override
  Stream<AuthChangeEvent> get authEvents => const Stream.empty();

  @override
  AccessState currentSessionAccessState() =>
      AccessState.authenticatedAdult(birthDate: DateTime(1998, 5, 10));

  @override
  Future<AccessState> fetchCurrentUserAccessState() async =>
      currentSessionAccessState();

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
  Future<void> saveOnboardingProfile(OnboardingProfile profile) async {
    if (shouldFail) {
      throw StateError('Network error');
    }
  }

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<void> signOut() async {}
}
