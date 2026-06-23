import 'package:flutter/material.dart';
import 'package:moneta/app/theme/app_colors.dart';
import 'package:moneta/app/theme/app_spacing.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_models.dart';

/// One question of the diagnostic, with selectable answer options.
class QuestionView extends StatelessWidget {
  const QuestionView({
    super.key,
    required this.question,
    required this.number,
    required this.total,
    required this.selected,
    required this.onSelect,
    required this.onBack,
  });

  final DiagnosticQuestion question;
  final int number;
  final int total;
  final int? selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: onBack,
        ),
        title: Text('Question $number of $total'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                child: LinearProgressIndicator(
                  value: number / total,
                  minHeight: 6,
                  backgroundColor: Theme.of(context).colorScheme.outlineVariant,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.brand),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              _PillarChip(label: question.pillar.label),
              const SizedBox(height: AppSpacing.md),
              Text(question.prompt, style: t.headlineSmall),
              const SizedBox(height: AppSpacing.xl),
              for (var i = 0; i < question.options.length; i++)
                _OptionTile(
                  label: question.options[i].label,
                  selected: selected == i,
                  onTap: () => onSelect(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillarChip extends StatelessWidget {
  const _PillarChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.brandLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: AppColors.brand, letterSpacing: 0.8),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Material(
        color: selected ? AppColors.brandLight : scheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: selected ? AppColors.brand : scheme.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
                ),
                if (selected)
                  const Icon(Icons.check_circle, color: AppColors.brand, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
