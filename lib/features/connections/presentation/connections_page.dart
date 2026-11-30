import 'package:flutter/material.dart';

import '../../../shared/widgets/feature_placeholder_page.dart';

/// Placeholder for the Connections destination.
class ConnectionsPage extends StatelessWidget {
  const ConnectionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderPage(
      title: 'Conexiones',
      description:
          'Consultar matches y conexiones mutuas. '
          'La lógica de matches y su validación en servidor todavía no están '
          'implementadas.',
    );
  }
}
