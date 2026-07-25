import 'package:flutter/material.dart';
import 'package:moneta/app/theme/app_spacing.dart';
import 'package:moneta/features/health_engine/domain/health_diagnosis.dart';
import 'package:moneta/features/health_engine/presentation/intervention_card.dart';
import 'package:moneta/features/health_engine/presentation/stage_visuals.dart';
import 'package:moneta/features/onboarding/presentation/widgets/pillar_breakdown.dart';
import 'package:moneta/features/onboarding/presentation/widgets/score_ring.dart';

/// The guest's first diagnosis: their ladder stage, the score behind it, the
/// AI-style narrative of what it means, and what to do about it.
class ResultView extends StatelessWidget {
  const ResultView({
    super.key,
    required this.diagnosis,
    required this.onCreateAccount,
    required this.onLater,
  });

  final HealthDiagnosis diagnosis;
  final VoidCallback onCreateAccount;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final stage = diagnosis.stage;
    final color = stageColor(stage);
    final result = diagnosis.result;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            Text('Your diagnosis',
                style: t.titleMedium?.copyWith(color: muted)),
            const SizedBox(height: AppSpacing.lg),

            // Ladder stage.
            Text("You're ", style: t.titleMedium?.copyWith(color: muted)),
            Text(stage.label, style: t.displayMedium?.copyWith(color: color)),
            const SizedBox(height: AppSpacing.md),
            LadderIndicator(stage: stage),
            const SizedBox(height: AppSpacing.md),
            Text(stage.summary, style: t.bodyLarge?.copyWith(color: muted)),
            const SizedBox(height: AppSpacing.xxl),

            // Score.
            Center(child: ScoreRing(score: result.composite, label: result.band)),
            const SizedBox(height: AppSpacing.xxl),

            // Narrative — what this means.
            _NarrativeCard(text: diagnosis.narrative),
            const SizedBox(height: AppSpacing.xl),

            // Interventions.
            Text('What to do about it', style: t.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            for (final intervention in diagnosis.interventions)
              InterventionCard(intervention: intervention),
            const SizedBox(height: AppSpacing.xl),

            // Pillar breakdown.
            Text('The detail behind it', style: t.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            PillarBreakdown(scores: result.pillarScores),
            const SizedBox(height: AppSpacing.xxl),

            FilledButton(
              onPressed: onCreateAccount,
              child: const Text('Save my diagnosis — create account'),
            ),
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: TextButton(
                onPressed: onLater,
                child: const Text('Maybe later'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NarrativeCard extends StatelessWidget {
  const _NarrativeCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_awesome, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text, style: t.bodyLarge?.copyWith(height: 1.5))),
        ],
      ),
    );
  }
}
