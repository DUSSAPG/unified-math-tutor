import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_recap_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_widgets.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_worked_examples_screen.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

import 'support/gcse_c1a_fixture.dart';
import 'support/gcse_c1c_overlay.dart';
import 'support/lesson_test_utils.dart' as lesson;

/// GCSE-C1C on the real lesson screens, enabled for development review
/// testing in tests only (the committed configuration lists it nowhere):
/// - diagrams render after their steps and announce their full reading;
/// - Learn paragraphs announce their spoken forms;
/// - Worked examples leads to the recap, which restates the key points in
///   order;
/// - finishing records only view and completion, never an answer, session
///   or evidence record;
/// - a lesson without a recap gets a truthful notice on the recap route
///   and writes nothing;
/// - everything lays out at 2.0× text in portrait and landscape, in both
///   themes.
void main() {
  final id = proposedLessonId();
  const algebraId = 'lc3_ks3_linear_equations';
  final bound = Lesson.bind(overlaidStructure(), overlaidText());
  final originalCatalog = LessonCatalogService.instance;
  final originalAvailability = LessonAvailabilityService.instance;
  final (reviewCatalog, reviewAvailability) = overlayServices(
      environment: LessonBuildEnvironment.development, enableForReview: true);

  void use() {
    LessonCatalogService.instance = reviewCatalog;
    LessonAvailabilityService.instance = reviewAvailability;
  }

  Widget app(String path, {ThemeMode mode = ThemeMode.light}) =>
      MaterialApp.router(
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
    // Preload outside fake async (see the C1B screens test).
    for (final l in [id, algebraId]) {
      expect((await reviewAvailability.decisionFor(l)).available, isTrue);
      await reviewCatalog.load(l, const Locale('en', 'GB'));
    }
  });
  setUp(() async => lesson.initLessonServices());
  tearDown(() {
    LessonCatalogService.instance = originalCatalog;
    LessonAvailabilityService.instance = originalAvailability;
    lesson.resetLessonServices();
  });

  Future<Map<String, Object?>> prefsSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    return {for (final k in prefs.getKeys()) k: prefs.get(k)};
  }

  testWidgets('diagrams render after their steps with their full reading',
      (tester) async {
    final semantics = tester.ensureSemantics();
    use();
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await tester.pumpWidget(app(lessonExamplesPath(id)));
    await lesson.pumpUntilFound(
        tester, find.byType(LessonWorkedExamplesScreen));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonContinueToRecapButton')));
    final scrollable = find.byType(Scrollable).first;
    for (final e in bound.workedExamples) {
      for (final (i, d) in e.diagrams.indexed) {
        final f = find.byKey(ValueKey('lessonDiagram-${e.id}-${i + 1}'));
        await tester.scrollUntilVisible(f, 250, scrollable: scrollable);
        await tester.pump();
        expect(tester.getSemantics(f), isSemantics(label: d.reading),
            reason: '${e.id} diagram ${i + 1}');
      }
    }
    // Marked cells carry a tick as well as colour.
    final marked = find.byKey(
        const ValueKey('lessonDiagram-we5_counting_probability-1'));
    await tester.scrollUntilVisible(marked, 250, scrollable: scrollable);
    expect(
        find.descendant(of: marked, matching: find.byIcon(Icons.check_circle)),
        findsNWidgets(3));
    // Example 1 keeps its linear list and has no diagram.
    expect(
        find.byKey(const ValueKey('lessonDiagram-we1_systematic_listing-1')),
        findsNothing);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Learn paragraphs announce their spoken forms', (tester) async {
    final semantics = tester.ensureSemantics();
    use();
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await tester.pumpWidget(app(lessonPath(id)));
    await lesson.pumpUntilFound(tester, find.byType(LessonScreen));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonNoQuestionsNote')));
    final s4 = bound.sections.firstWhere((s) => s.id == 's4_sample_spaces');
    final spoken = find.bySemanticsLabel(s4.paragraphSpoken(1)!);
    await tester.scrollUntilVisible(spoken, 250,
        scrollable: find.byType(Scrollable).first);
    expect(spoken, findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('recap: key points in order, Finish records completion only',
      (tester) async {
    final semantics = tester.ensureSemantics();
    use();
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    final keysBefore = (await prefsSnapshot()).keys.toSet();
    await tester.pumpWidget(app(lessonPath(id)));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonWorkedExamplesButton')));
    await lesson.tapAndSettle(
        tester, find.byKey(const Key('lessonWorkedExamplesButton')));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonContinueToRecapButton')));
    expect(find.byKey(const Key('lessonFinishButton')), findsNothing);
    expect(find.text('Continue to recap'), findsOneWidget);
    await lesson.tapAndSettle(
        tester, find.byKey(const Key('lessonContinueToRecapButton')));
    await lesson.pumpUntilFound(tester, find.byType(LessonRecapScreen));
    expect(LessonProgressService.instance.isCompleted(id), isFalse,
        reason: 'opening the recap records nothing');
    expect(tester.getSemantics(find.byKey(const Key('lessonRecapHeading'))),
        isSemantics(isHeader: true));
    var lastY = double.negativeInfinity;
    final scrollable = find.byType(Scrollable).first;
    for (final s in bound.sections) {
      final card = find.byKey(ValueKey('lessonRecapPoint-${s.id}'));
      await tester.scrollUntilVisible(card, 250, scrollable: scrollable);
      await tester.pump();
      expect(find.descendant(of: card, matching: find.text(s.heading)),
          findsOneWidget);
      expect(find.descendant(of: card, matching: find.text(s.keyPoint)),
          findsOneWidget);
      final y = tester.getTopLeft(card).dy +
          Scrollable.of(tester.element(card)).position.pixels;
      expect(y, greaterThan(lastY), reason: s.id);
      lastY = y;
    }
    // No score, practice or evidence on the recap.
    for (final k in [
      'lessonPracticeButton',
      'lessonFinishAndPractiseButton',
      'lessonResultsScore',
    ]) {
      expect(find.byKey(Key(k)), findsNothing);
    }
    await tester.scrollUntilVisible(
        find.byKey(const Key('lessonFinishButton')), 250,
        scrollable: scrollable);
    await lesson.tapAndSettle(
        tester, find.byKey(const Key('lessonFinishButton')));
    await lesson.pumpUntilGone(tester, find.byType(LessonRecapScreen));
    await lesson.pumpUntilFound(tester, find.byType(LessonScreen));
    expect(LessonProgressService.instance.isCompleted(id), isTrue);
    expect(
        LessonProgressService.instance
            .recordsFor(id)
            .map((r) => r['type'])
            .toSet(),
        {'lesson_viewed', 'lesson_completed'});
    final newKeys = (await prefsSnapshot()).keys.toSet().difference(keysBefore);
    expect(
        newKeys.every((k) =>
            k.startsWith('lesson_evidence_v1_') ||
            k == 'continue_learning_local_account_scope_token'),
        isTrue,
        reason: '$newKeys');
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('a lesson without a recap: truthful notice, no completion',
      (tester) async {
    use();
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await tester.pumpWidget(app(lessonRecapPath(algebraId)));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonRecapUnavailable')));
    expect(find.byKey(const Key('lessonFinishButton')), findsNothing);
    // The Learn page under the recap route records its usual view; the
    // recap route itself records nothing (no completion, answer or
    // evidence), as with the direct practice route in C1A.
    expect(
        LessonProgressService.instance
            .recordsFor(algebraId)
            .map((r) => r['type'])
            .toSet()
            .difference({'lesson_viewed'}),
        isEmpty);
    expect(LessonProgressService.instance.isCompleted(algebraId), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without the overlay Worked examples still finishes directly',
      (tester) async {
    use();
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await tester.pumpWidget(app(lessonExamplesPath(algebraId)));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonFinishButton')));
    expect(find.byKey(const Key('lessonContinueToRecapButton')), findsNothing);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final (name, size) in [
      ('portrait', lesson.pixel6aPortrait),
      ('landscape', lesson.pixel6aLandscape),
    ]) {
      testWidgets('2.0× text, $name, ${mode.name}: diagrams, Learn and recap',
          (tester) async {
        use();
        lesson.setViewport(tester, size, textScale: 2.0);
        await tester.pumpWidget(app(lessonPath(id), mode: mode));
        await lesson.pumpUntilFound(
            tester, find.byKey(const Key('lessonNoQuestionsNote')));
        final learn = find.byType(Scrollable).first;
        for (final s in bound.sections) {
          await tester.scrollUntilVisible(
              find.byKey(ValueKey('lessonSection-${s.id}')), 300,
              scrollable: learn);
          await tester.pump();
          expect(tester.takeException(), isNull, reason: s.id);
        }
        await tester.scrollUntilVisible(
            find.byKey(const Key('lessonWorkedExamplesButton')), 300,
            scrollable: learn);
        await lesson.tapAndSettle(
            tester, find.byKey(const Key('lessonWorkedExamplesButton')));
        await lesson.pumpUntilFound(
            tester, find.byKey(const Key('lessonContinueToRecapButton')));
        final examples = find.byType(Scrollable).first;
        for (final e in bound.workedExamples) {
          for (var i = 0; i < e.diagrams.length; i++) {
            final f = find.byKey(ValueKey('lessonDiagram-${e.id}-${i + 1}'));
            await tester.scrollUntilVisible(f, 300, scrollable: examples);
            await tester.pump();
            expect(tester.takeException(), isNull, reason: '${e.id} $i');
            // Diagrams never exceed the card width; grids scroll instead.
            final box = tester.getRect(f);
            expect(box.right, lessThanOrEqualTo(size.width + 0.5));
          }
        }
        await tester.scrollUntilVisible(
            find.byKey(const Key('lessonContinueToRecapButton')), 300,
            scrollable: examples);
        await lesson.tapAndSettle(
            tester, find.byKey(const Key('lessonContinueToRecapButton')));
        await lesson.pumpUntilFound(tester, find.byType(LessonRecapScreen));
        final recap = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
            find.byKey(const Key('lessonFinishButton')), 300,
            scrollable: recap);
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(
            tester.getSize(find.byKey(const Key('lessonFinishButton'))).height,
            greaterThanOrEqualTo(48));
        expect(
            Theme.of(tester.element(find.byType(LessonRecapScreen)))
                .brightness,
            mode == ThemeMode.dark ? Brightness.dark : Brightness.light);
      });
    }
  }
}
