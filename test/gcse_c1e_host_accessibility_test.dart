import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_recap_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/uat/gcse_c1d/gcse_c1d_assembly.dart';
import 'package:unified_math_tutor/uat/gcse_c1d/gcse_c1d_uat_app.dart';

import 'support/gcse_c1a_fixture.dart';
import 'support/lesson_test_utils.dart' as lesson;

/// GCSE-C1E host accessibility acceptance of the isolated GCSE Counting UAT
/// journey, for both review alternatives (neither is selected):
/// - outcome grids scroll sideways at 200% text instead of overflowing;
/// - trees wrap and number every leaf in reading order;
/// - two-circle counts are the authored counts, inside the drawing and
///   never overlapping;
/// - each diagram is one screen-reader node whose label is its reading, in
///   example order;
/// - the recap heading is a heading, Finish is labelled and ≥ 48 dp;
/// - keyboard (and so Switch Access style sequential) focus reaches and
///   activates Worked examples, Continue to recap and Finish, and never
///   stops inside a diagram;
/// - text contrast passes in light and dark.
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
    expect((await availability.decisionFor(gcseC1dLessonId)).available,
        isTrue);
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

  List<WorkedExample> examplesOf(String profile) => [
        for (final e in full.workedExamples)
          if (contract.profiles[profile]!.contains(e.id)) e,
      ];

  Finder scrollable() => find.byType(Scrollable).first;

  Future<void> scrollTo(WidgetTester tester, Finder f) async {
    await tester.scrollUntilVisible(f, 200, scrollable: scrollable());
    await tester.pump();
  }

  Future<void> openExamples(WidgetTester tester, String profile) async {
    await tester.pumpWidget(GcseC1dUatApp(
        router:
            gcseC1dUatRouter(catalog: catalog, availability: availability)));
    final open = find.byKey(ValueKey('gcseC1dUatOpen-$profile'));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('gcseC1dUatStatus')));
    await scrollTo(tester, open);
    await lesson.tapAndSettle(tester, open);
    final we = find.byKey(const Key('lessonWorkedExamplesButton'));
    await lesson.pumpUntilFound(tester, we);
    await scrollTo(tester, we);
    await lesson.tapAndSettle(tester, we);
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonContinueToRecapButton')));
  }

  for (final profile in gcseC1dProfiles) {
    group(profile, () {
      testWidgets('200% portrait: grids scroll, trees number leaves, '
          'two-circle counts sit apart', (tester) async {
        final semantics = tester.ensureSemantics();
        const size = lesson.pixel6aPortrait;
        lesson.setViewport(tester, size, textScale: 2.0);
        await openExamples(tester, profile);
        var lastY = double.negativeInfinity;
        var gridsThatScroll = 0;
        for (final e in examplesOf(profile)) {
          for (final (i, d) in e.diagrams.indexed) {
            final f = find.byKey(ValueKey('lessonDiagram-${e.id}-${i + 1}'));
            await scrollTo(tester, f);
            expect(tester.takeException(), isNull, reason: '${e.id} $i');
            final rect = tester.getRect(f);
            expect(rect.right, lessThanOrEqualTo(size.width + 0.5));
            // Reading order: diagrams follow example and step order.
            final y = rect.top +
                Scrollable.of(tester.element(f)).position.pixels;
            expect(y, greaterThan(lastY), reason: '${e.id} $i');
            lastY = y;
            // One screen-reader node: the full reading, nothing inside.
            final node = tester.getSemantics(f);
            expect(node.label, d.reading);
            expect(node.childrenCount, 0, reason: '${e.id} $i');
            switch (d) {
              case LessonOutcomeGrid():
                final scroll = find.descendant(
                    of: f,
                    matching: find.byKey(const Key('lessonDiagramGridScroll')));
                final pos = Scrollable.of(tester.element(find.descendant(
                        of: scroll, matching: find.byType(Table))))
                    .position;
                if (pos.maxScrollExtent > 0) {
                  gridsThatScroll++;
                  await tester.drag(scroll, const Offset(-300, 0));
                  await tester.pump();
                  expect(pos.pixels, greaterThan(0), reason: e.id);
                  pos.jumpTo(0);
                  await tester.pump();
                }
              case LessonTree():
                final leaves = <double>[];
                for (var n = 1; n <= d.leafCount; n++) {
                  final leaf = find.descendant(
                      of: f, matching: find.text('${d.leafLabel} $n'));
                  expect(leaf, findsOneWidget, reason: '${e.id} leaf $n');
                  leaves.add(tester.getTopLeft(leaf).dy);
                  expect(tester.getRect(leaf).right,
                      lessThanOrEqualTo(size.width + 0.5));
                }
                for (var n = 1; n < leaves.length; n++) {
                  expect(leaves[n], greaterThan(leaves[n - 1]),
                      reason: '${e.id}: leaf ${n + 1} after leaf $n');
                }
              case LessonTwoCircle():
                final rects = <Rect>[];
                for (final (key, value) in [
                  ('lessonTwoCircleFirstOnly', d.firstOnly),
                  ('lessonTwoCircleBoth', d.both),
                  ('lessonTwoCircleSecondOnly', d.secondOnly),
                  ('lessonTwoCircleNeither', d.neither),
                ]) {
                  final c = find.descendant(of: f, matching: find.byKey(Key(key)));
                  expect(find.descendant(of: c, matching: find.text('$value')),
                      findsOneWidget,
                      reason: key);
                  final r = tester.getRect(c);
                  expect(rect.contains(r.center), isTrue, reason: key);
                  rects.add(r);
                }
                for (var a = 0; a < rects.length; a++) {
                  for (var b = a + 1; b < rects.length; b++) {
                    expect(rects[a].overlaps(rects[b]), isFalse,
                        reason: 'two-circle counts $a and $b overlap');
                  }
                }
            }
          }
        }
        expect(gridsThatScroll, greaterThan(0),
            reason: 'at 200% portrait at least one grid must need scrolling');
        semantics.dispose();
      });

      testWidgets('recap heading, Finish label and size', (tester) async {
        final semantics = tester.ensureSemantics();
        lesson.setViewport(tester, lesson.pixel6aPortrait, textScale: 2.0);
        await openExamples(tester, profile);
        final cont = find.byKey(const Key('lessonContinueToRecapButton'));
        await scrollTo(tester, cont);
        await lesson.tapAndSettle(tester, cont);
        await lesson.pumpUntilFound(tester, find.byType(LessonRecapScreen));
        expect(tester.getSemantics(find.byKey(const Key('lessonRecapHeading'))),
            isSemantics(isHeader: true, label: full.recap!.heading));
        final finish = find.byKey(const Key('lessonFinishButton'));
        await scrollTo(tester, finish);
        expect(tester.getSize(finish).height, greaterThanOrEqualTo(48));
        final finishNode = tester.getSemantics(find.descendant(
            of: finish, matching: find.byType(FilledButton)));
        expect(finishNode.label, isNotEmpty);
        expect(finishNode,
            isSemantics(isButton: true, hasTapAction: true, isEnabled: true));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });

      testWidgets('keyboard focus reaches and activates every journey step',
          (tester) async {
        lesson.setViewport(tester, lesson.pixel6aPortrait);
        await tester.pumpWidget(GcseC1dUatApp(
            router: gcseC1dUatRouter(
                catalog: catalog, availability: availability)));
        final open = find.byKey(ValueKey('gcseC1dUatOpen-$profile'));
        await lesson.pumpUntilFound(tester, open);

        bool focusedWithin(Finder target) {
          final ctx = FocusManager.instance.primaryFocus?.context;
          if (ctx == null || target.evaluate().isEmpty) return false;
          final el = target.evaluate().single;
          var inside = false;
          if (ctx == el) return true;
          (ctx as Element).visitAncestorElements((a) {
            if (a == el) inside = true;
            return !inside;
          });
          return inside;
        }

        final diagrams = find.byWidgetPredicate((w) =>
            w.key is ValueKey<String> &&
            (w.key as ValueKey<String>).value.startsWith('lessonDiagram-'));

        Future<void> tabTo(Finder target, String what) async {
          for (var i = 0; i < 80; i++) {
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump(const Duration(milliseconds: 300));
            for (final d in diagrams.evaluate()) {
              expect(focusedWithin(find.byWidget(d.widget)), isFalse,
                  reason: 'focus stopped inside a diagram');
            }
            if (focusedWithin(target)) return;
          }
          fail('Tab never reached $what');
        }

        Future<void> activate() async {
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          for (var i = 0; i < 10; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        await tabTo(open, 'the $profile launcher button');
        await activate();
        await lesson.pumpUntilFound(
            tester, find.byKey(const Key('lessonNoQuestionsNote')));
        await tabTo(find.byKey(const Key('lessonWorkedExamplesButton')),
            'Worked examples');
        await activate();
        final cont = find.byKey(const Key('lessonContinueToRecapButton'));
        await lesson.pumpUntilFound(tester, cont);
        await tabTo(cont, 'Continue to recap');
        await activate();
        await lesson.pumpUntilFound(
            tester, find.byKey(const Key('lessonFinishButton')));
        await tabTo(
            find.byKey(const Key('lessonFinishButton')), 'Finish lesson');
        // The focused primary button shows the focus ring.
        final finishButton = find.descendant(
            of: find.byKey(const Key('lessonFinishButton')),
            matching: find.byType(FilledButton));
        final material = tester.widget<Material>(find
            .descendant(of: finishButton, matching: find.byType(Material))
            .first);
        expect((material.shape as OutlinedBorder).side.width,
            greaterThanOrEqualTo(2));
        await activate();
        await lesson.pumpUntilFound(
            tester, find.byKey(const Key('lessonCompletedLabel')));
        expect(find.byType(LessonScreen), findsOneWidget);
        expect(LessonProgressService.instance.isCompleted(gcseC1dLessonId),
            isTrue);
      });

      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        for (final (name, size) in [
          ('portrait', lesson.pixel6aPortrait),
          ('landscape', lesson.pixel6aLandscape),
        ]) {
          testWidgets('text contrast, $name, ${mode.name}', (tester) async {
            final semantics = tester.ensureSemantics();
            await LocalPreferencesService.instance.setThemeMode(mode);
            lesson.setViewport(tester, size);
            await openExamples(tester, profile);
            await expectLater(tester, meetsGuideline(textContrastGuideline));
            final cont =
                find.byKey(const Key('lessonContinueToRecapButton'));
            await scrollTo(tester, cont);
            await expectLater(tester, meetsGuideline(textContrastGuideline));
            await lesson.tapAndSettle(tester, cont);
            await lesson.pumpUntilFound(tester, find.byType(LessonRecapScreen));
            await scrollTo(tester, find.byKey(const Key('lessonFinishButton')));
            await expectLater(tester, meetsGuideline(textContrastGuideline));
            expect(
                Theme.of(tester.element(find.byType(LessonRecapScreen)))
                    .brightness,
                mode == ThemeMode.dark ? Brightness.dark : Brightness.light);
            semantics.dispose();
          });
        }
      }
    });
  }
}
