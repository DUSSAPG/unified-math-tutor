import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_contract.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_lesson_bank.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_package.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_package_source.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/curriculum_candidates_screen.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

import 'candidate_test_support.dart';

/// MI-CURR-04 Phases 3, 4 and 6: the developer viewer and its layouts.
void main() {
  late CandidatePackage pkg;
  setUpAll(() => pkg = candidatePackage());

  const viewports = <(String, Size)>[
    ('Pixel 6a portrait', Size(412, 915)),
    ('Pixel 6a landscape', Size(915, 412)),
    ('Lenovo 2000x1200 landscape', Size(1333, 800)),
    ('Lenovo 2000x1200 portrait', Size(800, 1333)),
  ];

  Future<void> pumpViewer(
    WidgetTester tester, {
    Size size = const Size(412, 915),
    double textScale = 1.0,
    bool dark = false,
    Future<CandidatePackage> Function()? loader,
  }) async {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              key: const Key('openViewer'),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => CurriculumCandidatesScreen(
                    loader: loader ?? () async => pkg),
              )),
              child: const Text('Open viewer'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.byKey(const Key('openViewer')));
    await tester.pumpAndSettle();
  }

  Finder textContaining(String s) => find.textContaining(s);

  Finder listScrollable() => find.descendant(
      of: find.byKey(const Key('curriculumCandidatesList')),
      matching: find.byType(Scrollable));

  Finder detailScrollable() => find.descendant(
      of: find.byWidgetPredicate((w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('candidate-detail-')),
      matching: find.byType(Scrollable)).first;

  /// Scrolls [scrollable] from the top until [target] is built and then fully
  /// on screen (built is not enough: the cache area is off screen).
  Future<void> bringIn(WidgetTester tester, Finder target,
      {Finder? scrollable}) async {
    final s = scrollable ?? listScrollable();
    tester.state<ScrollableState>(s).position.jumpTo(0);
    await tester.pump();
    await tester.scrollUntilVisible(target, 300, scrollable: s, maxScrolls: 400);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
  }

  Future<void> showSection(WidgetTester tester, String key) async {
    final choice = find.byKey(Key(key));
    await bringIn(tester, choice);
    await tester.tap(choice);
    await tester.pumpAndSettle();
  }

  Future<void> openItem(WidgetTester tester, CandidateItem item) async {
    await showSection(
        tester,
        item.kind == CandidateItemKind.practice
            ? 'curriculumCandidatesSectionLinked'
            : 'curriculumCandidatesSectionWorked');
    final tile = find.byKey(ValueKey('candidate-tile-${item.id}'));
    await bringIn(tester, tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
  }

  Future<void> reveal(WidgetTester tester) async {
    final button = find.byKey(const Key('candidateItemReveal'));
    await bringIn(tester, button, scrollable: detailScrollable());
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Future<void> showInDetail(WidgetTester tester, String key) =>
      bringIn(tester, find.byKey(Key(key)), scrollable: detailScrollable());

  /// Every control must be fully on screen and hit-testable.
  void expectReachable(WidgetTester tester, Finder f, Size size) {
    expect(f, findsOneWidget);
    final r = tester.getRect(f);
    final screen = Offset.zero & size;
    expect(
        screen.contains(r.topLeft) &&
            screen.contains(r.bottomRight - const Offset(1, 1)),
        isTrue,
        reason: '$f at $r is off screen');
    expect(f.hitTestable(), findsOneWidget, reason: '$f is covered');
  }

  group('status and coverage', () {
    testWidgets('banner keeps verification and review apart', (tester) async {
      await pumpViewer(tester);
      expect(textContaining('Development candidates only'), findsOneWidget);
      expect(textContaining('Mathematically verified: 60 of 60'), findsOneWidget);
      expect(textContaining('714 intermediate claims'), findsOneWidget);
      expect(textContaining('Educator review: pending for all 60'), findsOneWidget);
      expect(textContaining('is not educator approval'), findsOneWidget);
      expect(textContaining('Educational acceptance: NO-GO'), findsOneWidget);
      expect(textContaining('Public release: NO-GO'), findsOneWidget);
      expect(textContaining('e9788bdf'), findsOneWidget);
    });

    testWidgets('coverage states the exact binding coverage', (tester) async {
      await pumpViewer(tester);
      await bringIn(tester, find.byKey(const Key('curriculumCandidatesCoverage')));
      expect(textContaining('40 of 60 items carry a proposed curriculum objective'),
          findsOneWidget);
      expect(textContaining('MI.ENG.KS3.ALG.07 — KS3 candidate: 20'),
          findsOneWidget);
      expect(textContaining('MI.ENG.KS3.PRB.03 — KS3 candidate: 4'),
          findsOneWidget);
      expect(
          textContaining('MI.ENG.ALEVEL.D1 — Beyond-GCSE enrichment; outside '
              'pilot formal coverage: 16'),
          findsOneWidget);
      expect(textContaining('20 of 60 items (worked examples) have no objective'),
          findsOneWidget);
      expect(textContaining('No formal or complete curriculum coverage'),
          findsOneWidget);
      expect(textContaining('28 items are parameter variants'), findsOneWidget);
    });

    testWidgets('topics show their levels and counts', (tester) async {
      await pumpViewer(tester);
      await bringIn(tester, find.byKey(const Key('curriculumCandidatesTopics')));
      expect(textContaining('Linear equations (algebra.linear_equation)'),
          findsOneWidget);
      expect(textContaining('Subsets and counting (combinatorics.subsets)'),
          findsOneWidget);
      expect(find.text('Levels: KS3 candidate'), findsOneWidget);
      expect(textContaining('Beyond-GCSE enrichment; outside pilot formal coverage'),
          findsWidgets);
      expect(textContaining('Practice: 20 · worked examples: 9'), findsOneWidget);
      expect(textContaining('Practice: 20 · worked examples: 11'), findsOneWidget);
    });

    testWidgets('the package notice is available', (tester) async {
      await pumpViewer(tester);
      await tester.tap(find.byKey(const Key('curriculumCandidatesNotice')));
      await tester.pumpAndSettle();
      expect(textContaining('MI-CURR-03 DEVELOPMENT CANDIDATES ONLY'),
          findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(textContaining('MI-CURR-03 DEVELOPMENT CANDIDATES ONLY'),
          findsNothing);
    });
  });

  group('sections are separated', () {
    testWidgets('linked practice is grouped by objective only',
        (tester) async {
      await pumpViewer(tester);
      expect(textContaining('Objective-linked practice (40)'), findsOneWidget);
      expect(textContaining('Worked examples awaiting curriculum mapping (20)'),
          findsOneWidget);
      await showSection(tester, 'curriculumCandidatesSectionLinked');
      final heading = find.text('MI.ENG.KS3.ALG.07 · KS3 candidate');
      await bringIn(tester, heading);
      expect(heading, findsOneWidget);
      await bringIn(tester, find.text('MI.ENG.ALEVEL.D1 · Beyond-GCSE enrichment; outside pilot formal coverage'));
      await bringIn(tester, find.text('MI.ENG.KS3.PRB.03 · KS3 candidate'));
      expect(find.text('No curriculum binding'), findsNothing);
      expect(find.byKey(ValueKey(
              'candidate-tile-${pkg.bank.workedExamples.first.id}')),
          findsNothing);
    });

    testWidgets('worked examples show no binding and no objective',
        (tester) async {
      await pumpViewer(tester);
      await showSection(tester, 'curriculumCandidatesSectionWorked');
      for (final h in [
        'Linear equations · no curriculum binding',
        'Subsets and counting · no curriculum binding',
      ]) {
        await bringIn(tester, find.text(h));
        expect(find.text(h), findsOneWidget);
      }
      expect(find.text('No curriculum binding'), findsWidgets);
      expect(textContaining('MI.ENG.'), findsNothing);
      await openItem(tester, pkg.bank.workedExamples.first);
      expect(textContaining('Awaiting curriculum mapping'), findsOneWidget);
      expect(textContaining('MI.ENG.'), findsNothing);
      expect(textContaining('not a curriculum binding'), findsOneWidget);
      expect(find.text('Worked example 1 of 20'), findsOneWidget);
    });

    testWidgets('the last tile of each section is reachable', (tester) async {
      await pumpViewer(tester);
      await openItem(tester, pkg.bank.practice.last);
      expect(find.text('Practice 40 of 40'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await openItem(tester, pkg.bank.workedExamples.last);
      expect(find.text('Worked example 20 of 20'), findsOneWidget);
    });
  });

  group('item detail', () {
    testWidgets('answers and explanations stay hidden until revealed',
        (tester) async {
      await pumpViewer(tester);
      await openItem(tester, pkg.bank.practice.first);
      await showInDetail(tester, 'candidateItemReview');
      expect(textContaining('Objective: MI.ENG.KS3.ALG.07'), findsOneWidget);
      expect(textContaining('Educator review: pending.'), findsOneWidget);
      expect(textContaining('Verification is not educator approval'),
          findsOneWidget);
      expect(find.byKey(const Key('candidateItemAnswer')), findsNothing);
      expect(find.byKey(const Key('candidateItemExplanation')), findsNothing);
      await reveal(tester);
      await showInDetail(tester, 'candidateItemAnswer');
      expect(find.text('x = 7'), findsOneWidget);
      await showInDetail(tester, 'candidateItemExplanation');
      expect(textContaining('Step 1. Add 5 to both sides'), findsOneWidget);
      // Moving on hides the next answer again.
      await tester.tap(find.byKey(const Key('candidateItemNext')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('candidateItemAnswer')), findsNothing);
    });

    testWidgets('Back returns to the list; Close leaves the viewer',
        (tester) async {
      await pumpViewer(tester);
      await openItem(tester, pkg.bank.practice.first);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('curriculumCandidatesList')), findsOneWidget);
      await openItem(tester, pkg.bank.practice.first);
      await tester.tap(find.byKey(const Key('candidateItemClose')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('curriculumCandidatesList')), findsNothing);
      expect(find.byKey(const Key('openViewer')), findsOneWidget);
    });

    testWidgets('Previous and Next stop at the ends', (tester) async {
      await pumpViewer(tester);
      await openItem(tester, pkg.bank.practice.first);
      expect(
          tester
              .widget<OutlinedButton>(
                  find.byKey(const Key('candidateItemPrevious')))
              .onPressed,
          isNull);
      await tester.tap(find.byKey(const Key('candidateItemNext')));
      await tester.pumpAndSettle();
      expect(find.text('Practice 2 of 40'), findsOneWidget);
      await tester.tap(find.byKey(const Key('candidateItemPrevious')));
      await tester.pumpAndSettle();
      expect(find.text('Practice 1 of 40'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await openItem(tester, pkg.bank.practice.last);
      expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('candidateItemNext')))
              .onPressed,
          isNull);
    });

    testWidgets('all 60 items display with their answer and explanation',
        (tester) async {
      await pumpViewer(tester);
      var shown = 0;
      Future<void> walk(List<CandidateItem> items, String kind) async {
        await openItem(tester, items.first);
        for (var i = 0; i < items.length; i++) {
          final item = items[i];
          expect(find.text('$kind ${i + 1} of ${items.length}'), findsOneWidget);
          expect(
              tester
                  .widget<Text>(find.byKey(const Key('candidateItemProblem')))
                  .data,
              item.problem);
          await reveal(tester);
          await showInDetail(tester, 'candidateItemAnswer');
          for (final p in item.answer.parts) {
            expect(textContaining(p.value), findsWidgets, reason: item.id);
          }
          await showInDetail(tester, 'candidateItemExplanation');
          expect(textContaining('Step ${item.steps.last.number}.'),
              findsOneWidget, reason: item.id);
          expect(tester.takeException(), isNull, reason: item.id);
          shown++;
          if (i < items.length - 1) {
            await tester.tap(find.byKey(const Key('candidateItemNext')));
            await tester.pumpAndSettle();
          }
        }
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
      }

      await walk(pkg.bank.practice, 'Practice');
      await walk(pkg.bank.workedExamples, 'Worked example');
      expect(shown, 60);
    });
  });

  group('refusal and missing package', () {
    testWidgets('a refused package shows the reason and no content',
        (tester) async {
      await pumpViewer(tester,
          loader: () async => throw const CandidateContractError(
              'archive_pin', r'$', 'archive SHA-256 is not the reviewed package'));
      expect(find.byKey(const Key('curriculumCandidatesRefused')), findsOneWidget);
      expect(textContaining('Check failed: archive_pin'), findsOneWidget);
      expect(find.byKey(const Key('curriculumCandidatesList')), findsNothing);
      expect(find.byKey(const Key('curriculumCandidatesNotice')), findsNothing);
    });

    testWidgets('a tampered archive is refused end to end', (tester) async {
      final bytes = candidateArchiveBytes();
      final tampered = [...bytes]..[60000] ^= 1;
      await pumpViewer(tester,
          loader: () async =>
              loadCandidatePackage(Uint8List.fromList(tampered)));
      expect(textContaining('Check failed: archive_pin'), findsOneWidget);
      expect(find.byKey(const Key('curriculumCandidatesList')), findsNothing);
    });

    testWidgets('no package path shows how to supply one', (tester) async {
      await pumpViewer(tester,
          loader: () =>
              readCandidateArchive('').then((b) => loadCandidatePackage(b)));
      expect(find.text('No candidate package'), findsOneWidget);
      expect(textContaining('MI_CURR_CANDIDATE_PACKAGE'), findsOneWidget);
    });
  });

  // ── Responsive matrix ──────────────────────────────────────────────────────
  // Uses the item with the longest explanation (a 441-character step) and the
  // second-longest problem statement.
  const longest =
      'combinatorics.subsets.seed0.practice.binomial_explain.attempt0';

  for (final dark in const [false, true]) {
    for (final scale in const [1.0, 2.0]) {
      for (final (name, size) in viewports) {
        final label = '$name, text ${scale}x${dark ? ', dark' : ''}';
        testWidgets('layout: $label', (tester) async {
          await pumpViewer(tester, size: size, textScale: scale, dark: dark);
          expect(tester.takeException(), isNull);
          // Every section, scrolled end to end.
          for (final section in const [
            'curriculumCandidatesSectionSummary',
            'curriculumCandidatesSectionLinked',
            'curriculumCandidatesSectionWorked',
          ]) {
            await showSection(tester, section);
            await tester.fling(listScrollable(), const Offset(0, -30000), 8000);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: section);
          }

          final item = pkg.bank.practice.firstWhere((i) => i.id == longest);
          await openItem(tester, item);
          await reveal(tester);
          await tester.fling(detailScrollable(), const Offset(0, -30000), 8000);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await showInDetail(tester, 'candidateItemExplanation');
          expect(textContaining(item.steps.first.reason.substring(0, 40)),
              findsOneWidget);

          expectReachable(tester, find.byType(BackButton), size);
          expectReachable(
              tester, find.byKey(const Key('candidateItemClose')), size);
          expectReachable(
              tester, find.byKey(const Key('candidateItemNext')), size);
          expectReachable(
              tester, find.byKey(const Key('candidateItemPrevious')), size);
          final index = pkg.bank.practice.indexOf(item);
          await tester.tap(find.byKey(const Key('candidateItemNext')));
          await tester.pumpAndSettle();
          expect(find.text('Practice ${index + 2} of 40'), findsOneWidget);
          await tester.tap(find.byKey(const Key('candidateItemClose')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('openViewer')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
