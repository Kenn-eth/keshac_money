import 'package:flutter_test/flutter_test.dart';
import 'package:moneta/features/bank_linking/data/mock_mono_data.dart';
import 'package:moneta/features/health_engine/application/health_engine.dart';
import 'package:moneta/features/health_engine/domain/intervention.dart';
import 'package:moneta/features/health_engine/domain/ladder_stage.dart';

void main() {
  group('HealthEngine over mock archetypes', () {
    for (final account in MockMonoData.all) {
      test('${account.label} produces a coherent diagnosis', () {
        final d = HealthEngine.diagnose(account.transactions);

        // Score in range, exactly one primary intervention, narrative present.
        expect(d.result.composite, inInclusiveRange(0, 100));
        expect(
          d.interventions
              .where((i) => i.kind == InterventionKind.primary)
              .length,
          1,
        );
        expect(d.narrative, isNotEmpty);

        // Print for eyeballing the tuning.
        // ignore: avoid_print
        print('${account.label.padRight(28)} '
            '-> ${d.stage.label.padRight(12)} '
            'score=${d.result.composite} '
            'DTI=${d.signals.debtToIncome.toStringAsFixed(2)} '
            'save=${(d.signals.savingsRate * 100).round()}% '
            'predatory=${d.signals.hasPredatoryDebtCycle}');
      });
    }

    test('archetypes are ordered up the ladder', () {
      int rungOf(MockMonoAccount a) =>
          HealthEngine.diagnose(a.transactions).stage.rung;

      expect(rungOf(MockMonoData.trappedHustler),
          lessThan(rungOf(MockMonoData.buildingSaver)));
      expect(rungOf(MockMonoData.buildingSaver),
          lessThanOrEqualTo(rungOf(MockMonoData.compoundingInvestor)));
    });

    test('the trapped hustler shows a predatory debt cycle', () {
      final d = HealthEngine.diagnose(MockMonoData.trappedHustler.transactions);
      expect(d.signals.hasPredatoryDebtCycle, isTrue);
      expect(d.stage.rung, lessThanOrEqualTo(LadderStage.surviving.rung));
    });
  });
}
