import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta/app/theme/app_theme.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_questions.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_scorer.dart';
import 'package:moneta/features/onboarding/presentation/question_view.dart';
import 'package:moneta/features/onboarding/presentation/result_view.dart';
import 'package:moneta/features/onboarding/presentation/welcome_view.dart';

/// Renders the onboarding screens to PNGs (software renderer — no browser/GPU).
///   flutter test --update-goldens test/onboarding_golden_test.dart
/// Output: test/goldens/onboarding_*.png

Future<void> _loadFonts() async {
  final jakarta = FontLoader('PlusJakartaSans');
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    final bytes = await File('assets/fonts/PlusJakartaSans-$weight.ttf')
        .readAsBytes();
    jakarta.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
  }
  await jakarta.load();

  // Material Icons, from the Flutter cache, so icons render in goldens.
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    final icons = FontLoader('MaterialIcons');
    final bytes = await File(
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ).readAsBytes();
    icons.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    await icons.load();
  }
}

Future<void> _capture(
  WidgetTester tester,
  Widget child,
  String name, {
  double height = 2340,
}) async {
  tester.view.physicalSize = Size(1080, height);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(debugShowCheckedModeBanner: false, theme: AppTheme.light, home: child),
  );
  await tester.pump();
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
  });

  // A realistic guest: solid earnings, thin borrowing/planning.
  final sampleAnswers = {
    'spend_control': 1,
    'spend_wants': 0,
    'save_runway': 1,
    'save_habit': 1,
    'borrow_load': 2,
    'borrow_apr': 3,
    'earn_shape': 1,
    'earn_trend': 1,
    'plan_goal': 2,
    'plan_confidence': 2,
  };

  testWidgets('onboarding — welcome', (tester) async {
    await _capture(tester, WelcomeView(onStart: () {}), 'onboarding_welcome');
  });

  testWidgets('onboarding — question', (tester) async {
    await _capture(
      tester,
      QuestionView(
        question: kDiagnosticQuestions[4],
        number: 5,
        total: kDiagnosticQuestions.length,
        selected: 2,
        onSelect: (_) {},
        onBack: () {},
      ),
      'onboarding_question',
    );
  });

  testWidgets('onboarding — result', (tester) async {
    await _capture(
      tester,
      ResultView(
        result: DiagnosticScorer.score(sampleAnswers),
        onCreateAccount: () {},
        onLater: () {},
      ),
      'onboarding_result',
      height: 3700,
    );
  });
}
