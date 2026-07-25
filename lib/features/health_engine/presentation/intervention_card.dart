import 'package:flutter/material.dart';
import 'package:moneta/app/theme/app_colors.dart';
import 'package:moneta/app/theme/app_spacing.dart';
import 'package:moneta/features/health_engine/domain/intervention.dart';

/// Renders one [Intervention]. The primary action is emphasised (brand fill);
/// the rest are quieter outlined cards tagged with their role.
class InterventionCard extends StatelessWidget {
  const InterventionCard({super.key, required this.intervention});

  final Intervention intervention;

  bool get _isPrimary => intervention.kind == InterventionKind.primary;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    final bg = _isPrimary ? AppColors.brand : scheme.surface;
    final fg = _isPrimary ? AppColors.onBrand : scheme.onSurface;
    final mutedFg = _isPrimary
        ? AppColors.onBrand.withValues(alpha: 0.85)
        : scheme.onSurfaceVariant;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: _isPrimary
            ? null
            : Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_iconFor(intervention.kind), size: 16, color: mutedFg),
              const SizedBox(width: AppSpacing.xs),
              Text(
                intervention.kind.heading.toUpperCase(),
                style: t.labelSmall?.copyWith(
                  color: mutedFg,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(intervention.title,
              style: t.titleMedium?.copyWith(color: fg)),
          const SizedBox(height: AppSpacing.xs),
          Text(intervention.body, style: t.bodyMedium?.copyWith(color: mutedFg)),
        ],
      ),
    );
  }

  static IconData _iconFor(InterventionKind kind) {
    switch (kind) {
      case InterventionKind.primary:
        return Icons.bolt;
      case InterventionKind.guardrail:
        return Icons.shield_outlined;
      case InterventionKind.habit:
        return Icons.check_circle_outline;
      case InterventionKind.opportunity:
        return Icons.trending_up;
    }
  }
}
