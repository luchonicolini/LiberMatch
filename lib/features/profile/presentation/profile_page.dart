import 'package:flutter/material.dart';

import '../../../shared/widgets/feature_placeholder_page.dart';

/// Placeholder for the My Space destination.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderPage(
      title: 'Mi espacio',
      description:
          'Consultar y gestionar el perfil propio, preferencias y ajustes. '
          'Autenticación y edición de perfil aún no están implementadas.',
    );
  }
}
