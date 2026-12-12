/// Shared optional lifestyle options used across Onboarding and Edit Profile.
abstract final class LifestyleOptions {
  static const List<String> exercise = [
    'Todos los días',
    'A menudo',
    'Fines de semana',
    'A veces',
    'Casi nunca',
    'Nunca',
  ];

  static const List<String> pets = [
    'Perro',
    'Gato',
    'Perro y gato',
    'Otra mascota',
    'No tengo, pero me encantan',
    'Sin mascotas',
    'Prefiero no tener',
  ];

  static const List<String> drink = [
    'Socialmente',
    'Fines de semana',
    'En ocasiones especiales',
    'Casi nunca',
    'No tomo alcohol',
  ];

  static const List<String> smoke = [
    'No fumo',
    'Socialmente',
    'Ocasionalmente',
    'Vapeo',
    'Dejando de fumar',
    'Fumo',
  ];

  static const List<String> children = [
    'No tengo',
    'Quiero tener',
    'No tengo, todavía lo pienso',
    'Tengo hijos',
    'Tengo y quiero más',
    'Tengo y no quiero más',
    'No quiero tener',
  ];

  static const List<String> zodiac = [
    'Aries',
    'Tauro',
    'Géminis',
    'Cáncer',
    'Leo',
    'Virgo',
    'Libra',
    'Escorpio',
    'Sagitario',
    'Capricornio',
    'Acuario',
    'Piscis',
  ];

  static const List<String> promptQuestions = [
    'Mi fin de semana ideal incluye...',
    'No son vacaciones si no...',
    'Un plan simple que siempre mejora la semana...',
    'Algo que valoro mucho en otra persona...',
    'Una charla que se me puede hacer eterna es sobre...',
    'Algo que me entusiasma aprender o construir este año...',
  ];

  static const Map<String, List<String>> interestGroups = {
    'Aire libre y vida cotidiana': [
      'Café',
      'Mate',
      'Viajes',
      'Naturaleza',
      'Montaña',
      'Playa',
      'Deporte',
      'Running',
      'Cocina',
      'Asado',
    ],
    'Cultura y proyectos': [
      'Lectura',
      'Cine',
      'Música',
      'Economía',
      'Emprender',
      'Gastronomía',
      'Historia',
      'Tecnología',
      'Arte',
    ],
    'Charlas y tiempo libre': [
      'Podcasts',
      'Filosofía',
      'Debate',
      'Actualidad',
      'Fotografía',
      'Idiomas',
      'Vino y birra',
      'Juegos de mesa',
      'Teatro',
    ],
  };

  static final List<String> allInterests = interestGroups.values
      .expand((group) => group)
      .toList(growable: false);
}
