import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta/core/constants/pillars.dart';
import 'package:moneta/core/supabase/supabase_providers.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_models.dart';

/// The signed-in user's most recent saved diagnostic, mapped back into the
/// typed [DiagnosticResult] the presentation widgets already understand.
///
/// Returns `null` when the user has no saved session yet (e.g. they created an
/// account without completing the guest diagnostic). Auto-disposes so a fresh
/// fetch runs each time the dashboard is shown, and can be invalidated to
/// pull-to-refresh.
final latestDiagnosticProvider =
    FutureProvider.autoDispose<DiagnosticResult?>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final uid = client.auth.currentUser?.id;
  if (uid == null) return null;

  final rows = await client
      .from('diagnostic_sessions')
      .select('composite_score,pillar_scores,insights,created_at')
      .eq('profile_id', uid)
      .order('created_at', ascending: false)
      .limit(1);

  if (rows.isEmpty) return null;
  return _resultFromRow(rows.first);
});

/// Rebuilds a [DiagnosticResult] from a `diagnostic_sessions` row. The jsonb
/// columns store pillars by their [Pillar.name], so we map keys back through
/// the enum and silently skip anything unrecognised (forward-compatible if the
/// scoring function ever adds a pillar the client doesn't know yet).
DiagnosticResult _resultFromRow(Map<String, dynamic> row) {
  final rawScores = (row['pillar_scores'] as Map).cast<String, dynamic>();
  final pillarScores = <Pillar, int>{};
  for (final pillar in Pillar.values) {
    final value = rawScores[pillar.name];
    if (value is num) pillarScores[pillar] = value.toInt();
  }

  final rawInsights = (row['insights'] as List).cast<dynamic>();
  final insights = <DiagnosticInsight>[];
  for (final item in rawInsights) {
    final map = (item as Map).cast<String, dynamic>();
    final pillar = _pillarByName(map['pillar'] as String?);
    if (pillar == null) continue;
    insights.add(
      DiagnosticInsight(pillar: pillar, text: map['text'] as String? ?? ''),
    );
  }

  return DiagnosticResult(
    composite: (row['composite_score'] as num).toInt(),
    pillarScores: pillarScores,
    insights: insights,
  );
}

Pillar? _pillarByName(String? name) {
  if (name == null) return null;
  for (final pillar in Pillar.values) {
    if (pillar.name == name) return pillar;
  }
  return null;
}
