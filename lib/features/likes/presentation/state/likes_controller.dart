import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/configuration/app_config_provider.dart';
import '../../../authentication/presentation/state/access_controller.dart';
import '../../../connections/domain/entities/connection_match.dart';
import '../../../connections/presentation/state/connections_controller.dart';
import '../../../discovery/data/repositories/supabase_discovery_repository.dart';
import '../../../discovery/presentation/state/discovery_controller.dart';
import '../../../discovery/domain/entities/discovery_profile.dart';
import '../../../profile/data/supabase_profile_photos_repository.dart';
import '../../../safety/data/supabase_safety_repository.dart';

/// Recent profile visit entry shown in the "Vieron tu perfil" demo tab.
@immutable
class ProfileViewEntry {
  const ProfileViewEntry({required this.profile, required this.viewedAtLabel});

  final DiscoveryProfile profile;
  final String viewedAtLabel;
}

@immutable
class LikesState {
  const LikesState({
    required this.incomingLikes,
    required this.profileViews,
    this.isLoading = false,
  });

  final List<DiscoveryProfile> incomingLikes;
  final List<ProfileViewEntry> profileViews;
  final bool isLoading;

  LikesState copyWith({
    List<DiscoveryProfile>? incomingLikes,
    List<ProfileViewEntry>? profileViews,
    bool? isLoading,
  }) {
    return LikesState(
      incomingLikes: incomingLikes ?? this.incomingLikes,
      profileViews: profileViews ?? this.profileViews,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final likesControllerProvider = NotifierProvider<LikesController, LikesState>(
  LikesController.new,
);

/// In-memory demo store of incoming likes and recent profile views until
/// backend persistence and privacy rules are connected.
class LikesController extends Notifier<LikesState> {
  @override
  LikesState build() {
    ref.watch(accessControllerProvider.select((s) => s.isAuthenticated));
    final config = ref.watch(appConfigProvider);
    if (config.hasSupabaseConfig) {
      unawaited(_loadFromSupabase());
      return const LikesState(
        incomingLikes: [],
        profileViews: [],
        isLoading: true,
      );
    }
    final blockedIds = ref.watch(localBlockedProfilesProvider);

    return LikesState(
      incomingLikes: _demoIncomingLikes
          .where((p) => !blockedIds.containsKey(p.id))
          .toList(growable: false),
      profileViews: _demoProfileViews
          .where((e) => !blockedIds.containsKey(e.profile.id))
          .toList(growable: false),
    );
  }

  static const List<DiscoveryProfile> _demoIncomingLikes = [
    DiscoveryProfile(
      id: 'like-lucia',
      name: 'Lucía',
      age: 26,
      city: 'CABA',
      distanceBand: DistanceBand.under5Km,
      intentions: [
        ConnectionIntention.seriousRelationship,
        ConnectionIntention.meetPeople,
      ],
      shortBio:
          'Licenciada en marketing, amante del café de especialidad y las bicicleteadas.',
      fullBio:
          'Trabajo en proyectos digitales y los fines de semana suelo recorrer ferias, librerías y parques de la ciudad.',
      interests: ['Marketing', 'Café', 'Bici', 'Cine'],
      occupation: 'Especialista en marketing',
      heightCm: 164,
      isVerified: true,
      photos: [
        DiscoveryPhoto(
          id: 'luc-1',
          semanticLabel: 'Retrato de Lucía',
          toneHexTop: 0xFFE8C8B8,
          toneHexBottom: 0xFF3E2F49,
        ),
      ],
    ),
    DiscoveryProfile(
      id: 'like-martina',
      name: 'Martina',
      age: 29,
      city: 'Vicente López',
      distanceBand: DistanceBand.fiveTo10Km,
      intentions: [
        ConnectionIntention.meetPeople,
        ConnectionIntention.friendship,
      ],
      shortBio:
          'Contadora y aficionada a la cocina italiana. Siempre lista para una buena charla.',
      fullBio:
          'Me gusta aprender cosas nuevas, cocinar para amigos y escapar a la costa cuando se puede.',
      interests: ['Cocina', 'Lectura', 'Viajes', 'Música'],
      occupation: 'Contadora pública',
      heightCm: 170,
      isFounderGold: true,
      isVerified: true,
      photos: [
        DiscoveryPhoto(
          id: 'mar-1',
          semanticLabel: 'Retrato de Martina',
          toneHexTop: 0xFFDCC3B4,
          toneHexBottom: 0xFF342A3E,
        ),
      ],
    ),
  ];
  static const List<ProfileViewEntry> _demoProfileViews = [
    ProfileViewEntry(
      viewedAtLabel: 'Hace 2 h',
      profile: DiscoveryProfile(
        id: 'view-julieta',
        name: 'Julieta',
        age: 25,
        city: 'CABA',
        distanceBand: DistanceBand.under5Km,
        intentions: [
          ConnectionIntention.meetPeople,
          ConnectionIntention.seriousRelationship,
        ],
        shortBio:
            'Diseñadora industrial, fan del mate amargo y las caminatas largas.',
        fullBio:
            'Diseño objetos y espacios. Busco conocer gente con proyectos propios y buena conversación.',
        interests: ['Diseño', 'Mate', 'Arquitectura', 'Cine'],
        occupation: 'Diseñadora industrial',
        heightCm: 166,
        isVerified: true,
        photos: [
          DiscoveryPhoto(
            id: 'jul-1',
            semanticLabel: 'Retrato de Julieta',
            toneHexTop: 0xFFE4C9BA,
            toneHexBottom: 0xFF3A2D46,
          ),
        ],
      ),
    ),
    ProfileViewEntry(
      viewedAtLabel: 'Ayer',
      profile: DiscoveryProfile(
        id: 'view-nicolas',
        name: 'Nicolás',
        age: 30,
        city: 'San Isidro',
        distanceBand: DistanceBand.tenTo25Km,
        intentions: [
          ConnectionIntention.seriousRelationship,
          ConnectionIntention.friendship,
        ],
        shortBio:
            'Ingeniero de software, lector de historia y corredor de fin de semana.',
        fullBio:
            'Me gusta emprender, entrenar al aire libre y compartir una buena cena sin apuros.',
        interests: ['Tecnología', 'Running', 'Historia', 'Asado'],
        occupation: 'Ingeniero de software',
        heightCm: 179,
        isVerified: false,
        photos: [
          DiscoveryPhoto(
            id: 'nic-1',
            semanticLabel: 'Retrato de Nicolás',
            toneHexTop: 0xFFD3C5BA,
            toneHexBottom: 0xFF2D2736,
          ),
        ],
      ),
    ),
  ];

  void passLike(String profileId) {
    final index = state.incomingLikes.indexWhere((p) => p.id == profileId);
    if (index == -1) return;
    final removed = state.incomingLikes[index];

    state = state.copyWith(
      incomingLikes: [
        for (var i = 0; i < state.incomingLikes.length; i++)
          if (i != index) state.incomingLikes[i],
      ],
    );

    final repo = ref.read(supabaseDiscoveryRepositoryProvider);
    if (repo != null) {
      unawaited(_persistPass(repo, removed));
    }
  }

  ConnectionMatch? acceptLike(String profileId) {
    final index = state.incomingLikes.indexWhere((p) => p.id == profileId);
    if (index == -1) return null;

    final profile = state.incomingLikes[index];
    state = state.copyWith(
      incomingLikes: [
        for (var i = 0; i < state.incomingLikes.length; i++)
          if (i != index) state.incomingLikes[i],
      ],
    );

    final match = ref
        .read(connectionsControllerProvider.notifier)
        .addMatchFromProfile(profile);

    final repo = ref.read(supabaseDiscoveryRepositoryProvider);
    if (repo != null) {
      unawaited(_persistConnect(repo, profile));
    }

    return match;
  }

  Future<void> _persistPass(
    SupabaseDiscoveryRepository repo,
    DiscoveryProfile profile,
  ) async {
    try {
      await repo.recordSwipe(
        targetId: profile.id,
        decision: DiscoveryDecisionType.pass,
      );
    } catch (_) {
      if (!ref.mounted) return;
      if (!state.incomingLikes.any((p) => p.id == profile.id)) {
        state = state.copyWith(
          incomingLikes: [profile, ...state.incomingLikes],
        );
      }
    }
  }

  Future<void> _persistConnect(
    SupabaseDiscoveryRepository repo,
    DiscoveryProfile profile,
  ) async {
    try {
      await repo.recordSwipe(
        targetId: profile.id,
        decision: DiscoveryDecisionType.connect,
      );
      if (!ref.mounted) return;
      await ref.read(connectionsControllerProvider.notifier).refresh();
    } catch (_) {
      if (!ref.mounted) return;
      if (!state.incomingLikes.any((p) => p.id == profile.id)) {
        state = state.copyWith(
          incomingLikes: [profile, ...state.incomingLikes],
        );
      }
    }
  }

  void dismissProfileView(String profileId) {
    state = state.copyWith(
      profileViews: state.profileViews
          .where((entry) => entry.profile.id != profileId)
          .toList(growable: false),
    );
  }

  ConnectionMatch? connectFromProfileView(String profileId) {
    final index = state.profileViews.indexWhere(
      (entry) => entry.profile.id == profileId,
    );
    if (index == -1) return null;

    final profile = state.profileViews[index].profile;
    dismissProfileView(profileId);
    return ref
        .read(connectionsControllerProvider.notifier)
        .addMatchFromProfile(profile);
  }

  Future<void> _loadFromSupabase() async {
    try {
      final client = Supabase.instance.client;
      final rawRows = await client.rpc(
        'get_incoming_likes',
        params: {'p_limit': 40},
      );
      final rows = (rawRows as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .toList();
      if (rows.isEmpty) return;

      final ids = rows.map((r) => r['id'] as String).toList();
      final photosRepo = SupabaseProfilePhotosRepository(client: client);
      final signedByUser = await photosRepo.fetchSignedPhotosForUsers(ids);

      final profiles = rows
          .map(
            (row) => SupabaseDiscoveryRepository.mapRowToDiscoveryProfile(
              row,
              signedPhotos: signedByUser[row['id'] as String],
            ),
          )
          .whereType<DiscoveryProfile>()
          .toList();

      if (!ref.mounted) return;
      state = state.copyWith(incomingLikes: profiles, isLoading: false);
    } catch (_) {
      // Keep empty state on error; never fall back to hardcoded demo profiles.
    } finally {
      if (ref.mounted && state.isLoading) {
        state = state.copyWith(isLoading: false);
      }
    }
  }
}
