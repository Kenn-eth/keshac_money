import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_models.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_questions.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_scorer.dart';

enum OnboardingStage { intro, welcome, questions, result }

/// Immutable state for the guest diagnostic flow.
class OnboardingState {
  const OnboardingState({
    this.stage = OnboardingStage.intro,
    this.index = 0,
    this.answers = const {},
    this.result,
  });

  final OnboardingStage stage;
  final int index;
  final Map<String, int> answers;
  final DiagnosticResult? result;

  DiagnosticQuestion get question => kDiagnosticQuestions[index];
  int get total => kDiagnosticQuestions.length;
  int? get selected => answers[question.id];

  OnboardingState copyWith({
    OnboardingStage? stage,
    int? index,
    Map<String, int>? answers,
    DiagnosticResult? result,
  }) {
    return OnboardingState(
      stage: stage ?? this.stage,
      index: index ?? this.index,
      answers: answers ?? this.answers,
      result: result ?? this.result,
    );
  }
}

/// Drives the welcome → questions → result flow and computes the score.
class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void completeIntro() =>
      state = state.copyWith(stage: OnboardingStage.welcome);

  void start() =>
      state = state.copyWith(stage: OnboardingStage.questions, index: 0);

  /// Records the chosen option for the current question and advances. On the
  /// last question this scores the answers and moves to the result.
  void answer(int optionIndex) {
    final answers = {...state.answers, state.question.id: optionIndex};
    if (state.index >= state.total - 1) {
      state = state.copyWith(
        answers: answers,
        stage: OnboardingStage.result,
        result: DiagnosticScorer.score(answers),
      );
    } else {
      state = state.copyWith(answers: answers, index: state.index + 1);
    }
  }

  void back() {
    if (state.index > 0) {
      state = state.copyWith(index: state.index - 1);
    } else {
      state = state.copyWith(stage: OnboardingStage.welcome);
    }
  }
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
  OnboardingController.new,
);
