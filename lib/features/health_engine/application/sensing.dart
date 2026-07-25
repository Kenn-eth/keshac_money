import 'dart:math' as math;

import 'package:moneta/features/bank_linking/domain/mono_transaction.dart';
import 'package:moneta/features/health_engine/domain/financial_signals.dart';
import 'package:moneta/features/health_engine/domain/transaction_category.dart';

/// Layer 1 — Sensing. Turns a raw Mono transaction stream into normalised
/// [FinancialSignals]. Everything here works on aggregates and ratios so the
/// occasional miscategorised row doesn't move the diagnosis.
abstract final class SensingEngine {
  static FinancialSignals normalize(List<MonoTransaction> txns) {
    if (txns.isEmpty) return _empty;

    final sorted = [...txns]..sort((a, b) => a.date.compareTo(b.date));
    final periodDays = math
        .max(1, sorted.last.date.difference(sorted.first.date).inDays);
    final months = math.max(1.0, periodDays / 30.0);

    // Bucket amounts by category and direction.
    final categorized = <MonoTransaction, TxnCategory>{
      for (final t in txns) t: TransactionCategorizer.categorize(t),
    };

    double sumWhere(bool Function(MonoTransaction, TxnCategory) test) {
      var total = 0.0;
      categorized.forEach((t, c) {
        if (test(t, c)) total += t.amount;
      });
      return total;
    }

    final inflow = sumWhere((t, _) => t.isCredit);
    final outflow = sumWhere((t, _) => t.isDebit);
    final salary = sumWhere((t, c) => c == TxnCategory.salary);
    final sideHustle = sumWhere((t, c) => c == TxnCategory.sideHustle);
    final loanIn = sumWhere((t, c) => c == TxnCategory.loanInflow);
    final loanRepay = sumWhere((t, c) => c == TxnCategory.loanRepayment);
    final savingsOut =
        sumWhere((t, c) => t.isDebit && c == TxnCategory.savings);

    final income = salary + sideHustle;
    final monthlyIncome = income / months;
    final monthlyInflow = inflow / months;
    final monthlyOutflow = outflow / months;
    final consumptionMonthly = (outflow - savingsOut) / months;

    // Saving = deliberate transfers + a discounted share of leftover surplus.
    // Money simply not spent in-period isn't confirmed saved (it may be float),
    // so leftover counts at a fraction; deliberate transfers count in full.
    const leftoverCreditsAsSaving = 0.5;
    final explicitSavingMonthly = savingsOut / months;
    final leftover = math.max(0.0, monthlyIncome - consumptionMonthly);
    final savingMonthly =
        explicitSavingMonthly + leftover * leftoverCreditsAsSaving;
    final savingsRate = monthlyIncome <= 0
        ? 0.0
        : (savingMonthly / monthlyIncome).clamp(0.0, 1.0);

    // Emergency buffer, approximated from accumulated saving flow (Mono rarely
    // gives reliable balances).
    final accumulatedSaving = savingMonthly * months;
    final emergencyFundMonths = consumptionMonthly <= 0
        ? 0.0
        : (accumulatedSaving / consumptionMonthly).clamp(0.0, 12.0);

    // Debt.
    final debtToIncome =
        monthlyIncome <= 0 ? 0.0 : (loanRepay / months) / monthlyIncome;
    final hasPredatoryDebtCycle = loanIn > 0 && debtToIncome > 0.15;

    // Income rhythm & diversity.
    final incomeStability = _incomeStability(categorized);
    final incomeStreams = _incomeStreams(categorized, salary, sideHustle);
    final sideHustleRatio = income <= 0 ? 0.0 : sideHustle / income;

    // Savings persistence: share of months with a deliberate savings transfer.
    final savingsPersistence = _savingsPersistence(categorized, months);

    // Discretionary spend & the biggest leak.
    final spendByCategory = <TxnCategory, double>{};
    categorized.forEach((t, c) {
      if (t.isDebit) {
        spendByCategory[c] = (spendByCategory[c] ?? 0) + t.amount;
      }
    });
    final totalSpend = spendByCategory.values.fold(0.0, (a, b) => a + b);
    final discretionarySpend = spendByCategory.entries
        .where((e) => e.key.isDiscretionary)
        .fold(0.0, (a, e) => a + e.value);
    final discretionaryRatio =
        totalSpend <= 0 ? 0.0 : discretionarySpend / totalSpend;
    final topLeak = _topLeak(spendByCategory);

    return FinancialSignals(
      periodDays: periodDays,
      monthlyInflow: monthlyInflow,
      monthlyOutflow: monthlyOutflow,
      netMonthlyCashflow: monthlyInflow - monthlyOutflow,
      savingsRate: savingsRate,
      savingsPersistence: savingsPersistence,
      emergencyFundMonths: emergencyFundMonths,
      incomeStreams: incomeStreams,
      incomeStability: incomeStability,
      sideHustleRatio: sideHustleRatio,
      debtToIncome: debtToIncome,
      hasPredatoryDebtCycle: hasPredatoryDebtCycle,
      discretionaryRatio: discretionaryRatio,
      spendByCategory: spendByCategory,
      topLeak: topLeak,
    );
  }

  /// Steadiness of income month to month, from the coefficient of variation of
  /// monthly income totals. 1.0 = perfectly regular, 0.0 = wildly erratic.
  static double _incomeStability(Map<MonoTransaction, TxnCategory> categorized) {
    final byMonth = <int, double>{};
    categorized.forEach((t, c) {
      if (c == TxnCategory.salary || c == TxnCategory.sideHustle) {
        final key = t.date.year * 12 + t.date.month;
        byMonth[key] = (byMonth[key] ?? 0) + t.amount;
      }
    });
    if (byMonth.length < 2) return byMonth.isEmpty ? 0.0 : 0.6;
    final values = byMonth.values.toList();
    final mean = values.reduce((a, b) => a + b) / values.length;
    if (mean <= 0) return 0.0;
    final variance = values
            .map((v) => (v - mean) * (v - mean))
            .reduce((a, b) => a + b) /
        values.length;
    final cv = math.sqrt(variance) / mean;
    return (1.0 - cv).clamp(0.0, 1.0);
  }

  static int _incomeStreams(
    Map<MonoTransaction, TxnCategory> categorized,
    double salary,
    double sideHustle,
  ) {
    var streams = salary > 0 ? 1 : 0;
    // Distinct side-hustle sources, approximated by the first token of the
    // narration.
    final sources = <String>{};
    categorized.forEach((t, c) {
      if (c == TxnCategory.sideHustle) {
        final token = t.narration.trim().split(RegExp(r'\s+')).first;
        if (token.isNotEmpty) sources.add(token.toLowerCase());
      }
    });
    streams += math.min(sources.length, 3);
    return streams;
  }

  static double _savingsPersistence(
    Map<MonoTransaction, TxnCategory> categorized,
    double months,
  ) {
    final savingMonths = <int>{};
    categorized.forEach((t, c) {
      if (t.isDebit && c == TxnCategory.savings) {
        savingMonths.add(t.date.year * 12 + t.date.month);
      }
    });
    return (savingMonths.length / months).clamp(0.0, 1.0);
  }

  static TxnCategory? _topLeak(Map<TxnCategory, double> spendByCategory) {
    TxnCategory? leak;
    var max = 0.0;
    spendByCategory.forEach((c, amount) {
      if (c.isDiscretionary && amount > max) {
        max = amount;
        leak = c;
      }
    });
    return leak;
  }

  static const _empty = FinancialSignals(
    periodDays: 0,
    monthlyInflow: 0,
    monthlyOutflow: 0,
    netMonthlyCashflow: 0,
    savingsRate: 0,
    savingsPersistence: 0,
    emergencyFundMonths: 0,
    incomeStreams: 0,
    incomeStability: 0,
    sideHustleRatio: 0,
    debtToIncome: 0,
    hasPredatoryDebtCycle: false,
    discretionaryRatio: 0,
    spendByCategory: {},
    topLeak: null,
  );
}
