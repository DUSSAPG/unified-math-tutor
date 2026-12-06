import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_recap_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_worked_examples_screen.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/uat/gcse_c1d/gcse_c1d_assembly.dart';
import 'package:unified_math_tutor/uat/gcse_c1d/gcse_c1d_uat_app.dart';
import 'package:unified_math_tutor/uat/gcse_c1d/main_gcse_c1d_uat.dart';

import 'support/gcse_c1a_fixture.dart';
import 'support/lesson_test_utils.dart' as lesson;

/// GCSE-C1D: the isolated UAT shell drives the real lesson screens through
/// Learn → Worked examples → Recap → Finish for both review alternatives,
/// with Back navigation, stored records, large text, both themes and the
/// Flutter accessibility guidelines.
void main() {
  const en = Locale('en', 'GB');
  final full = Lesson.bind(gcseC1dStructure(), gcseC1dText());
  final contract = gcseC1dSlotContract();
  final originalCatalog = LessonCatalogService.instance;
  final originalAvailability = LessonAvailabilityService.instance;
  final (catalog, availability) = gcseC1dServices(
      parent: DiskBundle(const {}), environment: LessonBuildEnvironment.uat);

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Preload outside fake async (C1B gotcha).
    expect((await availability.decisionFor(gcseC1dLessonId)).reason,
        LessonAvailabilityReason.enabledForReviewTesting);
    catalog.profile = gcseC1dProfiles.first;
    await catalog.load(gcseC1dLessonId, en);
  });
  setUp(() async {
    await lesson.initLessonServices();
    catalog.profile = null;
    LessonCatalogService.instance = catalog;
    LessonAvailabilityService.instance = availability;
  });
  tearDown(() async {
    LessonCatalogService.instance = originalCatalog;
    LessonAvailabilityService.instance = originalAvailability;
    lesson.resetLessonServices();
    await LocalPreferencesService.instance.setThemeMode(ThemeMode.light);
  });

  Future<void> pumpUat(WidgetTester tester) async {
    final router =
        gcseC1dUatRouter(catalog: catalog, availability: availability);
    await tester.pumpWidget(GcseC1dUatApp(router: router));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('gcseC1dUatStatus')));
    await tester.scrollUntilVisible(
        find.byKey(const Key('gcseC1dUatAvailability')), 200,
        scrollable: find.byType(Scrollable).first);
    await lesson.pumpUntilFound(
        tester, find.textContaining('enabledForReviewTesting'));
  }

  Future<void> scrollTo(WidgetTester tester, Finder f) async {
    await tester.scrollUntilVisible(f, 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pump();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key));
    await lesson.pumpUntilFound(tester, f);
    await scrollTo(tester, f);
    await lesson.tapAndSettle(tester, f);
  }

  Future<void> tapValueKey(WidgetTester tester, String key) async {
    final f = find.byKey(ValueKey(key));
    await scrollTo(tester, f);
    await lesson.tapAndSettle(tester, f);
  }

  List<String> recordTypes() => [
        for (final r
            in LessonProgressService.instance.recordsFor(gcseC1dLessonId))
          r['type'] as String
      ];

  testWidgets('launcher: status, both alternatives, no default, no records',
      (tester) async {
    final semantics = tester.ensureSemantics();
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await pumpUat(tester);
    expect(find.textContaining('Educational acceptance: NO-GO'),
        findsOneWidget);
    for (final p in gcseC1dProfiles) {
      expect(find.byKey(ValueKey('gcseC1dUatOpen-$p')), findsOneWidget);
    }
    expect(find.textContaining('5 worked examples'), findsOneWidget);
    expect(find.textContaining('7 worked examples'), findsOneWidget);
    expect(catalog.profile, isNull);
    await lesson.pumpUntilFound(
        tester, find.text('Viewed: 0. Completed: 0. Other records: 0.'));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    // GCSE-C1E: restored after the primary-button token fix (was 3.73:1).
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  for (final profile in gcseC1dProfiles) {
    testWidgets('$profile: Learn → Worked examples → Recap → Finish',
        (tester) async {
      final semantics = tester.ensureSemantics();
      lesson.setViewport(tester, lesson.pixel6aPortrait);
      await pumpUat(tester);
      await tapValueKey(tester, 'gcseC1dUatOpen-$profile');
      expect(catalog.profile, profile);

      // Learn.
      await lesson.pumpUntilFound(
          tester, find.byKey(const Key('lessonNoQuestionsNote')));
      expect(find.byType(LessonScreen), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      expect(recordTypes(), ['lesson_viewed']);

      // Worked examples: exactly the profile's examples, in order.
      await tapKey(tester, 'lessonWorkedExamplesButton');
      await lesson.pumpUntilFound(
          tester, find.byKey(const Key('lessonContinueToRecapButton')));
      final expected = contract.profiles[profile]!;
      var lastY = double.negativeInfinity;
      for (final id in expected) {
        final card = find.byKey(ValueKey('lessonWorkedExample-$id'));
        await scrollTo(tester, card);
        expect(card, findsOneWidget, reason: id);
        final y = tester.getTopLeft(card).dy +
            Scrollable.of(tester.element(card)).position.pixels;
        expect(y, greaterThan(lastY), reason: id);
        lastY = y;
      }
      for (final e in full.workedExamples) {
        if (!expected.contains(e.id)) {
          expect(find.byKey(ValueKey('lessonWorkedExample-${e.id}')),
              findsNothing,
              reason: '${e.id} is not in $profile');
        }
      }
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      // Back from Worked examples returns to Learn, and forward again.
      await lesson.tapAndSettle(tester, find.byTooltip('Back').first);
      await lesson.pumpUntilGone(
          tester, find.byType(LessonWorkedExamplesScreen));
      expect(find.byType(LessonScreen), findsOneWidget);
      await tapKey(tester, 'lessonWorkedExamplesButton');

      // Recap: opening it records nothing.
      await tapKey(tester, 'lessonContinueToRecapButton');
      await lesson.pumpUntilFound(tester, find.byType(LessonRecapScreen));
      expect(recordTypes(), ['lesson_viewed']);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      // Finish records completion and returns to Learn.
      await tapKey(tester, 'lessonFinishButton');
      await lesson.pumpUntilGone(tester, find.byType(LessonRecapScreen));
      await lesson.pumpUntilFound(
          tester, find.byKey(const Key('lessonCompletedLabel')));
      expect(recordTypes().toSet(), {'lesson_viewed', 'lesson_completed'});
      expect(recordTypes().where((t) => t == 'lesson_completed'), hasLength(1));

      // Stored, not just in memory: the evidence list is in preferences.
      final prefs = await SharedPreferences.getInstance();
      final stored = [
        for (final k in prefs.getKeys())
          if (k.startsWith('lesson_evidence_v1_'))
            for (final r in prefs.getStringList(k)!)
              jsonDecode(r) as Map<String, dynamic>,
      ].where((r) => r['lessonId'] == gcseC1dLessonId).toList();
      expect(stored.map((r) => r['type']).toSet(),
          {'lesson_viewed', 'lesson_completed'});
      expect(stored.every((r) => r['contentVersion'] == full.contentVersion),
          isTrue);

      // Back from Learn returns to the launcher, which shows the records.
      await lesson.tapAndSettle(tester, find.byTooltip('Back').first);
      await lesson.pumpUntilFound(
          tester, find.byKey(const Key('gcseC1dUatRecords')));
      expect(
          tester
              .widget<Text>(find.byKey(const Key('gcseC1dUatRecords')))
              .data,
          contains('Completed: 1.'));
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }

  testWidgets('the theme choice switches the real lesson screens',
      (tester) async {
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await pumpUat(tester);
    await tapValueKey(tester, 'gcseC1dUatTheme-dark');
    expect(LocalPreferencesService.instance.themeMode.value, ThemeMode.dark);
    await tapValueKey(tester, 'gcseC1dUatOpen-c1a_five_slots');
    await lesson.pumpUntilFound(tester, find.byType(LessonScreen));
    expect(Theme.of(tester.element(find.byType(LessonScreen))).brightness,
        Brightness.dark);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final (name, size) in [
      ('portrait', lesson.pixel6aPortrait),
      ('landscape', lesson.pixel6aLandscape),
    ]) {
      testWidgets('2.0× text, $name, ${mode.name}: whole UAT journey',
          (tester) async {
        await LocalPreferencesService.instance.setThemeMode(mode);
        lesson.setViewport(tester, size, textScale: 2.0);
        await pumpUat(tester);
        expect(tester.takeException(), isNull, reason: 'launcher');
        await tapValueKey(tester, 'gcseC1dUatOpen-c1b_seven_examples');
        await lesson.pumpUntilFound(
            tester, find.byKey(const Key('lessonNoQuestionsNote')));
        await tapKey(tester, 'lessonWorkedExamplesButton');
        await lesson.pumpUntilFound(
            tester, find.byKey(const Key('lessonContinueToRecapButton')));
        for (final e in full.workedExamples) {
          for (var i = 0; i < e.diagrams.length; i++) {
            final f = find.byKey(ValueKey('lessonDiagram-${e.id}-${i + 1}'));
            await scrollTo(tester, f);
            expect(tester.takeException(), isNull, reason: '${e.id} $i');
            expect(tester.getRect(f).right,
                lessThanOrEqualTo(size.width + 0.5));
          }
        }
        await tapKey(tester, 'lessonContinueToRecapButton');
        await lesson.pumpUntilFound(tester, find.byType(LessonRecapScreen));
        await tapKey(tester, 'lessonFinishButton');
        await lesson.pumpUntilFound(
            tester, find.byKey(const Key('lessonCompletedLabel')));
        expect(Theme.of(tester.element(find.byType(LessonScreen))).brightness,
            mode == ThemeMode.dark ? Brightness.dark : Brightness.light);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a non-UAT build of the entry point shows only a refusal',
      (tester) async {
    await tester.pumpWidget(const GcseC1dNotUatApp());
    expect(find.byKey(const Key('gcseC1dNotUat')), findsOneWidget);
    expect(find.byType(LessonScreen), findsNothing);
  });
}
