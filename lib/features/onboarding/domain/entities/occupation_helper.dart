/// Shared helpers and quick suggestions for occupation and studies fields.
abstract final class OccupationHelper {
  static const List<String> suggestions = [
    'Docente',
    'Comerciante',
    'Militante',
    'Emprendedor/a',
    'Estudiante',
    'Profesional',
    'Freelancer',
    'Empleado/a',
  ];

  static const String _separator = ' · ';

  static ({String occupation, String studies}) split(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return (occupation: '', studies: '');
    final idx = trimmed.indexOf(_separator);
    if (idx != -1) {
      return (
        occupation: trimmed.substring(0, idx).trim(),
        studies: trimmed.substring(idx + _separator.length).trim(),
      );
    }
    if (suggestions.any((s) => s.toLowerCase() == trimmed.toLowerCase())) {
      return (occupation: trimmed, studies: '');
    }
    return (occupation: '', studies: trimmed);
  }

  static String combine({required String occupation, required String studies}) {
    final occ = occupation.trim();
    final edu = studies.trim();
    if (occ.isNotEmpty && edu.isNotEmpty) return '$occ$_separator$edu';
    if (occ.isNotEmpty) return occ;
    return edu;
  }
}
