import 'package:flutter/material.dart';
import 'package:moneta/app/theme/app_colors.dart';
import 'package:moneta/app/theme/app_spacing.dart';
import 'package:moneta/features/health_engine/domain/ladder_stage.dart';

/// The accent colour for a ladder stage — red at the bottom, brand green at the
/// top.
Color stageColor(LadderStage stage) {
  switch (stage) {
    case LadderStage.bleeding:
      return AppColors.negative;
    case LadderStage.surviving:
      return AppColors.amber;
    case LadderStage.stabilizing:
      return AppColors.amber;
    case LadderStage.building:
      return AppColors.brand;
    case LadderStage.compounding:
      return AppColors.brand;
  }
}

/// A five-rung indicator showing where the user sits on the ladder. Rungs up to
/// and including the current stage are filled with the stage colour.
class LadderIndicator extends StatelessWidget {
  const LadderIndicator({super.key, required this.stage});

  final LadderStage stage;

  @override
  Widget build(BuildContext context) {
    final track = Theme.of(context).colorScheme.outlineVariant;
    final color = stageColor(stage);
    return Row(
      children: [
        for (final s in LadderStage.values)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: s == LadderStage.values.last ? 0 : AppSpacing.xs,
              ),
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: s.rung <= stage.rung ? color : track,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
