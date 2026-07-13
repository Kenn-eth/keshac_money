import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:moneta/app/router/app_routes.dart';
import 'package:moneta/features/onboarding/application/onboarding_controller.dart';
import 'package:moneta/features/onboarding/presentation/intro_story_view.dart';
import 'package:moneta/features/onboarding/presentation/question_view.dart';
import 'package:moneta/features/onboarding/presentation/result_view.dart';
import 'package:moneta/features/onboarding/presentation/welcome_view.dart';

/// Entry point for the guest diagnostic. Swaps between the welcome, question,
/// and result views based on [OnboardingController] state.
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
      OnboardingStage.questions => QuestionView(
          question: state.question,
          number: state.index + 1,
          total: state.total,
          selected: state.selected,
          onSelect: controller.answer,
          onBack: controller.back,
        ),
      OnboardingStage.result => ResultView(
          result: state.result!,
          onCreateAccount: () => context.go(AppRoutes.signUp),
          onLater: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Sign in later to save. Your score stays on this device for now.',
                ),
              ),
            );
          },
        ),
    };
  }
}
