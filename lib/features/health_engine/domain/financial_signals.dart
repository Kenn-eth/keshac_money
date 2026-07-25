import 'package:moneta/features/health_engine/domain/transaction_category.dart';

/// The normalised output of Layer 1 (Sensing): raw Mono transactions distilled
/// into the interpretable signals every downstream layer reasons over. These
/// are ratios and rhythms, not raw naira totals — that normalisation is what
/// makes deterministic diagnosis and intervention possible.
class FinancialSignals {
  const FinancialSignals({
    required this.periodDays,
    required this.monthlyInflow,
    required this.monthlyOutflow,
    required this.netMonthlyCashflow,
    required this.savingsRate,
    required this.savingsPersistence,
    required this.emergencyFundMonths,
    required this.incomeStreams,
    required this.incomeStability,
    required this.sideHustleRatio,
    required this.debtToIncome,
    required this.hasPredatoryDebtCycle,
    required this.discretionaryRatio,
    required this.spendByCategory,
    required this.topLeak,
  });

  /// Days spanned by the statement.
  final int periodDays;

  /// Naira in / out per month (averaged over the period).
  final double monthlyInflow;
  final double monthlyOutflow;

  /// Positive = surplus, negative = deficit.
  final double netMonthlyCashflow;

  /// Share of inflow that survives as savings (0.0–1.0, clamped).
  final double savingsRate;

  /// Share of months in which any deliberate saving happened (0.0–1.0).
  final double savingsPersistence;

  /// Emergency buffer expressed in months of expenses it could cover.
  final double emergencyFundMonths;

  /// Distinct income sources detected.
  final int incomeStreams;

  /// How regular income is (0.0 erratic – 1.0 steady).
  final double incomeStability;

  /// Share of income that comes from side hustle vs primary income (0.0–1.0).
  final double sideHustleRatio;

  /// Monthly debt servicing as a share of monthly income (0.0–1.0+).
  final double debtToIncome;

  /// True when the user is both borrowing from loan apps and spending a large
  /// share of income repaying them — the Stage 0 trap.
  final bool hasPredatoryDebtCycle;

  /// Discretionary spend as a share of total spend (0.0–1.0).
  final double discretionaryRatio;

  /// Total spend per category over the period (naira).
  final Map<TxnCategory, double> spendByCategory;

  /// The single biggest discretionary drain, if any — the intervention hook.
  final TxnCategory? topLeak;

  bool get inDeficit => netMonthlyCashflow < 0;
}
