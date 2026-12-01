import 'package:flutter/material.dart';

import 'app/theme/app_theme.dart';
import 'features/authentication/presentation/login_page.dart';

/// Development-only entry point to review the login screen in isolation.
///
/// Run it with:
/// `flutter run -t lib/login_preview.dart`
///
/// This file is not part of the product navigation. The real authentication
/// gate and route will be defined once Q-01 (access method) is approved.
void main() {
  runApp(const LoginPreviewApp());
}

class LoginPreviewApp extends StatelessWidget {
  const LoginPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LiberMatch · Acceso',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const LoginPage(showPrototypeNote: true),
    );
  }
}
