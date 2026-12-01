import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root widget of the LiberMatch application.
///
/// Locks to [ThemeMode.light] while the MVP screens use the warm-paper
/// editorial palette (`docs/DESIGN_SYSTEM.md`), preventing mixed light/dark
/// surfaces when the OS is in dark mode.
class LiberMatchApp extends ConsumerWidget {
  const LiberMatchApp({this.themeMode = ThemeMode.light, super.key});

  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'LiberMatch',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
