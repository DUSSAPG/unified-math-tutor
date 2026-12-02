import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_worked_examples_screen.dart';
import 'package:unified_math_tutor/widgets/mascot_card.dart';

import 'support/lesson_test_utils.dart';

/// LC-1 Learn and Worked Examples screens at large text, in landscape, and
/// with Reduce Motion / Quiet Study Mode on. These screens load only the
/// small lesson assets (no question pack).
void main() {
  setUpAll(preloadLesson);
  tearDown(resetLessonServices);

  Future<void> openLesson(WidgetTester tester,
      {Locale locale = const Locale('en', 'GB')}) async {
    await tester.pumpWidget(lessonApp(
      lessonRouter('/topics/hub/lesson/$lessonId'),
      locale: locale,
    ));
    await pumpUntilFound(
        tester, find.byKey(const ValueKey('lessonSection-share')));
  }

  Future<void> openExamples(WidgetTester tester) async {
    await tester.pumpWidget(
        lessonApp(lessonRouter('/topics/hub/lesson/$lessonId/examples')));
    await pumpUntilFound(
        tester, find.byKey(const Key('lessonFinishAndPractiseButton')));
  }

  /// Scrolls the whole page, asserting nothing overflowed on the way.
  Future<void> scrollThrough(WidgetTester tester, Finder last) async {
    await tester.ensureVisible(last);
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  void expectTapTargets(WidgetTester tester) {
    for (final button in [
      ...tester.widgetList(find.byType(FilledButton)),
      ...tester.widgetList(find.byType(OutlinedButton)),
    ]) {
      final size = tester.getSize(find.byWidget(button));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    expect(find.byTooltip('Back'), findsOneWidget);
  }

  for (final (name, size, scale) in [
    ('portrait 1.0x', pixel6aPortrait, 1.0),
    ('portrait 2.0x', pixel6aPortrait, 2.0),
    ('landscape 2.0x', pixel6aLandscape, 2.0),
  ]) {
    testWidgets('lesson renders without overflow, $name', (tester) async {
      await initLessonServices();
      setViewport(tester, size, textScale: scale);
      await openLesson(tester);
      expect(find.byType(LessonScreen), findsOneWidget);
      await scrollThrough(
          tester, find.byKey(const Key('lessonPracticeButton')));
      expectTapTargets(tester);
    });

    testWidgets('worked examples render without overflow, $name',
        (tester) async {
      await initLessonServices();
      setViewport(tester, size, textScale: scale);
      await openExamples(tester);
      expect(find.byType(LessonWorkedExamplesScreen), findsOneWidget);
      await scrollThrough(
          tester, find.byKey(const Key('lessonFinishAndPractiseButton')));
      expectTapTargets(tester);
    });
  }

  testWidgets('headings are announced as headings', (tester) async {
    await initLessonServices();
    setViewport(tester, pixel6aPortrait);
    final handle = tester.ensureSemantics();
    await openLesson(tester);
    for (final heading in [
      'You will learn to',
      'Before you start',
      'What a ratio tells you',
      'Simplifying a ratio',
      'Equivalent ratios',
      'Sharing in a ratio',
    ]) {
      await tester.ensureVisible(find.text(heading));
      await tester.pump();
      expect(tester.getSemantics(find.text(heading)).flagsCollection.isHeader,
          isTrue,
          reason: heading);
    }
    handle.dispose();
  });

  for (final (name, prefs) in [
    ('Reduce Motion', {'reduce_motion': true}),
    ('Quiet Study Mode', {'quiet_study_mode': true}),
  ]) {
    testWidgets('$name: same content, no animation, no mascot', (tester) async {
      await initLessonServices(prefs: prefs);
      setViewport(tester, pixel6aPortrait);
      await openLesson(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.byType(MascotCard), findsNothing);
      expect(find.text('Sharing in a ratio'), findsOneWidget);
      expect(
          find.text('Find one part first. Add the parts only when the ratio '
              'is part:part and you need the number of parts in the whole; a '
              'part:whole ratio already gives it.'),
          findsOneWidget);

      await openExamples(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.byType(MascotCard), findsNothing);
      // Every step is visible at once; nothing is revealed over time.
      // Seven worked examples (LC-2R.C and LC-2R.D added two each), each
      // with at least four steps; only WE7 has a fifth.
      expect(find.text('Step 4'), findsNWidgets(7));
      expect(find.text('Step 5'), findsOneWidget);
    });
  }

  testWidgets('de-CH says plainly the lesson is in English', (tester) async {
    await initLessonServices();
    setViewport(tester, pixel6aPortrait);
    await openLesson(tester, locale: const Locale('de', 'CH'));
    expect(find.byKey(const Key('lessonEnglishContentNotice')), findsOneWidget);
    expect(find.text('Ratio: notation, simplifying and sharing'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
