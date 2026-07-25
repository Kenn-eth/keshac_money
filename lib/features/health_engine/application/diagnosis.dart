import 'dart:math' as math;

import 'package:moneta/core/constants/pillars.dart';
import 'package:moneta/features/health_engine/domain/financial_signals.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_models.dart';

/// Layer 2 — Diagnosis. Maps normalised [FinancialSignals] onto the five
/// pillars and the composite score. Kept deterministic and explainable: each
/// pillar is a transparent function of a few signals, and the composite uses
/// the same weights as the (future) server-side scorer.
abstract final class DiagnosisEngine {
  static const Map<Pillar, double> _weights = {
    Pillar.spend: 0.20,
    Pillar.save: 0.25,
    Pillar.borrow: 0.25,
    Pillar.earn: 0.20,
    Pillar.plan: 0.10,
  };

  static DiagnosticResult score(FinancialSignals s) {
    final pillarScores = {
      Pillar.spend: _spend(s),
      Pillar.save: _save(s),
      Pillar.borrow: _borrow(s),
      Pillar.earn: _earn(s),
      Pillar.plan: _plan(s),
    };

    var composite = 0.0;
    _weights.forEach((pillar, weight) {
      composite += (pillarScores[pillar] ?? 0) * weight;
    });

    return DiagnosticResult(
      composite: composite.round().clamp(0, 100),
      pillarScores: pillarScores,
      insights: _insights(pillarScores),
    );
  }

  static int _spend(FinancialSignals s) {
    var score = (1.0 - s.discretionaryRatio) * 100;
    if (s.inDeficit) score -= 20;
    return score.round().clamp(0, 100);
  }

  static int _save(FinancialSignals s) {
    final rate = (s.savingsRate * 100).clamp(0, 100);
    final persistence = s.savingsPersistence * 100;
    final buffer = (s.emergencyFundMonths / 6.0).clamp(0.0, 1.0) * 100;
    final score = 0.4 * rate + 0.3 * persistence + 0.3 * buffer;
    return score.round().clamp(0, 100);
  }

  static int _borrow(FinancialSignals s) {
    var score = 100 - (s.debtToIncome.clamp(0.0, 1.0) * 120);
    if (s.hasPredatoryDebtCycle) score -= 30;
    return score.round().clamp(0, 100);
  }

  static int _earn(FinancialSignals s) {
    final stability = s.incomeStability * 100;
    final diversity = (s.incomeStreams / 3.0).clamp(0.0, 1.0) * 100;
    final score = 0.6 * stability + 0.4 * diversity;
    return score.round().clamp(0, 100);
  }

  static int _plan(FinancialSignals s) {
    final persistence = s.savingsPersistence * 100;
    final directed = s.savingsRate > 0.1 ? 70.0 : 30.0;
    final score = 0.5 * persistence + 0.5 * directed;
    return score.round().clamp(0, 100);
  }

  /// Short per-pillar insights for the score surfaces (Home, result). The
  /// longer narrative lives in the narrative engine.
  static List<DiagnosticInsight> _insights(Map<Pillar, int> scores) {
    final ranked = scores.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final weakest = ranked.first.key;
    final second = ranked[math.min(1, ranked.length - 1)].key;
    final strongest = ranked.last.key;
    return [
      DiagnosticInsight(pillar: weakest, text: _weakCopy[weakest]!),
      if (second != weakest)
        DiagnosticInsight(pillar: second, text: _weakCopy[second]!),
      DiagnosticInsight(
        pillar: strongest,
        text: 'Your strongest area is ${strongest.label}. '
            "You're ahead of most people here — protect that.",
      ),
    ];
  }

  static const Map<Pillar, String> _weakCopy = {
    Pillar.spend:
        'Spending is your biggest drag. Trimming the non-essentials — data, '
            'eating out, impulse buys — is the fastest win this month.',
    Pillar.save:
        'Your safety net is thin. Even a small amount moved automatically each '
            'week builds the buffer that turns a bad month into a manageable one.',
    Pillar.borrow:
        'Debt is weighing you down. If any is loan-app debt, the true APR is '
            'likely far higher than it looks — clearing it frees real income.',
    Pillar.earn:
        'Your income swings a lot. A steadier base plus one reliable side '
            'stream would lift this quickly.',
    Pillar.plan:
        'There\'s no clear plan yet — the easiest area to move. Name one '
            'target and the rest gets easier.',
  };
}
