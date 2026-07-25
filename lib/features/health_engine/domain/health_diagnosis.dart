import 'package:moneta/features/health_engine/domain/financial_signals.dart';
import 'package:moneta/features/health_engine/domain/intervention.dart';
import 'package:moneta/features/health_engine/domain/ladder_stage.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_models.dart';

/// The complete output of one run of the engine: the deterministic score
/// ([result]), the ladder placement ([stage]) it gates on, the AI-style
/// narrative that translates the numbers into a story, and the ranked
/// [interventions]. [signals] is retained for richer copy and event detection.
class HealthDiagnosis {
  const HealthDiagnosis({
    required this.result,
    required this.stage,
    required this.narrative,
    required this.interventions,
    required this.signals,
  });

  final DiagnosticResult result;
  final LadderStage stage;
  final String narrative;
  final List<Intervention> interventions;
  final FinancialSignals signals;

  /// The single most important thing to do now, if any.
  Intervention? get primary => interventions
      .where((i) => i.kind == InterventionKind.primary)
      .cast<Intervention?>()
      .firstWhere((_) => true, orElse: () => null);
}
