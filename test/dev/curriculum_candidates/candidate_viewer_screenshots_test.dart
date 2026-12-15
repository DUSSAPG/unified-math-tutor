import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_package.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/curriculum_candidates_screen.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

import 'candidate_test_support.dart';

/// MI-CURR-04 layout evidence: renders the viewer with the app's real fonts
/// and writes PNGs. Runs only when asked:
///
///   flutter test --dart-define=MI_CURR04_SHOTS=OUTPUT_DIR \
///     --dart-define=FLUTTER_ROOT_FONTS=FLUTTER/bin/cache/artifacts/material_fonts \
///     test/dev/curriculum_candidates/candidate_viewer_screenshots_test.dart
const String _out = String.fromEnvironment('MI_CURR04_SHOTS');
const String _materialFonts = String.fromEnvironment('FLUTTER_ROOT_FONTS');

/// Styles that name no font family fall back to the system font (Roboto on
/// Android); the test engine's fallback draws boxes, so name Roboto here.
ThemeData _deviceFallback(ThemeData t) {
  final title = t.appBarTheme.titleTextStyle;
  final filled = t.filledButtonTheme.style;
  return t.copyWith(
    appBarTheme: t.appBarTheme
        .copyWith(titleTextStyle: title?.copyWith(fontFamily: 'Roboto')),
    filledButtonTheme: FilledButtonThemeData(
      style: filled?.copyWith(
        textStyle: WidgetStatePropertyAll(
            (filled.textStyle?.resolve({}) ?? const TextStyle())
                .copyWith(fontFamily: 'Roboto')),
      ),
    ),
  );
}

void main() {
  late CandidatePackage pkg;

  setUpAll(() async {
    if (_out.isEmpty) return; // opt-in only: every test below is skipped
    pkg = candidatePackage();
    Future<void> load(String family, List<String> files) async {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(Future.value(
            File(f).readAsBytesSync().buffer.asByteData()));
      }
      await loader.load();
    }

    await load('DMSans', ['assets/fonts/DMSans-Variable.ttf']);
    await load('DMSerifDisplay', ['assets/fonts/DMSerifDisplay-Regular.ttf']);
    await load('Roboto', ['$_materialFonts/roboto-regular.ttf']);
    await load('MaterialIcons', ['$_materialFonts/materialicons-regular.otf']);
  });

  const shots = <(String, Size, double, bool)>[
    ('pixel6a_portrait_1x', Size(412, 915), 1.0, false),
    ('pixel6a_portrait_2x', Size(412, 915), 2.0, false),
    ('pixel6a_landscape_2x', Size(915, 412), 2.0, false),
    ('lenovo_landscape_1x', Size(1333, 800), 1.0, false),
    ('lenovo_portrait_2x_dark', Size(800, 1333), 2.0, true),
  ];

  Future<void> capture(WidgetTester tester, String name) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('shotBoundary')));
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_out/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  Future<void> bring(WidgetTester tester, Finder target, Finder scrollable) async {
    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await tester.pump();
    await tester.scrollUntilVisible(target, 300,
        scrollable: scrollable, maxScrolls: 400);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
  }

  for (final (name, size, scale, dark) in shots) {
    testWidgets('screenshots: $name', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Finder listOf() => find.descendant(
          of: find.byKey(const Key('curriculumCandidatesList')),
          matching: find.byType(Scrollable));
      await tester.pumpWidget(RepaintBoundary(
        key: const Key('shotBoundary'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: _deviceFallback(dark ? AppTheme.dark() : AppTheme.light()),
          home: CurriculumCandidatesScreen(loader: () async => pkg),
        ),
      ));
      await tester.pumpAndSettle();
      await capture(tester, '${name}_1_status');

      await bring(tester, find.byKey(const Key('curriculumCandidatesSectionLinked')), listOf());
      await tester.tap(find.byKey(const Key('curriculumCandidatesSectionLinked')));
      await tester.pumpAndSettle();
      final list = listOf();
      final heading = find.text('MI.ENG.KS3.ALG.07 · KS3 candidate');
      await bring(tester, heading, list);
      await capture(tester, '${name}_2_linked');

      const id = 'combinatorics.subsets.seed0.practice.binomial_explain.attempt0';
      final tile = find.byKey(const ValueKey('candidate-tile-$id'));
      await bring(tester, tile, list);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      final detail = find.descendant(
          of: find.byWidgetPredicate((w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('candidate-detail-')),
          matching: find.byType(Scrollable)).first;
      final revealButton = find.byKey(const Key('candidateItemReveal'));
      await tester.scrollUntilVisible(revealButton, 300, scrollable: detail);
      await tester.ensureVisible(revealButton);
      await tester.pumpAndSettle();
      await tester.tap(revealButton);
      await tester.pumpAndSettle();
      final explanation = find.byKey(const Key('candidateItemExplanation'));
      await tester.scrollUntilVisible(explanation, 300, scrollable: detail);
      await tester.ensureVisible(explanation);
      await tester.pumpAndSettle();
      await capture(tester, '${name}_3_detail_revealed');

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await bring(tester, find.byKey(const Key('curriculumCandidatesSectionWorked')), listOf());
      await tester.tap(find.byKey(const Key('curriculumCandidatesSectionWorked')));
      await tester.pumpAndSettle();
      final wHeading = find.text('Linear equations · no curriculum binding');
      await bring(tester, wHeading, list);
      await capture(tester, '${name}_4_worked');
      expect(tester.takeException(), isNull);
    }, skip: _out.isEmpty);
  }
}
