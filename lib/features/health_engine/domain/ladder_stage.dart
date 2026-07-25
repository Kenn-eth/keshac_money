import 'package:moneta/core/constants/pillars.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_models.dart';

/// The five rungs of the Moneta financial-health ladder.
///
/// Stage placement determines which interventions are even *eligible* (you
/// don't pitch investing to someone bleeding), while the 0–100 composite tracks
/// movement within and between stages. Ordered from worst to best; [index] is
/// the rung number (0–4).
enum LadderStage {
  bleeding(
    'Bleeding',
    'Money out exceeds money in, and debt is compounding the hole.',
  ),
  surviving(
    'Surviving',
    'Breaking even, but with no buffer — one shock from crisis.',
  ),
  stabilizing(
    'Stabilizing',
    'A buffer is forming and debt is under control. Saving is starting to stick.',
  ),
  building(
    'Building',
    'A consistent surplus you can direct — savings and goals are compounding.',
  ),
  compounding(
    'Compounding',
    'Diversified income and money that works for you. Wealth is building itself.',
  );

  const LadderStage(this.label, this.summary);

  final String label;
  final String summary;

  int get rung => index;

  /// Derives the ladder stage from a scored diagnostic.
  ///
  /// Primarily a function of the composite score, but a severe borrow score
  /// (heavy loan-app debt) gates the user down: you cannot be past Surviving
  /// while a predatory-debt cycle is draining income, regardless of other
  /// pillars. Kept pure over [DiagnosticResult] so Home can recompute it from
  /// the stored score without re-running the whole engine.
  static LadderStage fromResult(DiagnosticResult result) {
    final composite = result.composite;
    final borrow = result.pillarScores[Pillar.borrow] ?? 100;

    // Predatory-debt gate.
    if (borrow < 20) {
      return composite < 35 ? LadderStage.bleeding : LadderStage.surviving;
    }

    if (composite < 25) return LadderStage.bleeding;
    if (composite < 45) return LadderStage.surviving;
    if (composite < 62) return LadderStage.stabilizing;
    if (composite < 80) return LadderStage.building;
    return LadderStage.compounding;
  }
}
