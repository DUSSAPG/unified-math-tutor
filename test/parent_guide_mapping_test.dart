// MI-PARENT-08: educational mapping and content corrections for the five
// MI-PARENT-05 parent guides (findings ED-07-1..ED-07-4).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/core/config/build_flags.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_guide_mapping.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_maths_help.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_maths_help_catalog.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_support.dart';
import 'parent_journey_test.dart' as journey;
import 'parent_maths_help_screen_test.dart' as help;
import 'parent_support_screen_test.dart' as support;
import 'parent_support_test.dart' as fixtures;

ParentMathsHelp guide(String topic) =>
    parentMathsHelp.singleWhere((g) => g.topicId == topic);

/// Current bundled content, read from the asset files themselves.
class RealContent {
  RealContent._(this.index, this.versions, this.packs);
  final List<Map<String, dynamic>> index;
  final Map<String, int> versions;
  final Map<String, List<Map<String, dynamic>>> packs;

  static RealContent? _cached;
  static RealContent load() => _cached ??= () {
        final index = List<Map<String, dynamic>>.from(jsonDecode(
                File('assets/lessons/index.json').readAsStringSync())['lessons']
            as List);
        final versions = <String, int>{
          for (final e in index)
            e['lessonId'] as String: (jsonDecode(
                File((e['textAssets'] as Map)['en-GB'] as String)
                    .readAsStringSync()) as Map)['contentVersion'] as int
        };
        final registry =
            jsonDecode(File('assets/pack_registry.json').readAsStringSync())
                as Map;
        final packs = <String, List<Map<String, dynamic>>>{};
        for (final p in registry['packs'] as List) {
          final id = (p['id'] as String).toUpperCase();
          if (!const {'KS2', 'KS3'}.contains(id)) continue;
          packs[id] = [
            for (final line in File('assets/packs/en-GB/${p['filename']}')
                .readAsLinesSync())
              if (line.trim().isNotEmpty)
                jsonDecode(line) as Map<String, dynamic>
          ];
        }
        return RealContent._(index, versions, packs);
      }();

  Map<String, String> get lessonTopics =>
      {for (final e in index) e['lessonId'] as String: e['topicId'] as String};
  Map<String, String> get lessonStages =>
      {for (final e in index) e['lessonId'] as String: e['stage'] as String};

  List<String> idsFor(String stage, String topic, String subtopic) =>
      packs[stage]!
          .where((r) => r['topicId'] == topic && r['subtopicId'] == subtopic)
          .take(2)
          .map((r) => r['id'] as String)
          .toList();
}

ParentSupportRecommendation recommendReal(
    {Map<String, dynamic>? cp,
    List<Map<String, dynamic>> records = const [],
    String stage = 'KS3'}) {
  final real = RealContent.load();
  return recommendParentSupport(
      learnerId: 'synthetic-a',
      nowUtc: fixtures.now,
      checkpoint: cp == null ? null : jsonEncode(cp),
      records: records.map(jsonEncode).toList(),
      packRecords: real.packs[stage],
      lessonTopics: real.lessonTopics,
      lessonStages: real.lessonStages,
      lessonVersions: real.versions);
}

Map<String, dynamic> realCheckpoint(
    String stage, String topic, String subtopic) {
  final ids = RealContent.load().idsFor(stage, topic, subtopic);
  expect(ids, hasLength(2), reason: '$stage $topic $subtopic in current pack');
  final cp = fixtures.checkpoint(stage: stage, topic: topic);
  (cp['restorationPayload'] as Map)['questionIds'] = ids;
  return cp;
}

Map<String, dynamic> realCompletion(String lesson) =>
    fixtures.completion(lesson: lesson)
      ..['contentVersion'] = RealContent.load().versions[lesson];

/// Long guides at 320 px / 200% with two sections open exceed the shared
/// helper's drag budget; scroll by ordinary drags with a larger budget.
Future<void> revealFar(WidgetTester t, Finder target) async {
  final list = find.byType(ListView).first;
  t.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(0);
  await t.pump();
  for (var i = 0; i < 400; i++) {
    if (target.hitTestable().evaluate().isNotEmpty) return;
    await t.drag(list, const Offset(0, -120));
    await t.pump(const Duration(milliseconds: 20));
  }
  expect(target.hitTestable(), findsOneWidget,
      reason: 'Reachable by ordinary scrolling');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('mapping contract (gate-independent)', () {
    test('every guide is exactly one of mapped or browse-only; review pending',
        () {
      expect(parentGuideMappingSchema, 'mi-parent-guide-mapping/v1');
      expect(parentGuideMappingReview, 'pending');
      final mapped = parentGuideMappings.map((m) => m.guideId).toSet();
      final browse = parentBrowseOnlyGuides.map((b) => b.guideId).toSet();
      expect(mapped.intersection(browse), isEmpty);
      expect(mapped.union(browse), parentMathsHelp.map((g) => g.id).toSet());
      expect(mapped, hasLength(parentGuideMappings.length));
      for (final m in parentGuideMappings) {
        final g = parentMathsHelp.singleWhere((g) => g.id == m.guideId);
        expect((m.topicId, m.stageId), (g.topicId, g.stageId),
            reason: m.guideId);
        expect(m.practiceSubtopics.intersection(m.excludedPracticeSubtopics),
            isEmpty);
        expect(m.lessonIds.intersection(m.excludedLessonIds), isEmpty);
        expect(m.curriculumBasis, isNotEmpty);
      }
      for (final g in parentMathsHelp) {
        // Mapping is not approval: every guide stays pending review.
        expect(g.toJson()['educatorReview'], 'pending');
        expect(g.toJson()['stageReview'], 'pending');
      }
    });

    test('guard: every current lesson on a guide topic is an explicit decision',
        () {
      final real = RealContent.load();
      final topics = parentMathsHelp.map((g) => g.topicId).toSet();
      for (final lesson in real.index) {
        final id = lesson['lessonId'] as String;
        if (!topics.contains(lesson['topicId'])) continue;
        final decided = parentGuideMappings.any((m) =>
                m.lessonIds.contains(id) || m.excludedLessonIds.contains(id)) ||
            parentBrowseOnlyGuides.any((b) => b.excludedLessonIds.contains(id));
        expect(decided, isTrue,
            reason: 'New lesson $id must be mapped or excluded after review');
      }
      for (final m in parentGuideMappings) {
        for (final id in m.lessonIds) {
          expect(real.lessonTopics[id], m.topicId, reason: id);
          expect(real.lessonStages[id], m.stageId, reason: id);
        }
      }
    });

    test('guard: every current pack subtopic under a mapping is a decision',
        () {
      final real = RealContent.load();
      for (final m in parentGuideMappings) {
        final present = {
          for (final r in real.packs[m.stageId]!)
            if (r['topicId'] == m.topicId) r['subtopicId']
        };
        expect(present, isNotEmpty, reason: m.guideId);
        expect(
            present.difference(
                {...m.practiceSubtopics, ...m.excludedPracticeSubtopics}),
            isEmpty,
            reason: '${m.guideId}: new subtopic needs a reviewed decision');
        expect(m.practiceSubtopics.difference(present), isEmpty,
            reason: '${m.guideId}: mapped subtopic must exist in current pack');
      }
    });

    test('ED-07-1: algebra activity materials match the equation it models',
        () {
      final g = guide('algebra');
      final v = g.example.toJson()['values'] as Map;
      final a = v['a'] as int, b = v['b'] as int, c = v['c'] as int;
      final claims = g.example.toJson()['claims'] as Map;
      expect((a, b, c), (3, 4, 19));
      expect(c - b, claims['remaining']);
      expect((c - b) ~/ a, claims['answer']);
      expect(a * (claims['answer'] as int) + b, c);
      final materials = (g.activity['materials'] as List).join(' ');
      final steps = (g.activity['steps'] as List).join(' ');
      expect(materials, contains('Three identical drawn bags'));
      expect(materials, contains('${b + c} counters'));
      expect(materials, contains('$b for the left side'));
      expect(materials, contains('$c for the right side'));
      expect(steps, contains('$b counters to show 3x + $b'));
      expect(steps, contains('put $c counters'));
      expect(steps, contains('Remove $b counters from each side'));
      expect(steps, contains('${c - b} counters'));
      expect(steps, contains('3 × (counters in one bag) + $b should equal $c'));
      expect(g.activity['boundary'], contains('No score, completion'));
    });

    test('ED-07-2: algebra notation and method wording is explicit', () {
      final g = guide('algebra');
      final how = g.howToExplain.join(' ');
      expect(how, isNot(contains('two-digit number 3x')));
      expect(how, isNot(contains('outside addition')));
      expect(how, contains('3x means 3 × x'));
      // The stated value must agree with the notation: 3 × 5 = 15, not 35.
      expect(how, contains('If x = 5, then 3x = 15'));
      expect(3 * 5, 15);
      expect(how, contains('not the two-digit number 35'));
      expect(how, contains('subtract 4 from both sides'));
      expect(how, contains('divide both sides by 3'));
      expect(how, contains('Check the result in the original equation'));
    });

    test('ED-07-3: geometry audience is KS2 and it is browse-only', () {
      final g = guide('geometry_measures');
      expect(g.stageId, 'KS2');
      expect(ParentMathsHelp.proposedStages['geometry_measures'], 'KS2');
      expect(parentGuideMappingFor(g.id), isNull);
      final browse =
          parentBrowseOnlyGuides.singleWhere((b) => b.guideId == g.id);
      expect(browse.excludedLessonIds, {'lc4_ks3_coordinates_translation'});
      expect(browse.curriculumBasis.join(' '), contains('Year 4 Measurement'));
      // Mathematics unchanged and still flagged for broader review.
      expect(g.example.claims['area'], 24);
      expect(g.example.claims['perimeter'], 20);
      expect(g.requiresMathematicalReview, isTrue);
    });

    test('ED-07-4: ratio mapping is limited to the evidenced lesson/subtopic',
        () {
      final m = parentGuideMappingFor(guide('ratio_proportion').id)!;
      expect(m.stageId, 'KS3');
      expect(m.lessonIds, {'lc1_ks3_ratio_foundations'});
      expect(m.practiceSubtopics, {'ratio_proportion'});
      expect(m.curriculumBasis.join(' '),
          allOf(contains('simplest form'), contains('part:part')));
      final lesson = jsonDecode(
          File('assets/lessons/lc1_ks3_ratio_foundations.en-GB.json')
              .readAsStringSync())['objectives'] as Map;
      expect(
          lesson.keys,
          containsAll(
              ['ks3_ratio.notation', 'ks3_ratio.simplify', 'ks3_ratio.share']));
      // Every current KS3 ratio practice item is a ratio-sharing item, like
      // the guide's worked example.
      final items = RealContent.load()
          .packs['KS3']!
          .where((r) => r['topicId'] == 'ratio_proportion');
      expect(items, isNotEmpty);
      expect(
          items.every((r) => (r['stem'] as String).contains('ratio')), isTrue);
      expect(items.any((r) => (r['stem'] as String).contains('%')), isFalse);
      // KS2 or KS4 ratio evidence never transfers to this KS3 guide.
      final ks4 = fixtures.recommend(
          cp: fixtures.checkpoint(stage: 'KS4', topic: 'ratio_proportion'),
          content: fixtures.pack(stage: 'KS4', topic: 'ratio_proportion'));
      expect(ks4.guideId, isNull);
      final ks2 = fixtures.recommend(
          cp: fixtures.checkpoint(stage: 'KS2', topic: 'ratio_proportion'),
          content: fixtures.pack(stage: 'KS2', topic: 'ratio_proportion'));
      expect(ks2.guideId, isNull);
    });
  });

  group('real current content through the matcher', () {
    if (!BuildFlags.parentIntelligencePilot) return;
    final active = <(String, String, String, String?)>[
      ('KS2', 'fractions', 'fractions_of_amount', 'MI.PARENT05.FRACTIONS.V1'),
      ('KS2', 'percentages', 'percentages', 'MI.PARENT05.PERCENTAGES.V1'),
      (
        'KS3',
        'ratio_proportion',
        'ratio_proportion',
        'MI.PARENT05.RATIO_PROPORTION.V1'
      ),
      ('KS3', 'algebra', 'linear_equations_basic', 'MI.PARENT05.ALGEBRA.V1'),
      ('KS3', 'algebra', 'sequences_linear', null),
      ('KS3', 'algebra', 'algebra_simplify_substitute', null),
    ];
    for (final c in active) {
      test('unfinished ${c.$1} ${c.$2}/${c.$3} → ${c.$4 ?? 'no guide'}', () {
        final r =
            recommendReal(cp: realCheckpoint(c.$1, c.$2, c.$3), stage: c.$1);
        if (c.$4 == null) {
          expect(r.state, ParentEvidenceState.unsupported);
          expect(r.guideId, isNull);
          expect(r.explanation, contains('does not teach'));
          expect(r.topicId, c.$2, reason: 'recorded topic still shown');
        } else {
          expect(r.state, ParentEvidenceState.active);
          expect(r.guideId, c.$4);
        }
      });
    }
    test('mixed linear-equation and sequence questions get no guide', () {
      final real = RealContent.load();
      final cp = fixtures.checkpoint();
      (cp['restorationPayload'] as Map)['questionIds'] = [
        real.idsFor('KS3', 'algebra', 'linear_equations_basic').first,
        real.idsFor('KS3', 'algebra', 'sequences_linear').first,
      ];
      final r = recommendReal(cp: cp);
      expect(r.state, ParentEvidenceState.unsupported);
      expect(r.guideId, isNull);
    });
    for (final c in [
      ('lc1_ks3_ratio_foundations', 'MI.PARENT05.RATIO_PROPORTION.V1'),
      ('lc3_ks3_linear_equations', 'MI.PARENT05.ALGEBRA.V1'),
      ('lc4_ks3_coordinates_translation', null),
    ]) {
      test('completed ${c.$1} → ${c.$2 ?? 'no guide'}', () {
        final r = recommendReal(records: [realCompletion(c.$1)]);
        if (c.$2 == null) {
          expect(r.state, ParentEvidenceState.unsupported);
          expect(r.guideId, isNull);
          expect(r.topicId, 'geometry_measures');
          expect(r.stageId, 'KS3');
        } else {
          expect(r.state, ParentEvidenceState.completed);
          expect(r.guideId, c.$2);
        }
      });
    }
    test('fixture lesson IDs outside the mapping never select a guide', () {
      final r = recommendParentSupport(
          learnerId: 'synthetic-a',
          nowUtc: fixtures.now,
          checkpoint: null,
          records: [jsonEncode(fixtures.completion(lesson: 'lesson-algebra'))],
          lessonTopics: const {'lesson-algebra': 'algebra'},
          lessonStages: const {'lesson-algebra': 'KS3'},
          lessonVersions: const {'lesson-algebra': 1});
      expect(r.state, ParentEvidenceState.unsupported);
      expect(r.guideId, isNull);
    });
  });

  group('workspace', () {
    if (!BuildFlags.parentIntelligencePilot) return;
    setUp(support.prepare);

    testWidgets(
        'coordinates lesson evidence: recorded topic shown, no geometry guide or link',
        (t) async {
      final p = await SharedPreferences.getInstance();
      final before = support.stored(p);
      await journey.openAsAda(
          t,
          journey.JourneySource(
              () => recommendReal(
                  records: [realCompletion('lc4_ks3_coordinates_translation')]),
              topicStages: const {
                'geometry_measures': ['KS2', 'KS3'],
                'algebra': ['KS3'],
              }));
      final recorded = find.byKey(const Key('parentSupportRecordedTopic'));
      await help.reveal(t, recorded);
      expect(t.widget<Text>(recorded).data,
          'Recorded topic: Geometry and measures · Key Stage 3 (KS3)');
      expect(find.byKey(const Key('parentSupportOpenGuide')), findsNothing);
      expect(find.byKey(const ValueKey('parentHelpLink:geometry_measures')),
          findsNothing);
      await help.reveal(
          t, find.byKey(const ValueKey('parentHelpLink:algebra')));
      expect(
          find.byKey(const ValueKey('parentHelpLink:algebra')), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Open developer workspace'), findsOneWidget);
      expect(support.stored(p), before);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets(
          'geometry guide is browsable at KS2 with corrected labels ($scale×)',
          (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(412, 915);
        addTearDown(t.view.reset);
        await journey.openAsAda(
            t, journey.JourneySource(() => fixtures.recommend()),
            scale: scale);
        await help.area(t, 'Maths Help');
        await help.chooseTopic(t, 'Geometry and measurement');
        await t.pumpAndSettle();
        expect(find.byKey(const Key('parentJourneyContext')), findsNothing);
        expect(
            find.textContaining(
                'Proposed refresher audience: Key Stage 2 (KS2)'),
            findsOneWidget);
        await journey.expand(t, 'Worked Example');
        await help.reveal(t,
            find.text('Answer: ${guide('geometry_measures').example.answer}'));
        expect(t.takeException(), isNull);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        await journey.expectOverview(t);
      });
    }

    for (final scale in [1.0, 2.0]) {
      testWidgets('corrected algebra activity renders in the journey ($scale×)',
          (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(320, 640);
        addTearDown(t.view.reset);
        final algebra = guide('algebra');
        await journey.openAsAda(
            t, journey.JourneySource(() => journey.activeFor(algebra)),
            scale: scale, mode: ThemeMode.dark);
        await journey.openRecommendedGuide(t);
        await journey.expand(t, 'How to Explain It');
        await revealFar(t, find.text('2. ${algebra.howToExplain[1]}'));
        await journey.expand(t, 'Try It Together');
        await revealFar(
            t,
            find.text(
                'Materials: ${(algebra.activity['materials'] as List).join('; ')}.'));
        await revealFar(
            t, find.text('2. ${(algebra.activity['steps'] as List)[1]}'));
        expect(t.takeException(), isNull);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        await journey.expectOverview(t);
      });
    }
  });
}
