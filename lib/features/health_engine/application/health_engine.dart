import 'package:moneta/features/bank_linking/domain/mono_transaction.dart';
import 'package:moneta/features/health_engine/application/diagnosis.dart';
import 'package:moneta/features/health_engine/application/intervention_engine.dart';
import 'package:moneta/features/health_engine/application/narrative.dart';
import 'package:moneta/features/health_engine/application/sensing.dart';
import 'package:moneta/features/health_engine/domain/health_diagnosis.dart';
import 'package:moneta/features/health_engine/domain/ladder_stage.dart';

/// The engine orchestrator: runs the full pipeline over a transaction stream.
///
///   Sensing → Diagnosis → Ladder placement → Intervention → Narrative
///
/// This is the "run" side of the Sensing → Diagnosis → Intervention →
/// Re-diagnosis loop. Re-diagnosis is simply calling [diagnose] again with an
/// updated transaction set — scheduled (~monthly) or on a structural event
/// (new loan, salary landed, big withdrawal, side-hustle spike).
abstract final class HealthEngine {
  static HealthDiagnosis diagnose(List<MonoTransaction> transactions) {
    final signals = SensingEngine.normalize(transactions);
    final result = DiagnosisEngine.score(signals);
    final stage = LadderStage.fromResult(result);
    final interventions =
        InterventionEngine.build(result, stage, signals: signals);
    final narrative = NarrativeEngine.diagnosisNarrative(result, stage, signals);

    return HealthDiagnosis(
      result: result,
      stage: stage,
      narrative: narrative,
      interventions: interventions,
      signals: signals,
    );
  }
}
