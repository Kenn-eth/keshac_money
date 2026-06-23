import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta/app/theme/app_theme.dart';
import 'package:moneta/preview.dart';

/// Renders [PreviewScreen] to PNG golden files using the software test
/// renderer — no browser, GPU, or WebGL involved. Run with:
///
///   flutter test --update-goldens test/preview_golden_test.dart
///
/// Output: test/goldens/preview_light.png and preview_dark.png.
///
/// Fonts are loaded in setUpAll (real async) — calling FontLoader.load() inside
/// a testWidgets body hangs, because the test runs on a fake clock the load
/// future never advances.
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

Future<void> _capture(WidgetTester tester, ThemeData theme, String name) async {
  tester.view.physicalSize = const Size(900, 4000);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: PreviewScreen(onToggleTheme: () {}),
    ),
  );
  await tester.pump();

  await expectLater(
    find.byType(PreviewScreen),
    matchesGoldenFile('goldens/$name.png'),
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
  });

  testWidgets('design preview — light', (tester) async {
    await _capture(tester, AppTheme.light, 'preview_light');
  });

  testWidgets('design preview — dark', (tester) async {
    await _capture(tester, AppTheme.dark, 'preview_dark');
  });
}
