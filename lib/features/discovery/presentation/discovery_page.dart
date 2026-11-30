import 'package:flutter/material.dart';

import '../../../shared/widgets/feature_placeholder_page.dart';

/// Placeholder for the Discover destination.
class DiscoveryPage extends StatelessWidget {
  const DiscoveryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderPage(
      title: 'Descubrir',
      description:
          'Explorar perfiles y expresar interés o pasar. '
          'La experiencia de descubrimiento se definirá durante UX y producto.',
    );
  }
}
