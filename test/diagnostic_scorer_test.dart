import 'package:flutter_test/flutter_test.dart';
import 'package:moneta/core/constants/pillars.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_questions.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_scorer.dart';

/// Picks option [index] for every question.
Map<String, int> _all(int index) =>
    {for (final q in kDiagnosticQuestions) q.id: index};

void main() {
  test('healthiest answers land in the Healthy band', () {
    final result = DiagnosticScorer.score(_all(0));
    expect(result.composite, greaterThanOrEqualTo(85));
    expect(result.band, 'Healthy');
  });

  test('least-healthy answers land in the Needs work band', () {
    final result = DiagnosticScorer.score(_all(3));
    expect(result.composite, lessThan(40));
    expect(result.band, 'Needs work');
  });

  test('the weakest pillar drives the first insight', () {
    final answers = _all(0)
      ..['borrow_load'] = 3
      ..['borrow_apr'] = 3;
    final result = DiagnosticScorer.score(answers);

    expect(
      result.pillarScores[Pillar.borrow]!,
      lessThan(result.pillarScores[Pillar.spend]!),
    );
    expect(result.insights.first.pillar, Pillar.borrow);
    expect(result.insights, hasLength(3));
  });

  test('missing answers score 0 without crashing', () {
    final result = DiagnosticScorer.score(const {});
    expect(result.composite, 0);
    expect(result.pillarScores[Pillar.spend], 0);
  });
}
