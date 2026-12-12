import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libermatch/app/configuration/app_config.dart';
import 'package:libermatch/app/configuration/app_config_provider.dart';
import 'package:libermatch/features/authentication/data/auth_repository.dart';
import 'package:libermatch/app/theme/app_theme.dart';
import 'package:libermatch/features/discovery/data/repositories/supabase_discovery_repository.dart';
import 'package:libermatch/features/discovery/domain/entities/discovery_profile.dart';
import 'package:libermatch/features/discovery/presentation/widgets/discovery_badges.dart';
import 'package:libermatch/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:libermatch/features/onboarding/presentation/state/onboarding_controller.dart';
import 'package:libermatch/features/profile/data/supabase_profile_photos_repository.dart';
import 'package:libermatch/features/profile/presentation/widgets/profile_photo_grid.dart';
import 'package:libermatch/features/profile/presentation/widgets/profile_preview_sheet.dart';

/// Valid 1x1 transparent PNG for deterministic widget tests without network I/O.
final Uint8List _tinyPngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _FakeProfilePhotosRepository implements ProfilePhotosRepository {
  _FakeProfilePhotosRepository({this.shouldThrowOversize = false});

  final bool shouldThrowOversize;
  final List<String> deletedIds = [];
  int uploadCalls = 0;

  @override
  Future<PickedGalleryPhoto?> pickPhotoFromGallery() async {
    if (shouldThrowOversize) {
      throw StateError('La foto supera el límite máximo de 5 MB.');
    }
    return PickedGalleryPhoto(bytes: _tinyPngBytes, mimeType: 'image/png');
  }

  @override
  Future<SignedProfilePhoto> uploadPhoto({
    required int position,
    required Uint8List bytes,
  }) async {
    uploadCalls += 1;
    return SignedProfilePhoto(
      id: 'remote-photo-$uploadCalls',
      position: position,
      moderationStatus: 'pending_review',
      signedUrl: 'https://example.supabase.co/signed/photo-$uploadCalls.png',
    );
  }

  @override
  Future<void> deletePhoto(String photoId) async {
    deletedIds.add(photoId);
  }

  @override
  Future<List<SignedProfilePhoto>> fetchOwnSignedPhotos() async => const [];

  @override
  Future<Map<String, List<SignedProfilePhoto>>> fetchSignedPhotosForUsers(
    List<String> userIds,
  ) async => const {};
}

const AppConfig _supabaseEnabledConfig = AppConfig(
  environment: AppEnvironment.development,
  supabaseUrl: 'https://vvdlyaczgthxrpjdywax.supabase.co',
  supabaseAnonKey: 'sb_publishable_test_key',
);

void main() {
  group('Private profile photos integration', () {
    test(
      'requires at least 1 picked photo in Supabase mode and uploads/deletes slots',
      () async {
        final fakeRepo = _FakeProfilePhotosRepository();
        final container = ProviderContainer(
          overrides: [
            appConfigProvider.overrideWithValue(_supabaseEnabledConfig),
            authRepositoryProvider.overrideWithValue(null),
            profilePhotosRepositoryProvider.overrideWithValue(fakeRepo),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(onboardingControllerProvider.notifier);

        // Starts with 0 photos when Supabase config is active.
        expect(
          container.read(onboardingControllerProvider).profile.photoLabels,
          isEmpty,
        );

        // Pick 2 photos with immediate server upload.
        expect(await notifier.pickAndAddPhoto(uploadImmediately: true), isTrue);
        expect(await notifier.pickAndAddPhoto(uploadImmediately: true), isTrue);

        final afterUpload = container
            .read(onboardingControllerProvider)
            .profile;
        expect(afterUpload.photoSlots, hasLength(2));
        expect(afterUpload.photoSlots.first.remoteId, 'remote-photo-1');
        expect(afterUpload.photoSlots.first.isPendingReview, isTrue);
        expect(afterUpload.photoLabels, ['Foto principal', 'Foto 2']);

        // Removing first photo deletes remote binary and re-labels remaining slot.
        await notifier.removePhotoSlotAt(0);
        expect(fakeRepo.deletedIds, ['remote-photo-1']);

        final afterDelete = container
            .read(onboardingControllerProvider)
            .profile;
        expect(afterDelete.photoSlots, hasLength(1));
        expect(afterDelete.photoLabels, ['Foto principal']);

        // Cannot delete the last remaining active photo.
        await notifier.removePhotoSlotAt(0);
        expect(
          container.read(onboardingControllerProvider).profile.photoSlots,
          hasLength(1),
        );
      },
    );

    test(
      'maps signed URLs into DiscoveryProfile photos and falls back when unapproved',
      () {
        final row = <String, dynamic>{
          'id': 'user-123',
          'display_name': 'Camila',
          'birth_date': '1996-04-15',
          'city': 'Recoleta, CABA',
          'distance_band': 'under_5_km',
          'bio': 'Arquitectura y libros.',
          'occupation': 'Arquitecta',
          'exercise_habit': 'A menudo',
          'pets_habit': 'Perro',
          'prompt_question': 'Mi fin de semana ideal incluye...',
          'prompt_answer': 'Café de especialidad y caminata.',
          'intentions': ['seriousRelationship'],
          'interests': ['Café'],
          'is_verified': true,
          'is_founder_gold': false,
          'founder_gold_visible': false,
        };

        final withoutSigned =
            SupabaseDiscoveryRepository.mapRowToDiscoveryProfile(row);
        expect(withoutSigned, isNotNull);
        expect(withoutSigned!.photos.single.networkUrl, isNull);
        expect(withoutSigned.occupation, 'Arquitecta');
        expect(withoutSigned.promptAnswer, 'Café de especialidad y caminata.');
        expect(withoutSigned.lifestyle, hasLength(2));

        final withSigned = SupabaseDiscoveryRepository.mapRowToDiscoveryProfile(
          row,
          signedPhotos: const [
            SignedProfilePhoto(
              id: 'p-1',
              position: 0,
              moderationStatus: 'approved',
              signedUrl: 'https://example.supabase.co/signed/p-1.jpg',
            ),
          ],
        );
        expect(withSigned, isNotNull);
        expect(
          withSigned!.photos.single.networkUrl,
          'https://example.supabase.co/signed/p-1.jpg',
        );
      },
    );

    testWidgets(
      'ProfilePhotoGrid renders picked photo, moderation badge, and 5 MB error banner',
      (tester) async {
        final fakeRepo = _FakeProfilePhotosRepository();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(_supabaseEnabledConfig),
              authRepositoryProvider.overrideWithValue(null),
              profilePhotosRepositoryProvider.overrideWithValue(fakeRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const Scaffold(
                body: SingleChildScrollView(
                  child: ProfilePhotoGrid(uploadImmediately: true),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('photo-add-slot-0')),
        );
        await tester.pumpAndSettle();

        expect(find.text('En revisión'), findsOneWidget);
        expect(find.text('Foto principal'), findsOneWidget);

        // Oversize error banner surfaces cleanly without crashing at 200% text scale.
        final oversizeRepo = _FakeProfilePhotosRepository(
          shouldThrowOversize: true,
        );
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              appConfigProvider.overrideWithValue(_supabaseEnabledConfig),
              authRepositoryProvider.overrideWithValue(null),
              profilePhotosRepositoryProvider.overrideWithValue(oversizeRepo),
            ],
            child: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
              child: MaterialApp(
                theme: AppTheme.light,
                home: const Scaffold(
                  body: SingleChildScrollView(
                    child: ProfilePhotoGrid(uploadImmediately: true),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('photo-add-slot-0')),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('La foto supera el límite máximo de 5 MB.'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'EditorialPortraitBackdrop renders in-memory photo bytes cleanly',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: SizedBox(
                width: 240,
                height: 320,
                child: EditorialPortraitBackdrop(
                  photo: DiscoveryPhoto(
                    id: 'mem-1',
                    semanticLabel: 'Retrato en memoria',
                    toneHexTop: 0xFFE8CCB3,
                    toneHexBottom: 0xFF3E3548,
                    memoryBytes: _tinyPngBytes,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel('Retrato en memoria'), findsOneWidget);
        expect(find.byType(Image), findsOneWidget);
        expect(find.text('Sobre mí'), findsNothing);
        expect(find.text('En busca de'), findsNothing);
        expect(find.text('Mi fin de semana ideal incluye...'), findsNothing);
        expect(find.text('Bloquear a Lucía'), findsNothing);
        expect(find.text('Reportar a Lucía'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ProfilePreviewSheet renders real photoSlots and falls back when empty',
      (tester) async {
        final withPhoto = OnboardingProfile(
          name: 'Lucía',
          photoLabels: const ['Foto principal'],
          photoSlots: [
            ProfilePhotoSlot(
              position: 0,
              label: 'Foto principal',
              bytes: _tinyPngBytes,
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: ProfilePreviewSheet(profile: withPhoto),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(Image), findsOneWidget);
        expect(find.text('Sobre mí'), findsNothing);
        expect(find.text('En busca de'), findsNothing);
        expect(find.text('Mi fin de semana ideal incluye...'), findsNothing);
        expect(find.text('Bloquear a Lucía'), findsNothing);
        expect(find.text('Reportar a Lucía'), findsNothing);
        expect(tester.takeException(), isNull);

        const withoutPhoto = OnboardingProfile(
          name: 'Lucía',
          photoLabels: [],
          photoSlots: [],
        );

        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            theme: AppTheme.light,
            home: const ProfilePreviewSheet(profile: withoutPhoto),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(Image), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
