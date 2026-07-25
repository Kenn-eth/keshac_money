import 'package:moneta/core/constants/pillars.dart';
import 'package:moneta/core/utils/money.dart';
import 'package:moneta/features/health_engine/domain/financial_signals.dart';
import 'package:moneta/features/health_engine/domain/intervention.dart';
import 'package:moneta/features/health_engine/domain/ladder_stage.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_models.dart';

/// Layer 3 — Intervention. Produces the ranked recommendation set for a
/// diagnosis: exactly one [InterventionKind.primary] (the single highest-impact
/// move, gated by ladder stage), plus guardrails, habits worth keeping, and
/// readiness-gated opportunities.
///
/// Works from the [DiagnosticResult] + [LadderStage] alone (so Home can build
/// it from the stored score), and uses [signals] when present to sharpen the
/// copy with real naira figures.
abstract final class InterventionEngine {
  static List<Intervention> build(
    DiagnosticResult result,
    LadderStage stage, {
    FinancialSignals? signals,
  }) {
    return [
      _primary(result, stage, signals),
      ..._guardrails(result, stage, signals),
      ..._habits(result, signals),
      ..._opportunities(stage),
    ];
  }

  static Intervention _primary(
    DiagnosticResult result,
    LadderStage stage,
    FinancialSignals? s,
  ) {
    // Bleeding / heavy debt: break the loan cycle first.
    if (stage == LadderStage.bleeding ||
        (s?.hasPredatoryDebtCycle ?? false)) {
      return const Intervention(
        kind: InterventionKind.primary,
        pillar: Pillar.borrow,
        title: 'Break the loan cycle',
        body: 'Stop taking new loan-app loans, even for one cycle. Every fresh '
            'loan resets the trap. List what you owe, smallest first, and put '
            'every spare naira on the smallest until it clears.',
      );
    }

    // Surviving / deficit: stop the bleed from the biggest leak.
    if (stage == LadderStage.surviving || (s?.inDeficit ?? false)) {
      final leak = s?.topLeak;
      final amount = leak == null ? null : s?.spendByCategory[leak];
      final where = (leak != null && amount != null && amount > 0)
          ? 'The ${Money.compact(amount)} on ${leak.label.toLowerCase()} is '
              'where your buffer keeps dying'
          : 'Your non-essential spending is where the buffer keeps dying';
      return Intervention(
        kind: InterventionKind.primary,
        pillar: Pillar.spend,
        title: 'Build your first buffer',
        body: '$where. Redirect it into a separate savings pocket until you '
            'have one month of expenses set aside — that\'s what turns a bad '
            'month into a manageable one.',
      );
    }

    // Stabilizing: make saving automatic and consistent.
    if (stage == LadderStage.stabilizing) {
      return const Intervention(
        kind: InterventionKind.primary,
        pillar: Pillar.save,
        title: 'Automate your saving',
        body: 'You\'re saving, but not consistently. Set an automatic transfer '
            'the day your income lands, so saving happens before spending — '
            'aim for three months of expenses as your emergency fund.',
      );
    }

    // Building: put the surplus to work toward a goal.
    if (stage == LadderStage.building) {
      return const Intervention(
        kind: InterventionKind.primary,
        pillar: Pillar.plan,
        title: 'Give your surplus a job',
        body: 'You have a consistent surplus — now direct it. Pick one goal '
            '(a bigger emergency fund, an investment, a major purchase) and '
            'route the surplus there automatically so it compounds.',
      );
    }

    // Compounding: diversify and let money work.
    return const Intervention(
      kind: InterventionKind.primary,
      pillar: Pillar.earn,
      title: 'Make your money work harder',
      body: 'The fundamentals are strong. Focus on growing and diversifying — '
          'inflation-beating investments and a second income stream so your '
          'wealth builds even when you\'re not working.',
    );
  }

  static List<Intervention> _guardrails(
    DiagnosticResult result,
    LadderStage stage,
    FinancialSignals? s,
  ) {
    final out = <Intervention>[];
    final borrow = result.pillarScores[Pillar.borrow] ?? 100;

    if (borrow < 60 && stage != LadderStage.bleeding) {
      out.add(const Intervention(
        kind: InterventionKind.guardrail,
        pillar: Pillar.borrow,
        title: 'A new loan would set you back',
        body: 'Taking another loan-app loan right now risks pushing you back '
            'down the ladder. We\'ll warn you before that happens.',
      ));
    }
    if (s != null && s.inDeficit && stage != LadderStage.surviving) {
      out.add(const Intervention(
        kind: InterventionKind.guardrail,
        pillar: Pillar.spend,
        title: 'You\'re spending faster than you earn',
        body: 'Some months are running at a deficit. Watch the mid-month mark '
            '— that\'s usually where it tips.',
      ));
    }
    return out;
  }

  static List<Intervention> _habits(
    DiagnosticResult result,
    FinancialSignals? s,
  ) {
    final out = <Intervention>[];
    if ((s?.savingsPersistence ?? 0) >= 0.6) {
      out.add(const Intervention(
        kind: InterventionKind.habit,
        pillar: Pillar.save,
        title: 'Consistent saving',
        body: 'You save most months — the single habit that predicts long-term '
            'wealth. Keep it running.',
      ));
    }
    if ((result.pillarScores[Pillar.earn] ?? 0) >= 70) {
      out.add(const Intervention(
        kind: InterventionKind.habit,
        pillar: Pillar.earn,
        title: 'Steady income',
        body: 'Your income is stable and/or diversified — a strong base to '
            'build everything else on.',
      ));
    }
    return out;
  }

  static List<Intervention> _opportunities(LadderStage stage) {
    // Gated on readiness: only surface next-level moves once the foundations
    // are in place.
    if (stage == LadderStage.building) {
      return [
        const Intervention(
          kind: InterventionKind.opportunity,
          pillar: Pillar.save,
          title: 'Start investing',
          body: 'With a buffer in place, money sitting idle loses value to '
              'inflation. When you\'re ready, we\'ll walk you through your '
              'first low-risk investment.',
        ),
      ];
    }
    if (stage == LadderStage.compounding) {
      return [
        const Intervention(
          kind: InterventionKind.opportunity,
          pillar: Pillar.earn,
          title: 'Diversify your income',
          body: 'A second reliable income stream is the next multiplier. '
              'We\'ll help you spot and build one.',
        ),
      ];
    }
    if (stage == LadderStage.stabilizing) {
      return [
        const Intervention(
          kind: InterventionKind.opportunity,
          pillar: Pillar.earn,
          title: 'Grow a side stream',
          body: 'Once your emergency fund is solid, a small side income can '
              'accelerate everything. Something to line up for next.',
        ),
      ];
    }
    return const [];
  }
}
