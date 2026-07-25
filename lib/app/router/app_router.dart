import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:moneta/app/router/app_routes.dart';
import 'package:moneta/core/supabase/supabase_providers.dart';
import 'package:moneta/features/auth/presentation/sign_up_screen.dart';
import 'package:moneta/features/budget/presentation/budget_screen.dart';
import 'package:moneta/features/chat/presentation/chat_screen.dart';
import 'package:moneta/features/home/presentation/home_screen.dart';
import 'package:moneta/features/learn/presentation/learn_screen.dart';
import 'package:moneta/features/onboarding/presentation/onboarding_screen.dart';
import 'package:moneta/features/shell/presentation/main_shell.dart';

/// Guest-only routes: signed-in users are redirected off these to [home].
const _guestPaths = {AppRoutes.onboarding, AppRoutes.signUp};

/// The four authenticated tab paths, hosted inside the [MainShell]. Signed-out
/// users hitting any of these are redirected to onboarding.
const _authedTabPaths = {
  AppRoutes.home,
  AppRoutes.chat,
  AppRoutes.budget,
  AppRoutes.learn,
};

/// The app navigation graph.
///
/// Guests land on `/onboarding` and can walk the diagnostic without an account.
/// Sign-up (`/sign-up`) attaches the guest score and forwards to `/home`.
/// Once signed in, the four primary tabs (Home, Chat, Budget, Learn) live in a
/// [StatefulShellRoute] under [MainShell]. A `redirect` keeps auth-state and
/// route in sync: signed-in users are moved off guest routes, signed-out users
/// off authenticated ones.
final routerProvider = Provider<GoRouter>((ref) {
  final listenable = _AuthChangeNotifier(ref);
  ref.onDispose(listenable.dispose);

  return GoRouter(
    initialLocation: AppRoutes.onboarding,
    refreshListenable: listenable,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => const SignUpScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.chat,
                builder: (context, state) => const ChatScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.budget,
                builder: (context, state) => const BudgetScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.learn,
                builder: (context, state) => const LearnScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      final signedIn = ref.read(currentUserProvider) != null;
      final path = state.matchedLocation;

      if (signedIn && _guestPaths.contains(path)) {
        return AppRoutes.home;
      }
      if (!signedIn && _authedTabPaths.contains(path)) {
        return AppRoutes.onboarding;
      }
      return null;
    },
  );
});

/// Bridges Riverpod's [authStateProvider] to go_router's `refreshListenable`.
class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier(Ref ref) {
    _sub = ref.listen(authStateProvider, (_, _) => notifyListeners());
  }

  late final ProviderSubscription _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}
