import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_widgets.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_worked_examples_screen.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

import 'support/gcse_c1a_fixture.dart';
import 'support/gcse_c1b_draft.dart';
import 'support/lesson_test_utils.dart' as lesson;

/// GCSE-C1B: the draft counting content on the real lesson screens.
///
/// Draft files are served from `docs/` in tests only. With the committed
/// configuration every route shows the unavailable notice. Enabled for
/// development review testing, the draft shows:
/// - five Learn sections, with header semantics, in reading order;
/// - seven worked examples in order, with their spoken maths;
/// - a Finish button and no Practice.
/// It lays out at 2.0× text in portrait and landscape, in both themes.
void main() {
  final id = proposedLessonId();
  final text = draftText();
  final sections = (text['sections'] as Map<String, dynamic>)
      .values
      .cast<Map<String, dynamic>>()
      .toList();
  final exampleIds =
      (draftStructure()['workedExamples'] as List).map((e) => e['id']).toList();
  final originalCatalog = LessonCatalogService.instance;
  final originalAvailability = LessonAvailabilityService.instance;
  final (defaultCatalog, defaultAvailability) =
      draftServices(environment: LessonBuildEnvironment.development);
  final (reviewCatalog, reviewAvailability) = draftServices(
      environment: LessonBuildEnvironment.development, enableForReview: true);

  void use(LessonCatalogService c, LessonAvailabilityService a) {
    LessonCatalogService.instance = c;
    LessonAvailabilityService.instance = a;
  }

  Widget app(String path, ThemeMode mode) => MaterialApp.router(
        routerConfig: lesson.lessonRouter(path),
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: mode,
        locale: const Locale('en', 'GB'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      );

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Preload outside fake async, so no widget test awaits a load that was
    // started inside another test's fake-async zone.
    expect((await defaultAvailability.decisionFor(id)).reason,
        LessonAvailabilityReason.notEnabled);
    expect((await reviewAvailability.decisionFor(id)).reason,
        LessonAvailabilityReason.enabledForReviewTesting);
    await reviewCatalog.load(id, const Locale('en', 'GB'));
  });
  setUp(() async => lesson.initLessonServices());
  tearDown(() {
    LessonCatalogService.instance = originalCatalog;
    LessonAvailabilityService.instance = originalAvailability;
    lesson.resetLessonServices();
  });

  for (final path in [lessonPath(id), lessonExamplesPath(id)]) {
    testWidgets('disabled by default: $path is unavailable', (tester) async {
      use(defaultCatalog, defaultAvailability);
      lesson.setViewport(tester, lesson.pixel6aPortrait);
      await tester.pumpWidget(app(path, ThemeMode.light));
      await lesson.pumpUntilFound(
          tester, find.byKey(const Key('lessonUnavailableNotice')));
      expect(find.text(sections.first['heading'] as String), findsNothing);
      expect(LessonProgressService.instance.recordsFor(id), isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Learn: five headed sections in reading order, no Practice',
      (tester) async {
    final semantics = tester.ensureSemantics();
    use(reviewCatalog, reviewAvailability);
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await tester.pumpWidget(app(lessonPath(id), ThemeMode.light));
    await lesson.pumpUntilFound(tester, find.byType(LessonScreen));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonNoQuestionsNote')));
    expect(find.byKey(const Key('lessonPracticeButton')), findsNothing);
    expect(find.text(text['title'] as String), findsWidgets);
    var lastY = double.negativeInfinity;
    for (final s in sections) {
      final heading = find.text(s['heading'] as String);
      await tester.ensureVisible(heading);
      await tester.pump();
      expect(tester.getSemantics(heading), isSemantics(isHeader: true),
          reason: s['heading'] as String);
      final key = find.text(s['keyPoint'] as String);
      await tester.ensureVisible(key);
      await tester.pump();
      final top = tester.getTopLeft(heading).dy;
      final keyTop = tester.getTopLeft(key).dy;
      expect(keyTop, greaterThan(top), reason: 'key point after heading');
      // Each heading is laid out after the previous section.
      final scrollable = Scrollable.of(tester.element(heading));
      final absolute = top + scrollable.position.pixels;
      expect(absolute, greaterThan(lastY));
      lastY = absolute;
    }
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Worked examples: seven in order, spoken maths, Finish only',
      (tester) async {
    final semantics = tester.ensureSemantics();
    use(reviewCatalog, reviewAvailability);
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await tester.pumpWidget(app(lessonExamplesPath(id), ThemeMode.light));
    await lesson.pumpUntilFound(
        tester, find.byType(LessonWorkedExamplesScreen));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonFinishButton')));
    expect(find.byKey(const Key('lessonFinishAndPractiseButton')),
        findsNothing);
    var lastY = double.negativeInfinity;
    final scrollable = find.byType(Scrollable).first;
    for (final e in exampleIds) {
      final card = find.byKey(ValueKey('lessonWorkedExample-$e'));
      await tester.scrollUntilVisible(card, 200, scrollable: scrollable);
      await tester.pump();
      final y = tester.getTopLeft(card).dy +
          Scrollable.of(tester.element(card)).position.pixels;
      expect(y, greaterThan(lastY), reason: '$e in order');
      lastY = y;
    }
    // The spoken grid of Example 5 replaces the bracketed pairs.
    final grid = ((text['workedExamples'] as Map)['we4_sample_spaces']
        as Map)['steps'][1] as Map;
    final gridText =
        find.byKey(const ValueKey('lessonWorkedExample-we4_sample_spaces'));
    await tester.scrollUntilVisible(gridText, 200, scrollable: scrollable);
    await tester.pump();
    expect(find.bySemanticsLabel(RegExp(RegExp.escape(
            (grid['workingSpoken'] as String).substring(0, 40)))),
        findsWidgets);
    await lesson.tapAndSettle(
        tester, find.byKey(const Key('lessonFinishButton')));
    await lesson.pumpUntilGone(tester, find.byType(LessonWorkedExamplesScreen));
    expect(LessonProgressService.instance.isCompleted(id), isTrue);
    expect(
        LessonProgressService.instance
            .recordsFor(id)
            .map((r) => r['type'])
            .toSet(),
        {'lesson_viewed', 'lesson_completed'});
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final (name, size) in [
      ('portrait', lesson.pixel6aPortrait),
      ('landscape', lesson.pixel6aLandscape),
    ]) {
      testWidgets('2.0× text, $name, ${mode.name}: all content lays out',
          (tester) async {
        use(reviewCatalog, reviewAvailability);
        lesson.setViewport(tester, size, textScale: 2.0);
        await tester.pumpWidget(app(lessonPath(id), mode));
        await lesson.pumpUntilFound(
            tester, find.byKey(const Key('lessonNoQuestionsNote')));
        final learn = find.byType(Scrollable).first;
        for (final s in sections) {
          await tester.scrollUntilVisible(
              find.text(s['keyPoint'] as String), 300,
              scrollable: learn);
          await tester.pump();
          expect(tester.takeException(), isNull, reason: s['heading']);
        }
        await tester.scrollUntilVisible(
            find.byKey(const Key('lessonWorkedExamplesButton')), 300,
            scrollable: learn);
        await lesson.tapAndSettle(
            tester, find.byKey(const Key('lessonWorkedExamplesButton')));
        await lesson.pumpUntilFound(
            tester, find.byKey(const Key('lessonFinishButton')));
        final examples = find.byType(Scrollable).first;
        for (final e in exampleIds) {
          await tester.scrollUntilVisible(
              find.byKey(ValueKey('lessonWorkedExample-$e')), 300,
              scrollable: examples);
          await tester.pump();
          expect(tester.takeException(), isNull, reason: '$e');
        }
        await tester.scrollUntilVisible(
            find.byKey(const Key('lessonFinishButton')), 300,
            scrollable: examples);
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(
            tester.getSize(find.byKey(const Key('lessonFinishButton'))).height,
            greaterThanOrEqualTo(48));
        final theme = Theme.of(
            tester.element(find.byKey(const Key('lessonFinishButton'))));
        expect(theme.brightness,
            mode == ThemeMode.dark ? Brightness.dark : Brightness.light);
      });
    }
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('${mode.name}: lesson text meets 4.5:1 contrast',
        (tester) async {
      use(reviewCatalog, reviewAvailability);
      lesson.setViewport(tester, lesson.pixel6aPortrait);
      await tester.pumpWidget(app(lessonExamplesPath(id), mode));
      await lesson.pumpUntilFound(
          tester, find.byKey(const Key('lessonFinishButton')));
      final colors = tester
          .element(find.byKey(const Key('lessonFinishButton')))
          .appColors;
      double ratio(Color a, Color b) {
        final la = a.computeLuminance(), lb = b.computeLuminance();
        final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
        return (hi + 0.05) / (lo + 0.05);
      }

      for (final surface in [colors.cardSurface, colors.background]) {
        expect(ratio(colors.primaryText, surface), greaterThanOrEqualTo(4.5));
      }
    });
  }
}
