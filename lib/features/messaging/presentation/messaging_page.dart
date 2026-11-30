import 'package:flutter/material.dart';

import '../../../shared/widgets/feature_placeholder_page.dart';

/// Placeholder for the Messages destination.
class MessagingPage extends StatelessWidget {
  const MessagingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderPage(
      title: 'Mensajes',
      description:
          'Acceder a conversaciones habilitadas después de un match. '
          'No hay backend de mensajería en esta foundation.',
    );
  }
}
