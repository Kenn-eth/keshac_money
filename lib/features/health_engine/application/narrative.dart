import 'package:moneta/core/utils/money.dart';
import 'package:moneta/features/health_engine/domain/financial_signals.dart';
import 'package:moneta/features/health_engine/domain/ladder_stage.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_models.dart';

/// The interpretation layer. Its job is not to re-score, but to translate the
/// deterministic signals into a narrative that lands — the diagnosis story, the
/// framing of what it means.
///
/// TODO(backend): replace [diagnosisNarrative] with a call to the
/// `generate-insights` Supabase Edge Function, which brokers Anthropic Claude
/// server-side (the API key never ships in the client). The signals + score
/// become the prompt context; the returned prose replaces these templates. The
/// call site (the engine orchestrator) stays the same.
abstract final class NarrativeEngine {
  static String diagnosisNarrative(
    DiagnosticResult result,
    LadderStage stage,
    FinancialSignals s,
  ) {
    final opening = _stageOpening(stage);
    final body = _bodyForStage(stage, s);
    return '$opening $body';
  }

  static String _stageOpening(LadderStage stage) {
    switch (stage) {
      case LadderStage.bleeding:
        return 'Right now, more money is leaving than coming in, and debt is '
            'making the hole deeper.';
      case LadderStage.surviving:
        return 'You\'re covering the essentials — but there\'s no cushion, so '
            'any shock hits hard.';
      case LadderStage.stabilizing:
        return 'You\'ve started to get ahead: a buffer is forming and debt '
            'isn\'t running the show.';
      case LadderStage.building:
        return 'You\'re consistently spending less than you earn — the surplus '
            'is yours to direct.';
      case LadderStage.compounding:
        return 'Your money is working for you now, not just the other way '
            'round.';
    }
  }

  static String _bodyForStage(LadderStage stage, FinancialSignals s) {
    // The signature narrative move: connect side-hustle income being eaten by
    // loan repayments — working two jobs to service debt, not to build.
    if (s.hasPredatoryDebtCycle && s.sideHustleRatio > 0.2) {
      return 'Your side-hustle income is going straight to loan repayments — '
          'which means you\'re effectively working two jobs to service debt, '
          'not to build anything. Breaking that cycle is what frees you.';
    }

    if (s.hasPredatoryDebtCycle) {
      final repay = s.debtToIncome * s.monthlyInflow;
      final amount = repay > 0 ? Money.compact(repay) : 'a chunk';
      return 'About $amount of your income each month is going to loan '
          'repayments. That\'s income you\'re earning but never getting to '
          'keep — clearing the debt is the fastest way to change that.';
    }

    if (s.inDeficit && s.topLeak != null) {
      final leakAmount = s.spendByCategory[s.topLeak];
      final where = leakAmount != null && leakAmount > 0
          ? 'the ${Money.compact(leakAmount)} on '
              '${s.topLeak!.label.toLowerCase()}'
          : 'your non-essential spending';
      return 'The gap is small enough to close — $where is the clearest place '
          'to find it, and that\'s where your first buffer will come from.';
    }

    switch (stage) {
      case LadderStage.stabilizing:
        return 'The next move is consistency: making saving automatic so it '
            'happens before you get a chance to spend it.';
      case LadderStage.building:
        return 'The question now isn\'t whether you can save, but where to '
            'point the surplus so it compounds fastest.';
      case LadderStage.compounding:
        return 'From here it\'s about diversifying and letting inflation-beating '
            'growth do the heavy lifting.';
      default:
        return 'Small, consistent moves from here will show up quickly in your '
            'score.';
    }
  }
}
