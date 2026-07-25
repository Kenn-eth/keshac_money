import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta/app/theme/app_colors.dart';
import 'package:moneta/app/theme/app_spacing.dart';
import 'package:moneta/core/utils/money.dart';
import 'package:moneta/features/budget/domain/budget_models.dart';

/// The Budget tab: a monthly plan overview plus a per-category breakdown of
/// planned vs spent.
class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budget = ref.watch(currentBudgetProvider);
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: const Text('Budget')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            Text(budget.month, style: t.titleMedium?.copyWith(color: muted)),
            const SizedBox(height: AppSpacing.md),
            _SummaryCard(budget: budget),
            const SizedBox(height: AppSpacing.xl),
            Text('Categories', style: t.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            for (final category in budget.categories)
              _CategoryRow(category: category),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Editing budgets is coming soon.')),
          );
        },
        icon: const Icon(Icons.tune),
        label: const Text('Adjust'),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.budget});

  final MonthlyBudget budget;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final remaining = budget.totalRemaining;
    final overBudget = remaining < 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.brand,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            overBudget ? 'Over budget by' : 'Left to spend',
            style: t.labelLarge?.copyWith(
              color: AppColors.onBrand.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            Money.format(remaining.abs()),
            style: t.displaySmall?.copyWith(color: AppColors.onBrand),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              _Stat(label: 'Planned', value: budget.totalAllocated),
              const SizedBox(width: AppSpacing.xl),
              _Stat(label: 'Spent', value: budget.totalSpent),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final num value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: t.labelMedium?.copyWith(
            color: AppColors.onBrand.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          Money.compact(value),
          style: t.titleMedium?.copyWith(color: AppColors.onBrand),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category});

  final BudgetCategory category;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final track = Theme.of(context).colorScheme.outlineVariant;
    final barColor = category.isOver ? AppColors.negative : AppColors.brand;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(category.name, style: t.titleSmall),
              Text(
                '${Money.compact(category.spent)} / '
                '${Money.compact(category.allocated)}',
                style: t.bodySmall?.copyWith(
                  color: category.isOver
                      ? AppColors.negative
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            child: LinearProgressIndicator(
              value: category.progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: track,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ],
      ),
    );
  }
}
