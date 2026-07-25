import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta/app/theme/app_spacing.dart';
import 'package:moneta/core/supabase/supabase_providers.dart';
import 'package:moneta/features/auth/domain/auth_providers.dart';
import 'package:moneta/features/health_engine/application/intervention_engine.dart';
import 'package:moneta/features/health_engine/domain/intervention.dart';
import 'package:moneta/features/health_engine/domain/ladder_stage.dart';
import 'package:moneta/features/health_engine/presentation/intervention_card.dart';
import 'package:moneta/features/health_engine/presentation/stage_visuals.dart';
import 'package:moneta/features/home/domain/home_providers.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_models.dart';
import 'package:moneta/features/onboarding/presentation/widgets/insight_card.dart';
import 'package:moneta/features/onboarding/presentation/widgets/pillar_breakdown.dart';
import 'package:moneta/features/onboarding/presentation/widgets/score_ring.dart';

/// The signed-in dashboard: a greeting, the latest health score, the pillar
/// breakdown behind it, and the insights to act on. Pull down to refresh.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final async = ref.watch(latestDiagnosticProvider);
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    final fullName = user?.userMetadata?['full_name'] as String?;
    final greetingName = (fullName != null && fullName.trim().isNotEmpty)
        ? fullName.trim().split(' ').first
        : 'there';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Moneta'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () => ref.read(authServiceProvider).signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.refresh(latestDiagnosticProvider.future),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              Text('Hello, $greetingName', style: t.headlineSmall),
              const SizedBox(height: AppSpacing.xs),
              Text('Here\'s where your money stands.',
                  style: t.bodyLarge?.copyWith(color: muted)),
              const SizedBox(height: AppSpacing.xxl),
              async.when(
                loading: () => const _LoadingState(),
                error: (e, _) => _ErrorState(
                  onRetry: () => ref.invalidate(latestDiagnosticProvider),
                ),
                data: (result) => result == null
                    ? const _EmptyState()
                    : _Dashboard(result: result),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The populated dashboard for a user with a saved diagnostic.
class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.result});

  final DiagnosticResult result;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final stage = LadderStage.fromResult(result);
    final interventions = InterventionEngine.build(result, stage);
    final primaries = interventions
        .where((i) => i.kind == InterventionKind.primary)
        .toList();
    final Intervention? primary = primaries.isEmpty ? null : primaries.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Ladder stage.
        Text('You\'re', style: t.titleMedium?.copyWith(color: muted)),
        Text(stage.label,
            style: t.displaySmall?.copyWith(color: stageColor(stage))),
        const SizedBox(height: AppSpacing.md),
        LadderIndicator(stage: stage),
        const SizedBox(height: AppSpacing.md),
        Text(stage.summary, style: t.bodyMedium?.copyWith(color: muted)),
        const SizedBox(height: AppSpacing.xxl),

        Center(
          child: ScoreRing(score: result.composite, label: result.band),
        ),
        const SizedBox(height: AppSpacing.xxl),

        if (primary != null) ...[
          Text('Do this first', style: t.titleLarge),
          const SizedBox(height: AppSpacing.lg),
          InterventionCard(intervention: primary),
          const SizedBox(height: AppSpacing.xl),
        ],

        Text('How each part looks', style: t.titleLarge),
        const SizedBox(height: AppSpacing.lg),
        PillarBreakdown(scores: result.pillarScores),
        if (result.insights.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Text('What to focus on', style: t.titleLarge),
          const SizedBox(height: AppSpacing.lg),
          for (final insight in result.insights)
            InsightCard(insight: insight),
        ],
      ],
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: AppSpacing.xxxl),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: Column(
        children: [
          Icon(Icons.insights_outlined, size: 64, color: muted),
          const SizedBox(height: AppSpacing.lg),
          Text('No health score yet',
              style: t.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Complete the quick diagnostic to see where your money stands.',
            style: t.bodyMedium?.copyWith(color: muted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: Column(
        children: [
          Icon(Icons.cloud_off_outlined, size: 64, color: muted),
          const SizedBox(height: AppSpacing.lg),
          Text('Couldn\'t load your score',
              style: t.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Check your connection and try again.',
            style: t.bodyMedium?.copyWith(color: muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
