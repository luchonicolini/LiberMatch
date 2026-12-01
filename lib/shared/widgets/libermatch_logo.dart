import 'package:flutter/material.dart';

/// Official LiberMatch brand mark loaded from `assets/branding/libermatch_logo.png`.
class LiberMatchLogo extends StatelessWidget {
  const LiberMatchLogo({this.size = 32, this.borderRadius, super.key});

  static const String assetPath = 'assets/branding/libermatch_logo.png';

  final double size;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? (size * 0.24);

    return Semantics(
      image: true,
      label: 'Logo de LiberMatch',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
