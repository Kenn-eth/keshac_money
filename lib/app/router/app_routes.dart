/// Route paths for the app, referenced everywhere instead of string literals.
///
/// Paths mirror the MVP feature modules. Screens are wired to these in
/// `app_router.dart` as each module is built.
abstract final class AppRoutes {
  static const String splash = '/';

  // Phase 1 — Foundation.
  static const String onboarding = '/onboarding';
  static const String diagnosticResult = '/onboarding/result';
  static const String signUp = '/sign-up';
  static const String home = '/home';
  static const String chat = '/chat';
  static const String learn = '/learn';
  static const String addTransaction = '/transactions/add';

  // Phase 2 — Core tools.
  static const String healthScore = '/health-score';
  static const String connectBank = '/connect-bank';
  static const String bankCapabilities = '/connect-bank/what-we-can-do';
  static const String savingsGoals = '/goals';
  static const String loanCalculator = '/loan-calculator';

  // Phase 3 — Engagement.
  static const String tips = '/tips';
  static const String budget = '/budget';
}
