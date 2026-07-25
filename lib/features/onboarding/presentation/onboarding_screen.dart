import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:moneta/app/router/app_routes.dart';
import 'package:moneta/app/theme/app_spacing.dart';
import 'package:moneta/features/bank_linking/presentation/connect_bank_view.dart';
import 'package:moneta/features/onboarding/application/onboarding_controller.dart';
import 'package:moneta/features/onboarding/presentation/intro_story_view.dart';
import 'package:moneta/features/onboarding/presentation/result_view.dart';
import 'package:moneta/features/onboarding/presentation/welcome_view.dart';

/// Entry point for guest onboarding. Swaps between intro, welcome, connect-bank,
/// analyzing, and result views based on [OnboardingController] state.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    return switch (state.stage) {
      OnboardingStage.intro =>
        IntroStoryView(onDone: controller.completeIntro),
      OnboardingStage.welcome => WelcomeView(onStart: controller.start),
      OnboardingStage.connect => ConnectBankView(
          onImport: controller.importTransactions,
          onSkip: controller.back,
        ),
      OnboardingStage.analyzing => const _AnalyzingView(),
      OnboardingStage.result => ResultView(
          diagnosis: state.diagnosis!,
          onCreateAccount: () => context.go(AppRoutes.signUp),
          onLater: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Sign in later to save. Your diagnosis stays on this device '
                  'for now.',
                ),
              ),
            );
          },
        ),
    };
  }
}

/// Shown while the engine crunches the imported transactions.
class _AnalyzingView extends StatelessWidget {
  const _AnalyzingView();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.xl),
              Text('Analyzing your money…',
                  style: t.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Reading your transactions and diagnosing your financial health.',
                style: t.bodyMedium?.copyWith(color: muted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
