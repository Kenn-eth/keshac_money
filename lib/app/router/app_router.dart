import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:moneta/app/router/app_routes.dart';
import 'package:moneta/features/onboarding/presentation/onboarding_screen.dart';

/// The app navigation graph.
///
/// Feature screens are added under their route paths as each module is built.
/// The guest diagnostic is the entry point (Phase 1).
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.onboarding,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
    ],
  );
});
