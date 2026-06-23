import 'package:moneta/core/constants/pillars.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_models.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_questions.dart';

/// Client-side scoring for the guest diagnostic.
///
/// Mirrors the pillar framework so the diagnostic delivers value with no
/// backend. The authoritative, transaction-driven score is computed server-side
/// by the `calculate-health-score` Edge Function once the user has data; this
/// is the answers-only estimate, and insight copy here is a placeholder for the
/// Claude-generated insights that Edge Function returns.
abstract final class DiagnosticScorer {
  /// Composite weighting — kept in sync with the Edge Function.
  static const Map<Pillar, double> _weights = {
    Pillar.spend: 0.20,
    Pillar.save: 0.25,
    Pillar.borrow: 0.25,
    Pillar.earn: 0.20,
    Pillar.plan: 0.10,
  };

  /// Scores [answers] (question id → chosen option index) into a result.
  static DiagnosticResult score(Map<String, int> answers) {
    final byPillar = <Pillar, List<int>>{};
    for (final question in kDiagnosticQuestions) {
      final choice = answers[question.id];
      if (choice == null || choice < 0 || choice >= question.options.length) {
        continue;
      }
      byPillar
          .putIfAbsent(question.pillar, () => [])
          .add(question.options[choice].value);
    }

    final pillarScores = <Pillar, int>{};
    for (final pillar in Pillar.values) {
      final values = byPillar[pillar] ?? const [];
      pillarScores[pillar] = values.isEmpty
          ? 0
          : (values.reduce((a, b) => a + b) / values.length).round();
    }

    var composite = 0.0;
    for (final entry in _weights.entries) {
      composite += (pillarScores[entry.key] ?? 0) * entry.value;
    }

    return DiagnosticResult(
      composite: composite.round().clamp(0, 100),
      pillarScores: pillarScores,
      insights: _insights(pillarScores),
    );
  }

  static List<DiagnosticInsight> _insights(Map<Pillar, int> scores) {
    final ranked = scores.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final weakest = ranked.first.key;
    final second = ranked[1].key;
    final strongest = ranked.last.key;
    return [
      DiagnosticInsight(pillar: weakest, text: _weakCopy[weakest]!),
      DiagnosticInsight(pillar: second, text: _weakCopy[second]!),
      DiagnosticInsight(
        pillar: strongest,
        text: 'Your strongest pillar is ${strongest.label}. '
            "You're ahead of most people here — keep that momentum.",
      ),
    ];
  }

  static const Map<Pillar, String> _weakCopy = {
    Pillar.spend:
        "Spending is pulling your score down most. Trimming the 'wants' — "
            'food delivery, subscriptions, impulse buys — is the fastest win '
            'this month.',
    Pillar.save:
        'Your safety net is thin. Even ₦5,000 set aside automatically each '
            'week builds the buffer that turns a bad month into a manageable '
            'one.',
    Pillar.borrow:
        'Borrowing is the biggest drag. If any of it is loan-app debt, check '
            'the true APR — many charge over 200% once you annualise the '
            '"small" weekly fee.',
    Pillar.earn:
        'Your income swings a lot. A steadier base plus one reliable side '
            'stream would lift this pillar quickly.',
    Pillar.plan:
        "You don't have a clear goal yet — the easiest pillar to move. Name "
            'one target, even a ₦100,000 emergency fund, and the rest gets '
            'easier.',
  };
}
