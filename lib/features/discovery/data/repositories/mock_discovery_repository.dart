import '../../domain/entities/discovery_preferences.dart';
import '../../domain/entities/discovery_profile.dart';

/// Local in-memory repository for validating Discovery UX before backend
/// integration.
class MockDiscoveryRepository {
  const MockDiscoveryRepository();

  static const List<DiscoveryProfile> _seedProfiles = [
    DiscoveryProfile(
      id: 'profile-valentina',
      name: 'Valentina',
      age: 28,
      city: 'CABA',
      distanceBand: DistanceBand.under5Km,
      intentions: [
        ConnectionIntention.seriousRelationship,
        ConnectionIntention.meetPeople,
      ],
      shortBio:
          'Ilustradora y mateadora. Busco charlas largas y alguien que se anime a caminar sin apuro.',
      fullBio:
          'Ilustradora y mateadora. Trabajo desde casa y extraño las charlas de sobremesa. Busco charlas largas y alguien que se anime a caminar sin apuro, con o sin destino.',
      interests: ['Ilustración', 'Mate', 'Café de especialidad', 'Cine'],
      promptQuestion: 'Un plan simple que siempre mejora la semana',
      promptAnswer:
          'Caminar por librerías usadas el sábado a la tarde y terminar compartiendo un café sin mirar el reloj.',
      occupation: 'Ilustradora independiente',
      education: 'Diseño Gráfico (UBA)',
      heightCm: 165,
      lifestyle: [
        (label: 'Mascotas', value: 'No tengo, pero me encantan'),
        (label: 'Actividad física', value: 'Caminatas y yoga'),
        (label: 'Estilo de charla', value: 'Prefiero vernos en persona'),
      ],
      isFounderGold: true,
      isVerified: true,
      isDemoMatch: true,
      photos: [
        DiscoveryPhoto(
          id: 'val-1',
          semanticLabel: 'Retrato principal de Valentina',
          assetPath: 'assets/demo/valentina_1.jpg',
          toneHexTop: 0xFFE8CCB3,
          toneHexBottom: 0xFF3E3548,
        ),
        DiscoveryPhoto(
          id: 'val-2',
          semanticLabel: 'Valentina recorriendo librerías usadas',
          assetPath: 'assets/demo/valentina_2.jpg',
          toneHexTop: 0xFFD9C3B0,
          toneHexBottom: 0xFF4A3856,
        ),
        DiscoveryPhoto(
          id: 'val-3',
          semanticLabel: 'Valentina ilustrando con mate en su estudio',
          assetPath: 'assets/demo/valentina_3.jpg',
          toneHexTop: 0xFFE5C0A3,
          toneHexBottom: 0xFF332B3A,
        ),
      ],
    ),
    DiscoveryProfile(
      id: 'profile-mateo',
      name: 'Mateo',
      age: 31,
      city: 'CABA',
      distanceBand: DistanceBand.fiveTo10Km,
      intentions: [
        ConnectionIntention.seriousRelationship,
        ConnectionIntention.friendship,
      ],
      shortBio:
          'Arquitecto, fanático de los libros de historia económica y del asado de domingo.',
      fullBio:
          'Arquitecto independiente. Me entusiasman los proyectos propios, viajar por el sur cuando puedo y armar buenas charlas con amigos alrededor de una mesa larga.',
      interests: ['Arquitectura', 'Lectura', 'Montaña', 'Cocina'],
      promptQuestion: 'Algo que valoro mucho en otra persona',
      promptAnswer:
          'La honestidad directa, el sentido del humor y las ganas de construir proyectos en serio.',
      occupation: 'Arquitecto',
      education: 'FADU · UBA',
      heightCm: 181,
      lifestyle: [
        (label: 'Actividad física', value: 'Entreno 3 veces por semana'),
        (label: 'Fines de semana', value: 'Asado, lectura o escapada'),
      ],
      isFounderGold: false,
      isVerified: true,
      photos: [
        DiscoveryPhoto(
          id: 'mat-1',
          semanticLabel: 'Retrato principal de Mateo',
          assetPath: 'assets/demo/mateo_1.jpg',
          toneHexTop: 0xFFD2C4B8,
          toneHexBottom: 0xFF2E2836,
        ),
        DiscoveryPhoto(
          id: 'mat-2',
          semanticLabel: 'Mateo recorriendo edificios históricos',
          assetPath: 'assets/demo/mateo_2.jpg',
          toneHexTop: 0xFFC5B4A8,
          toneHexBottom: 0xFF3B2D47,
        ),
        DiscoveryPhoto(
          id: 'mat-3',
          semanticLabel: 'Mateo en una escapada a la montaña',
          assetPath: 'assets/demo/mateo_3.jpg',
          toneHexTop: 0xFFD9C7B8,
          toneHexBottom: 0xFF2B2433,
        ),
      ],
    ),
    DiscoveryProfile(
      id: 'profile-camila',
      name: 'Camila',
      age: 26,
      city: 'Vicente López',
      distanceBand: DistanceBand.fiveTo10Km,
      intentions: [
        ConnectionIntention.meetPeople,
        ConnectionIntention.friendship,
      ],
      shortBio:
          'Emprendedora gastronómica. Entre recetas nuevas, podcasts y caminatas por el río.',
      fullBio:
          'Arranqué mi propio emprendimiento de pastelería hace dos años. Me gusta conocer gente curiosa, hablar de viajes y compartir planes tranquilos al aire libre.',
      interests: ['Pastelería', 'Emprender', 'Podcasts', 'Río'],
      promptQuestion: 'Mi lugar favorito para desconectar',
      promptAnswer:
          'El paseo costero al atardecer con música tranquila y algo rico recién horneado.',
      occupation: 'Emprendedora gastronómica',
      heightCm: 168,
      lifestyle: [
        (label: 'Actividad física', value: 'Salgo a correr por el río'),
      ],
      isFounderGold: true,
      isVerified: false,
      photos: [
        DiscoveryPhoto(
          id: 'cam-1',
          semanticLabel: 'Retrato principal de Camila',
          assetPath: 'assets/demo/camila_1.jpg',
          toneHexTop: 0xFFE9C9B6,
          toneHexBottom: 0xFF42314A,
        ),
        DiscoveryPhoto(
          id: 'cam-2',
          semanticLabel: 'Camila preparando café y pastelería',
          toneHexTop: 0xFFE0B8A0,
          toneHexBottom: 0xFF33263B,
        ),
      ],
    ),
  ];

  List<DiscoveryProfile> fetchProfiles(DiscoveryPreferences preferences) {
    if (!preferences.discoveryEnabled) {
      return const [];
    }

    final strict = _filterProfiles(
      preferences: preferences,
      minAge: preferences.minAge,
      maxAge: preferences.maxAge,
      maxKm: preferences.distanceBand.maxKm,
    );
    if (strict.isNotEmpty) {
      return strict;
    }

    if (preferences.expandAgeIfEmpty || preferences.expandDistanceIfEmpty) {
      final widenedMinAge = preferences.expandAgeIfEmpty
          ? (preferences.minAge - 3).clamp(
              DiscoveryPreferences.absoluteMinAge,
              DiscoveryPreferences.absoluteMaxAge,
            )
          : preferences.minAge;
      final widenedMaxAge = preferences.expandAgeIfEmpty
          ? (preferences.maxAge + 3).clamp(
              DiscoveryPreferences.absoluteMinAge,
              DiscoveryPreferences.absoluteMaxAge,
            )
          : preferences.maxAge;
      final widenedMaxKm = preferences.expandDistanceIfEmpty
          ? DistanceBand.tenTo25Km.maxKm
          : preferences.distanceBand.maxKm;

      return _filterProfiles(
        preferences: preferences,
        minAge: widenedMinAge,
        maxAge: widenedMaxAge,
        maxKm: widenedMaxKm,
      );
    }

    return strict;
  }

  List<DiscoveryProfile> _filterProfiles({
    required DiscoveryPreferences preferences,
    required int minAge,
    required int maxAge,
    required int maxKm,
  }) {
    return _seedProfiles
        .where((profile) {
          final matchesAge = profile.age >= minAge && profile.age <= maxAge;
          final matchesDistance = profile.distanceBand.maxKm <= maxKm;
          final matchesIntention =
              preferences.selectedIntentions.isEmpty ||
              profile.intentions.any(preferences.selectedIntentions.contains);
          final matchesVerified =
              !preferences.verifiedOnly || profile.isVerified;

          return matchesAge &&
              matchesDistance &&
              matchesIntention &&
              matchesVerified;
        })
        .toList(growable: false);
  }
}
