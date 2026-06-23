import 'package:flutter/material.dart';
import 'package:moneta/app/theme/app_colors.dart';
import 'package:moneta/app/theme/app_spacing.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_models.dart';

/// A single plain-language insight, tagged with the pillar it speaks to.
class InsightCard extends StatelessWidget {
  const InsightCard({super.key, required this.insight});

  final DiagnosticInsight insight;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: AppColors.brandLight,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Text(
              insight.pillar.label,
              style: t.labelSmall?.copyWith(color: AppColors.brand),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(insight.text, style: t.bodyMedium),
        ],
      ),
    );
  }
}
