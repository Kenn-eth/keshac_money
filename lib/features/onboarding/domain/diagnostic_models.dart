import 'package:moneta/core/constants/pillars.dart';

/// A single answer option for a diagnostic question.
class AnswerOption {
  const AnswerOption(this.label, this.value);

  /// Text shown to the user.
  final String label;

  /// Contribution to the question's pillar, 0–100 (higher is healthier).
  final int value;
}

/// One diagnostic question, tied to a single [Pillar].
class DiagnosticQuestion {
  const DiagnosticQuestion({
    required this.id,
    required this.pillar,
    required this.prompt,
    required this.options,
  });

  final String id;
  final Pillar pillar;
  final String prompt;
  final List<AnswerOption> options;
}

/// A generated, plain-language insight tied to a pillar.
class DiagnosticInsight {
  const DiagnosticInsight({required this.pillar, required this.text});

  final Pillar pillar;
  final String text;
}

/// The full output of the diagnostic: composite score, per-pillar scores, and
/// a few Nigeria-aware insights.
class DiagnosticResult {
  const DiagnosticResult({
    required this.composite,
    required this.pillarScores,
    required this.insights,
  });

  final int composite;
  final Map<Pillar, int> pillarScores;
  final List<DiagnosticInsight> insights;

  /// Plain-language band for the composite score.
  String get band {
    if (composite >= 70) return 'Healthy';
    if (composite >= 40) return 'Fair';
    return 'Needs work';
  }
}
