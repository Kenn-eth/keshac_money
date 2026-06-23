import 'package:flutter/material.dart';
import 'package:moneta/app/theme/app_spacing.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_models.dart';
import 'package:moneta/features/onboarding/presentation/widgets/insight_card.dart';
import 'package:moneta/features/onboarding/presentation/widgets/pillar_breakdown.dart';
import 'package:moneta/features/onboarding/presentation/widgets/score_ring.dart';

/// The diagnostic result — the guest's first "dashboard": composite score,
/// the explainable pillar breakdown, and a few Nigeria-aware insights.
class ResultView extends StatelessWidget {
  const ResultView({
    super.key,
    required this.result,
    required this.onCreateAccount,
    required this.onLater,
  });

  final DiagnosticResult result;
  final VoidCallback onCreateAccount;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            Text('Your financial health', style: t.titleMedium?.copyWith(color: muted)),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: ScoreRing(score: result.composite, label: result.band),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text('How each part looks', style: t.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            PillarBreakdown(scores: result.pillarScores),
            const SizedBox(height: AppSpacing.xl),
            Text('What to focus on', style: t.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            for (final insight in result.insights) InsightCard(insight: insight),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: onCreateAccount,
              child: const Text('Save my score — create account'),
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
