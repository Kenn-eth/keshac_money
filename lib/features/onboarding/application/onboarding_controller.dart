import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta/features/bank_linking/data/mock_mono_data.dart';
import 'package:moneta/features/health_engine/application/health_engine.dart';
import 'package:moneta/features/health_engine/domain/health_diagnosis.dart';

/// The guest onboarding stages. The diagnostic is no longer a questionnaire —
/// the user connects their bank and the engine diagnoses them from real
/// transaction data.
enum OnboardingStage { intro, welcome, connect, analyzing, result }

/// Immutable state for the guest onboarding flow.
class OnboardingState {
  const OnboardingState({
    this.stage = OnboardingStage.intro,
    this.diagnosis,
  });

  final OnboardingStage stage;
  final HealthDiagnosis? diagnosis;

  OnboardingState copyWith({
    OnboardingStage? stage,
    HealthDiagnosis? diagnosis,
  }) {
    return OnboardingState(
      stage: stage ?? this.stage,
      diagnosis: diagnosis ?? this.diagnosis,
    );
  }
}

/// Drives intro → welcome → connect → analyzing → result, running the health
/// engine over the imported (mock) Mono transactions.
class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void completeIntro() =>
      state = state.copyWith(stage: OnboardingStage.welcome);

  /// Move to the connect-bank screen.
  void start() => state = state.copyWith(stage: OnboardingStage.connect);

  /// Simulate the Mono import, then run the engine on the returned
  /// transactions and land on the result.
  ///
  /// TODO(backend): swap [MockMonoData] for the live Mono Connect fetch.
  Future<void> importTransactions() async {
    state = state.copyWith(stage: OnboardingStage.analyzing);
    await Future<void>.delayed(const Duration(milliseconds: 1600));

    final diagnosis =
        HealthEngine.diagnose(MockMonoData.defaultAccount.transactions);
    state = state.copyWith(
      stage: OnboardingStage.result,
      diagnosis: diagnosis,
    );
  }

  void back() {
    switch (state.stage) {
      case OnboardingStage.connect:
        state = state.copyWith(stage: OnboardingStage.welcome);
      case OnboardingStage.welcome:
        state = state.copyWith(stage: OnboardingStage.intro);
      default:
        break;
    }
  }
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
  OnboardingController.new,
);
