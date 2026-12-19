// MI-PARENT-07: the complete developer-only parent journey, from learner
// selection through a matched MI-PARENT-05 guide and safely back to the
// parent workspace, without changing learner records.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/core/config/build_flags.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_guide_mapping.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_intelligence_screen.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_maths_help.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_maths_help_catalog.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_progress.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_support.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_support_view.dart';
import 'parent_intelligence_screen_test.dart' as host;
import 'parent_maths_help_screen_test.dart' as help;
import 'parent_support_screen_test.dart' as support;
import 'parent_support_test.dart' as fixtures;

/// Ada receives [forAda]; every other profile goes through the real
/// matcher with no records (missing, or unavailable when not synthetic).
class JourneySource implements ParentProgressSource {
  JourneySource(this.forAda, {this.topicStages = const {}});
  final ParentSupportRecommendation Function() forAda;
  final Map<String, List<String>> topicStages;
  int loads = 0;
  @override
  Future<ParentProgressSnapshot> load(String id) async {
    loads++;
    return ParentProgressSnapshot(
        learnerId: id,
        support:
            id == 'synthetic-a' ? forAda() : fixtures.recommend(learner: id),
        topicStages: id == 'synthetic-a' ? topicStages : const {});
  }
}

ParentSupportRecommendation activeFor(ParentMathsHelp guide) =>
    fixtures.recommend(
        cp: fixtures.checkpoint(topic: guide.topicId, stage: guide.stageId),
        content: fixtures.pack(topic: guide.topicId, stage: guide.stageId));

final mappedGuides =
    parentMathsHelp.where((g) => parentGuideMappingFor(g.id) != null).toList();

final _algebra = parentMathsHelp.singleWhere((g) => g.topicId == 'algebra');

Future<void> openAsAda(WidgetTester t, ParentProgressSource source,
    {double scale = 1, ThemeMode mode = ThemeMode.light}) async {
  await host.open(t, source: source, scale: scale, mode: mode);
  await help.chooseLearner(t, 'Ada synthetic');
  await t.pumpAndSettle();
}

Future<void> openRecommendedGuide(WidgetTester t) async {
  final link = find.byKey(const Key('parentSupportOpenGuide'));
  await help.reveal(t, link);
  await t.tap(link);
  await t.pumpAndSettle();
}

Future<void> expand(WidgetTester t, String section) async {
  await help.reveal(t, find.text(section));
  await t.tap(find.text(section));
  await t.pumpAndSettle();
}

/// True when the overview of the workspace is showing (not another area).
Future<void> expectOverview(WidgetTester t) async {
  expect(find.text('Open developer workspace'), findsNothing);
  expect(find.byKey(const Key('parentHelpTitle')), findsNothing);
  expect(find.byKey(const Key('parentJourneyContext')), findsNothing);
  expect(find.byKey(const Key('parentJourneyReturn')), findsNothing);
  final heading = find.byKey(const Key('parentRecordedProgressHeading'));
  await help.reveal(t, heading);
  expect(heading, findsOneWidget);
  final learner = find.byKey(const Key('selectedParentLearner'));
  await help.reveal(t, learner);
  expect(learner, findsOneWidget);
}

/// The bottom return button can sit beyond the shared helper's drag budget
/// on a long guide at 320 px / 200%; scroll to the true end instead.
Future<void> revealEnd(WidgetTester t, Finder target) async {
  final position =
      t.state<ScrollableState>(find.byType(Scrollable).first).position;
  for (var i = 0; i < 40; i++) {
    position.jumpTo(position.maxScrollExtent);
    await t.pump();
    if (target.hitTestable().evaluate().isNotEmpty) return;
  }
  expect(target.hitTestable(), findsOneWidget,
      reason: 'Return control must be reachable at the end of the area');
}

String? focusedButtonKey() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  Key? key;
  context.visitAncestorElements((e) {
    if (e.widget is ButtonStyleButton) {
      key = e.widget.key;
      return false;
    }
    return true;
  });
  return key?.toString();
}

Future<void> tabTo(WidgetTester t, Key target) async {
  for (var i = 0; i < 80; i++) {
    if (focusedButtonKey() == target.toString()) return;
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
  }
  fail('Keyboard focus never reached $target');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  if (!BuildFlags.parentIntelligencePilot) {
    testWidgets('journey entry is unavailable without the developer gate',
        (t) async {
      await t.pumpWidget(MaterialApp(
          home: ParentIntelligenceScreen(
              source: JourneySource(() => activeFor(_algebra)))));
      expect(find.text('Developer preview is unavailable.'), findsOneWidget);
      expect(find.byKey(const Key('parentSupportOpenGuide')), findsNothing);
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    });
    testWidgets('dev entry card renders nothing without the developer gate',
        (t) async {
      await t.pumpWidget(const MaterialApp(
          home: Scaffold(body: ParentIntelligenceDevEntry())));
      expect(find.byKey(const Key('parentIntelligenceDevEntry')), findsNothing);
    });
    return;
  }

  setUp(support.prepare);

  group('fixture contract', () {
    test('each mapped guide has a matching active fixture', () {
      for (final guide in mappedGuides) {
        final r = activeFor(guide);
        expect(r.state, ParentEvidenceState.active, reason: guide.id);
        expect(r.guideId, guide.id);
      }
    });
  });

  // MI-PARENT-08: geometry is browse-only (parent_guide_mapping_test.dart).
  for (final guide in mappedGuides) {
    testWidgets(
        '${guide.topicId}: evidence → guide → example → coaching → activity → return',
        (t) async {
      final p = await SharedPreferences.getInstance();
      final before = support.stored(p);
      await openAsAda(t, JourneySource(() => activeFor(guide)));
      final topic = find.byKey(const Key('parentSupportTopic'));
      await help.reveal(t, topic);
      expect(t.widget<Text>(topic).data,
          '${guide.title} · ${parentStageLabel(guide.stageId)}');
      expect(find.text(parentEvidenceStateMeaning(ParentEvidenceState.active)),
          findsOneWidget);
      await openRecommendedGuide(t);
      // The journey context is scrolled into view without manual scrolling.
      expect(find.byKey(const Key('parentJourneyContext')).hitTestable(),
          findsOneWidget);
      expect(t.widget<Text>(find.byKey(const Key('parentJourneyContext'))).data,
          'Guide opened from Ada synthetic’s recorded practice');
      expect(t.widget<Text>(find.byKey(const Key('parentHelpTitle'))).data,
          guide.title);
      expect(
          find.textContaining(
              'Proposed refresher audience: ${parentStageLabel(guide.stageId)}'),
          findsOneWidget);
      await help.reveal(t, find.text(guide.explanation));
      await expand(t, 'Worked Example');
      await help.reveal(t, find.text('Answer: ${guide.example.answer}'));
      await expand(t, 'Questions to Ask');
      await help.reveal(t, find.text(guide.coaching.last));
      await expand(t, 'Try It Together');
      await help.reveal(
          t, find.text('1. ${(guide.activity['steps'] as List).first}'));
      expect(t.takeException(), isNull);
      final back = find.byKey(const Key('parentJourneyReturn'));
      await revealEnd(t, back);
      expect(
          find.descendant(
              of: back,
              matching: find.text('Back to Ada synthetic’s progress')),
          findsOneWidget);
      await t.tap(back);
      await t.pumpAndSettle();
      await expectOverview(t);
      await help.reveal(t, find.byKey(const Key('parentSupportOpenGuide')));
      expect(support.stored(p), before);
    });
  }

  testWidgets(
      'system Back and AppBar Back return to the overview first; Close always leaves',
      (t) async {
    final source = JourneySource(() => activeFor(_algebra));
    await openAsAda(t, source);
    await openRecommendedGuide(t);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await expectOverview(t);
    expect(find.text('Selected learner: Ada synthetic'), findsOneWidget);
    await openRecommendedGuide(t);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await expectOverview(t);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Open developer workspace'), findsOneWidget);
    // Close leaves from inside a guide, without a second step.
    await t.tap(find.text('Open developer workspace'));
    await t.pumpAndSettle();
    await help.chooseLearner(t, 'Ada synthetic');
    await t.pumpAndSettle();
    await openRecommendedGuide(t);
    await t.tap(find.byTooltip('Close Parent Intelligence'));
    await t.pumpAndSettle();
    expect(find.text('Open developer workspace'), findsOneWidget);
  });

  testWidgets('every area has an explicit return path; repeated Back is safe',
      (t) async {
    await openAsAda(t, JourneySource(() => activeFor(_algebra)));
    for (final name in ['Coach My Child', 'Maths at Home', 'Maths Help']) {
      await help.area(t, name);
      await t.pumpAndSettle();
      final back = find.byKey(const Key('parentJourneyReturn'));
      await revealEnd(t, back);
      await t.tap(back);
      await t.pumpAndSettle();
      await expectOverview(t);
    }
    // Two Backs inside one frame from an area land on the overview (the
    // first has not rebuilt yet, so the second is absorbed too); nothing is
    // left half-open and a later Back leaves normally.
    await help.area(t, 'Maths Help');
    await t.binding.handlePopRoute();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await expectOverview(t);
    expect(t.takeException(), isNull);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Open developer workspace'), findsOneWidget);
  });

  testWidgets('manual browsing shows no journey context and stays labelled',
      (t) async {
    await openAsAda(t, JourneySource(() => activeFor(_algebra)));
    await help.area(t, 'Maths Help');
    await help.chooseTopic(t, 'Fractions');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('parentJourneyContext')), findsNothing);
    expect(find.textContaining('Browsing a guide does not say your child'),
        findsOneWidget);
    // Choosing another topic after arriving from evidence is browsing too.
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await openRecommendedGuide(t);
    expect(find.byKey(const Key('parentJourneyContext')), findsOneWidget);
    await help.chooseTopic(t, 'Percentages');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('parentJourneyContext')), findsNothing);
  });

  testWidgets('optional refresher link is labelled as browsing, not need',
      (t) async {
    await openAsAda(
        t,
        JourneySource(() => fixtures.recommend(), topicStages: const {
          'ratio_proportion': ['KS3']
        }));
    final link = find.byKey(const ValueKey('parentHelpLink:ratio_proportion'));
    await help.reveal(t, link);
    expect(
        find.descendant(
            of: link,
            matching: find.text(
                'Optional refresher: Ratio and proportion (Key Stage 3 (KS3))')),
        findsOneWidget);
    await t.tap(link);
    await t.pumpAndSettle();
    expect(t.widget<Text>(find.byKey(const Key('parentJourneyContext'))).data,
        'Optional refresher from Ada synthetic’s recorded lesson topics');
    expect(find.textContaining('does not mean Ada synthetic needs help'),
        findsOneWidget);
    await t.tap(find.byKey(const Key('parentJourneyReturnTop')));
    await t.pumpAndSettle();
    await expectOverview(t);
  });

  testWidgets('switching learner mid-guide clears the journey and guide',
      (t) async {
    final source = JourneySource(() => activeFor(_algebra));
    await openAsAda(t, source);
    await openRecommendedGuide(t);
    await help.chooseLearner(t, 'Ben synthetic');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('parentJourneyContext')), findsNothing);
    expect(find.byKey(const Key('parentHelpTitle')), findsNothing);
    expect(find.text('Selected learner: Ben synthetic'), findsOneWidget);
    final meaning = find.byKey(const Key('parentSupportStateMeaning'));
    await help.reveal(t, meaning);
    expect(t.widget<Text>(meaning).data,
        parentEvidenceStateMeaning(ParentEvidenceState.missing));
    expect(find.byKey(const Key('parentSupportOpenGuide')), findsNothing);
    await help.chooseLearner(t, 'Unverified family');
    await t.pumpAndSettle();
    await help.reveal(t, meaning);
    expect(t.widget<Text>(meaning).data,
        parentEvidenceStateMeaning(ParentEvidenceState.unavailable));
    expect(find.byKey(const Key('parentSupportOpenGuide')), findsNothing);
  });

  final noGuideCases = <(
    String,
    ParentSupportRecommendation Function(),
    ParentEvidenceState,
    String?
  )>[
    (
      'stale',
      () => fixtures.recommend(cp: fixtures.checkpoint(age: 31)),
      ParentEvidenceState.stale,
      'Recorded topic: Algebra · Key Stage 3 (KS3)'
    ),
    (
      'corrupt',
      () => fixtures.recommend(rawCheckpoint: '{broken'),
      ParentEvidenceState.unavailable,
      null
    ),
    (
      'unsupported',
      () => fixtures.recommend(
          cp: fixtures.checkpoint(topic: 'probability'),
          content: fixtures.pack(topic: 'probability')),
      ParentEvidenceState.unsupported,
      'Recorded topic: Probability · Key Stage 3 (KS3)'
    ),
    (
      'ambiguous',
      () => fixtures.recommend(records: [
            fixtures.completion(session: 'done-1'),
            fixtures.completion(
                lesson: 'lc1_ks3_ratio_foundations', session: 'done-2'),
          ]),
      ParentEvidenceState.ambiguous,
      null
    ),
  ];
  for (final c in noGuideCases) {
    testWidgets('${c.$1} evidence: plain state, no guide, no dead end',
        (t) async {
      expect(c.$2().state, c.$3, reason: 'fixture must produce ${c.$3}');
      final p = await SharedPreferences.getInstance();
      final before = support.stored(p);
      await openAsAda(t, JourneySource(c.$2));
      final meaning = find.byKey(const Key('parentSupportStateMeaning'));
      await help.reveal(t, meaning);
      expect(t.widget<Text>(meaning).data, parentEvidenceStateMeaning(c.$3));
      expect(find.text('No personalised guide selected.'), findsOneWidget);
      final recorded = find.byKey(const Key('parentSupportRecordedTopic'));
      if (c.$4 == null) {
        expect(recorded, findsNothing);
      } else {
        expect(t.widget<Text>(recorded).data, c.$4);
      }
      expect(find.byKey(const Key('parentSupportOpenGuide')), findsNothing);
      expect(find.textContaining('You can browse Maths Help manually'),
          findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Open developer workspace'), findsOneWidget);
      expect(support.stored(p), before);
    });
  }

  testWidgets(
      'real persisted evidence: full journey reads only and never shows legacy history',
      (t) async {
    await t.runAsync(support.realCheckpoint);
    final p = await SharedPreferences.getInstance();
    final before = support.stored(p);
    final checkpointKey = before.keys
        .singleWhere((k) => k.startsWith('continue_learning_checkpoint'));
    final source = support.WidgetLocalSource(t);
    await host.open(t, source: source);
    await help.chooseLearner(t, 'Ada synthetic');
    await source.pending;
    await t.pumpAndSettle();
    expect(find.textContaining('legacy unowned'), findsNothing);
    final unfinished =
        find.textContaining('Unfinished practice checkpoint: 1 of 2');
    await help.reveal(t, unfinished);
    await openRecommendedGuide(t);
    expect(t.widget<Text>(find.byKey(const Key('parentHelpTitle'))).data,
        _algebra.title);
    await expand(t, 'Worked Example');
    await expand(t, 'Try It Together');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await expectOverview(t);
    await help.reveal(t, find.text('Refresh selected learner'));
    await t.tap(find.text('Refresh selected learner'));
    await source.pending;
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Close Parent Intelligence'));
    await t.pumpAndSettle();
    final after = support.stored(p);
    expect(after, before);
    final saved = jsonDecode(after[checkpointKey]! as String) as Map;
    expect(saved['resumeCount'], 4);
    expect(saved['currentStep'], 1);
    expect(
        after['practice_session_history'], 'legacy unowned must not be used');
    expect(after['cheat_sheet_history'], 'legacy unowned must not be used');
  });

  for (final v in [
    ('phone', const Size(412, 915), 1.0),
    ('phone 200%', const Size(412, 915), 2.0),
    ('small 200%', const Size(320, 640), 2.0),
    ('landscape 200%', const Size(915, 412), 2.0),
    ('tablet portrait 200%', const Size(800, 1333), 2.0),
    ('tablet landscape', const Size(1333, 800), 1.0),
    ('tablet landscape 200%', const Size(1333, 800), 2.0),
  ]) {
    testWidgets('journey layout ${v.$1} ${v.$2.width}x${v.$2.height}',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = v.$2;
      addTearDown(t.view.reset);
      await openAsAda(t, JourneySource(() => activeFor(_algebra)),
          scale: v.$3, mode: ThemeMode.dark);
      final card = find.byType(ParentSupportView);
      await help.reveal(t, card);
      expect(t.getSize(card).width, lessThanOrEqualTo(840));
      await openRecommendedGuide(t);
      expect(find.byKey(const Key('parentJourneyContext')), findsOneWidget);
      await help.reveal(t, find.byKey(const Key('parentJourneyReturnTop')));
      await expand(t, 'Worked Example');
      await help.reveal(t, find.text('Answer: ${_algebra.example.answer}'));
      expect(t.takeException(), isNull);
      final back = find.byKey(const Key('parentJourneyReturn'));
      await revealEnd(t, back);
      await t.tap(back);
      await t.pumpAndSettle();
      await expectOverview(t);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('keyboard: Tab and Enter open the guide and return', (t) async {
    await openAsAda(t, JourneySource(() => activeFor(_algebra)));
    await tabTo(t, const Key('parentSupportOpenGuide'));
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('parentHelpTitle')), findsOneWidget);
    await tabTo(t, const Key('parentJourneyReturnTop'));
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    await expectOverview(t);
  });

  testWidgets('screen reader: current area, headings and return labels',
      (t) async {
    final handle = t.ensureSemantics();
    await openAsAda(t, JourneySource(() => activeFor(_algebra)));
    expect(t.getSemantics(find.byKey(const ValueKey('parentSection:0'))),
        isSemantics(isSelected: true, isButton: true));
    expect(t.getSemantics(find.byKey(const ValueKey('parentSection:3'))),
        isSemantics(isSelected: false, isButton: true));
    await help.reveal(
        t, find.byKey(const Key('parentRecordedProgressHeading')));
    expect(
        t.getSemantics(find.byKey(const Key('parentRecordedProgressHeading'))),
        isSemantics(isHeader: true));
    await openRecommendedGuide(t);
    expect(t.getSemantics(find.byKey(const Key('parentJourneyContext'))),
        isSemantics(isHeader: true));
    await help.reveal(t, find.byKey(const ValueKey('parentSection:3')));
    expect(t.getSemantics(find.byKey(const ValueKey('parentSection:3'))),
        isSemantics(isSelected: true, isButton: true));
    expect(t.getSemantics(find.byKey(const Key('parentJourneyContext'))),
        isSemantics(isHeader: true));
    expect(find.bySemanticsLabel('Back to Ada synthetic’s progress'),
        findsWidgets);
    handle.dispose();
  });
}
