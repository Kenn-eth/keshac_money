import 'package:flutter/material.dart';
import 'package:moneta/app/theme/app_spacing.dart';
import 'package:moneta/core/constants/pillars.dart';
import 'package:moneta/features/onboarding/presentation/widgets/score_ring.dart';

/// Per-pillar score bars — the explainable breakdown behind the composite.
class PillarBreakdown extends StatelessWidget {
  const PillarBreakdown({super.key, required this.scores});

  final Map<Pillar, int> scores;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final track = Theme.of(context).colorScheme.outlineVariant;
    return Column(
      children: [
        for (final pillar in Pillar.values)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Row(
              children: [
                SizedBox(
                  width: 64,
                  child: Text(pillar.label, style: t.titleSmall),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    child: LinearProgressIndicator(
                      value: (scores[pillar] ?? 0) / 100,
                      minHeight: 8,
                      backgroundColor: track,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        ScoreRing.colorFor(scores[pillar] ?? 0),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                SizedBox(
                  width: 28,
                  child: Text(
                    '${scores[pillar] ?? 0}',
                    style: t.titleSmall,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
