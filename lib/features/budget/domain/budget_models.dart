import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One spending category within a monthly budget: how much was planned and how
/// much has been spent so far.
class BudgetCategory {
  const BudgetCategory({
    required this.name,
    required this.allocated,
    required this.spent,
  });

  final String name;
  final num allocated;
  final num spent;

  /// 0.0–1.0+ — clamp at the UI edge so overspends still render a full bar.
  double get progress => allocated == 0 ? 0 : spent / allocated;

  bool get isOver => spent > allocated;

  num get remaining => allocated - spent;
}

/// A whole month's plan.
class MonthlyBudget {
  const MonthlyBudget({required this.month, required this.categories});

  /// Human label, e.g. "July 2026".
  final String month;
  final List<BudgetCategory> categories;

  num get totalAllocated =>
      categories.fold(0, (sum, c) => sum + c.allocated);

  num get totalSpent => categories.fold(0, (sum, c) => sum + c.spent);

  num get totalRemaining => totalAllocated - totalSpent;
}

/// The user's current budget.
///
/// TODO(backend): source this from a `budgets` / `budget_categories` table
/// (populated from linked-bank transactions via Mono). For now it returns
/// illustrative sample data so the screen is reviewable.
final currentBudgetProvider = Provider<MonthlyBudget>((ref) {
  return const MonthlyBudget(
    month: 'July 2026',
    categories: [
      BudgetCategory(name: 'Food & Groceries', allocated: 80000, spent: 62500),
      BudgetCategory(name: 'Transport', allocated: 40000, spent: 44200),
      BudgetCategory(name: 'Airtime & Data', allocated: 15000, spent: 9800),
      BudgetCategory(name: 'Rent & Utilities', allocated: 150000, spent: 150000),
      BudgetCategory(name: 'Savings', allocated: 60000, spent: 60000),
      BudgetCategory(name: 'Entertainment', allocated: 25000, spent: 18400),
    ],
  );
});
