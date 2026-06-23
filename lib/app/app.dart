import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta/app/router/app_router.dart';
import 'package:moneta/app/theme/app_theme.dart';

/// Root widget: wires the [AppTheme] and the go_router navigation graph.
class MonetaApp extends ConsumerWidget {
  const MonetaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Moneta',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
