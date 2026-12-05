import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/reasoning_structure.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/models/interactive_lab_id.dart';
import 'package:unified_math_tutor/services/topic_capability_resolver.dart';

import 'support/lesson_fixture.dart' show readJson;

/// LC-3.1 KS3 Algebra lesson foundation: identifiers, curriculum mapping,
/// governance, worked-example arithmetic (recomputed from each example's
/// check data), notation and screen-reader rules, the Algebra Balance
/// relationship and the availability configuration. Pure file reads: the
/// widget journey is in lesson_lc31_algebra_journey_test.dart.
const algebraLessonId = 'lc3_ks3_linear_equations';
const minus = '−';

Map<String, dynamic> structureJson() =>
    readJson('assets/lessons/$algebraLessonId.json');
Map<String, dynamic> textJson() =>
    readJson('assets/lessons/$algebraLessonId.en-GB.json');
Lesson bindAlgebra() => Lesson.bind(structureJson(), textJson());

/// An integer as the lesson writes it: U+2212 for negatives.
String fmt(int n) => n < 0 ? '$minus${-n}' : '$n';

/// `ax + b = c` as the lesson writes it.
String equation(int a, int b, int c) {
  final ax = a == 1 ? 'x' : '${a}x';
  final sign = b < 0 ? minus : '+';
  return '$ax $sign ${b.abs()} = ${fmt(c)}';
}

/// Every string a learner sees (not the screen-reader forms).
List<String> visibleText(Lesson l) => [
      l.title,
      l.summary,
      for (final o in l.objectives) o.text,
      for (final p in l.prerequisites) p.text,
      for (final s in l.sections) ...[s.heading, ...s.paragraphs, s.keyPoint],
      for (final e in l.workedExamples) ...[
        e.title,
        e.problem,
        e.answer,
        for (final s in e.steps) ...[s.explanation, s.working],
      ],
      for (final link in l.studioLinks) link.text,
    ];

List<String> spokenText(Lesson l) => [
      for (final e in l.workedExamples) ...[
        if (e.problemSpoken case final s?) s,
        if (e.answerSpoken case final s?) s,
        for (final step in e.steps)
          if (step.workingSpoken case final s?) s,
      ],
    ];

void main() {
  late Lesson lesson;
  setUpAll(() => lesson = bindAlgebra());

  group('identifiers and curriculum', () {
    test('lesson, topic and objective ids are the proposed ones', () {
      expect(lesson.lessonId, algebraLessonId);
      expect(lesson.topicId, 'algebra');
      expect(lesson.stage, 'KS3');
      expect(lesson.contentVersion, 1);
      expect(lesson.schemaVersion, Lesson.supportedSchemaVersion);
      expect([
        for (final o in lesson.objectives) o.id
      ], [
        'ks3_algebra.equality',
        'ks3_algebra.inverse_operations',
        'ks3_algebra.one_step',
        'ks3_algebra.two_step',
        'ks3_algebra.substitute_verify',
      ]);
      expect([
        for (final s in lesson.sections) s.id
      ], [
        'notation',
        'equality',
        'inverse',
        'one_step',
        'two_step',
        'substitute_verify',
      ]);
      expect([
        for (final e in lesson.workedExamples) e.id
      ], [
        'we1_relational_equality',
        'we2_undo_two_operations',
        'we3_one_step_negative',
        'we4_two_step',
        'we5_verify_and_correct',
      ]);
    });

    test('curriculum ids are app-internal and coverage is partial', () {
      expect(lesson.curriculumMapping, 'england_national_curriculum');
      expect(lesson.curriculumObjectiveIdAuthority, 'app_internal');
      expect(lesson.curriculumObjectiveIds, {
        'eng_nc.ks3.algebra.equation_vocabulary_and_equality',
        'eng_nc.ks3.algebra.solve_linear_equations_one_variable',
        'eng_nc.ks3.algebra.substitute_into_expressions',
      });
      for (final id in lesson.curriculumObjectiveIds) {
        expect(id, startsWith('eng_nc.ks3.algebra.'),
            reason: 'never a DfE identifier');
        expect(lesson.curriculumCoverage[id], LessonCurriculumCoverage.partial,
            reason: id);
      }
    });

    test('inverse operations is a supporting idea; the rest are assessed', () {
      for (final o in lesson.objectives) {
        expect(
            o.role,
            o.id == 'ks3_algebra.inverse_operations'
                ? LessonObjectiveRole.supporting
                : LessonObjectiveRole.assessed,
            reason: o.id);
      }
    });

    test('prerequisites name existing topics', () {
      expect({for (final p in lesson.prerequisites) p.topicId},
          {'number_place_value', 'algebra'});
    });
  });

  group('governance', () {
    test('everything is pending educational review and original', () {
      expect(lesson.reviewStatus, LessonReviewStatus.pendingEducationalReview);
      expect(structureJson()['reviewStatus'], 'pending_educational_review');
      expect(lesson.provenance.authorship, 'original');
      expect(lesson.provenance.sources, isEmpty);
      expect(lesson.locale, 'en-GB');
    });

    test('no questions: no bank practice, no pack, no assessment', () {
      expect(lesson.practice, isNull);
      expect(lesson.assessment, isNull);
      expect(lesson.hasQuestions, isFalse);
      expect(lesson.practiceSessions, isEmpty);
      for (final o in lesson.objectives) {
        expect(lesson.objectiveHasPractice(o.id), isFalse, reason: o.id);
      }
      final entry = (readJson('assets/lessons/index.json')['lessons'] as List)
          .cast<Map<String, dynamic>>()
          .singleWhere((e) => e['lessonId'] == algebraLessonId);
      expect(entry.containsKey('assessment'), isFalse);
      expect(entry['topicId'], 'algebra');
      expect(entry['stage'], 'KS3');
      expect(entry['textAssets'], {
        'en-GB': 'assets/lessons/$algebraLessonId.en-GB.json',
      });
      final text = textJson();
      expect(text.containsKey('practiceExplanations'), isFalse);
      expect(text.containsKey('practiceEvidenceScope'), isFalse);
    });

    test('the lesson never references the existing KS3 question bank', () {
      final raw = '${structureJson()}${textJson()}';
      for (final banned in ['sourcePackId', 'sourceQuestionId', 'ks3_pack']) {
        expect(raw.contains(banned), isFalse, reason: banned);
      }
    });

    test('content identity scopes are lesson and worked examples only', () {
      final id = LessonContentIdentity.fromAssets(
        lessonId: algebraLessonId,
        lessonStructure: structureJson(),
        lessonText: textJson(),
        textLocales: {'en-GB'},
      );
      expect(id.requiredScopes, {'lesson', 'worked_examples'});
      expect(id.packId, isNull);
      // Same canonical hash as scripts/lesson_release_gate.py (recorded in
      // docs/content/LC31_KS3_ALGEBRA_FOUNDATION.md). Any content edit
      // changes it, so an approval can only ever match reviewed content.
      expect(id.contentHash,
          'c0fe3373ec6bab2b14b6cdc8c79f645540e9f6ccbdc563b1014fd154a1e49f6b');
    });
  });

  group('availability configuration', () {
    final config = readJson('assets/config/lesson_availability.json');
    Map<String, dynamic> env(String name) =>
        (config['environments'] as Map<String, dynamic>)[name]
            as Map<String, dynamic>;

    test('development and UAT enable Algebra explicitly', () {
      for (final name in ['development', 'uat']) {
        expect(env(name)['enabledLessons'], contains(algebraLessonId),
            reason: name);
        expect(env(name)['allowPendingReview'], isTrue, reason: name);
      }
    });

    test('production enables nothing and allows no pending review', () {
      expect(env('production')['enabledLessons'], isEmpty);
      expect(env('production')['allowPendingReview'], isFalse);
      final parsed = LessonAvailabilityConfig.parse(
          '{"schema":"lesson-availability/v1","environments":'
          '${jsonEncode(config['environments'])}}',
          LessonBuildEnvironment.production);
      expect(parsed.isValid, isTrue);
      expect(parsed.enabledLessons, isEmpty);
    });

    test('no approval record exists (none fabricated)', () {
      final approvals = readJson('assets/lessons/approvals.json');
      expect(approvals['records'], isEmpty);
    });
  });

  group('worked examples: arithmetic recomputed from check data', () {
    WorkedExample example(String id) =>
        lesson.workedExamples.singleWhere((e) => e.id == id);
    String allText(WorkedExample e) => [
          e.problem,
          e.answer,
          for (final s in e.steps) ...[s.explanation, s.working],
        ].join('\n');

    test('WE1 relational equality', () {
      final e = example('we1_relational_equality');
      final c = e.check;
      final right = (c['right'] as List).cast<int>();
      final total = right.reduce((a, b) => a + b);
      expect(total, c['rightTotal']);
      expect((c['leftKnown'] as int) + (c['result'] as int), total);
      final traps = (c['traps'] as List).cast<int>();
      expect(traps, [(c['leftKnown'] as int) + right.first, total]);
      for (final trap in traps) {
        expect(trap, isNot(c['result']));
        expect(allText(e), contains('$trap'));
      }
      expect(e.problem, contains('${c['leftKnown']} + □ = 12 + 9'));
      expect(e.answer, contains('${c['result']}'));
    });

    test('WE2 undoing two operations', () {
      final e = example('we2_undo_two_operations');
      final c = e.check;
      var value = c['result'] as int;
      final ops = (c['operations'] as List).cast<List>();
      final steps = <int>[];
      for (final op in ops) {
        final n = op[1] as int;
        value = switch (op[0] as String) {
          'multiply' => value * n,
          'subtract' => value - n,
          'add' => value + n,
          _ => throw StateError('op ${op[0]}'),
        };
        steps.add(value);
      }
      expect(value, c['output']);
      expect(steps.first, c['intermediate']);
      // Undo in reverse order: + 3, then ÷ 4.
      expect(((c['output'] as int) + 3) ~/ 4, c['result']);
      expect(((c['output'] as int) + 3) % 4, 0);
      expect(allText(e), contains('25 + 3 = 28'));
      expect(allText(e), contains('28 ÷ 4 = 7'));
      expect(e.answer, contains('${c['result']}'));
    });

    for (final id in ['we3_one_step_negative', 'we4_two_step']) {
      test('$id: a × result + b = c', () {
        final e = example(id);
        final c = e.check;
        final a = c['a'] as int, b = c['b'] as int, cc = c['c'] as int;
        final x = c['result'] as int;
        expect(c['kind'], 'linear_equation');
        expect(a * x + b, cc);
        if (c['intermediate'] != null) expect(a * x, c['intermediate']);
        expect(e.problem, contains(equation(a, b, cc)));
        expect(e.answer, 'x = ${fmt(x)}');
        expect(e.steps.last.working, contains(fmt(cc)),
            reason: 'the final step is the check');
      });
    }

    test('WE5 verify and correct', () {
      final e = example('we5_verify_and_correct');
      final c = e.check;
      final a = c['a'] as int, b = c['b'] as int, cc = c['c'] as int;
      final claimed = c['claimed'] as int;
      final x = c['result'] as int;
      expect(a * claimed + b, c['claimedLeftSide']);
      expect(a * claimed + b, isNot(cc), reason: 'the claim is wrong');
      expect(a * x + b, cc, reason: 'the correction is right');
      expect(a * x, c['intermediate']);
      // Sam's slip: divided 4x and the right-hand side by 4, not the + 8.
      expect(cc ~/ a - b, claimed);
      expect(e.problem, contains(equation(a, b, cc)));
      expect(e.problem, contains('x = ${fmt(claimed)}'));
      expect(allText(e), contains(fmt(c['claimedLeftSide'] as int)));
      expect(e.answer, contains('x = ${fmt(x)}'));
    });

    test('solutions include positive, negative and zero', () {
      final results = [
        for (final e in lesson.workedExamples) e.check['result'] as int,
      ];
      expect(results.any((r) => r > 0), isTrue);
      expect(results.any((r) => r < 0), isTrue);
      expect(results.contains(0), isTrue);
    });

    test('every solution is a whole number (D-7)', () {
      for (final e in lesson.workedExamples) {
        expect(e.check['result'], isA<int>(), reason: e.id);
      }
    });

    test('five examples covering every objective', () {
      expect(lesson.workedExamples, hasLength(5));
      expect({for (final e in lesson.workedExamples) ...e.objectiveIds},
          {for (final o in lesson.objectives) o.id});
    });
  });

  group('teaching language and notation', () {
    test('equality is explained as keeping both sides the same', () {
      final equality = lesson.sections.singleWhere((s) => s.id == 'equality');
      expect(equality.paragraphs.join(' '), contains('both sides'));
      expect(equality.keyPoint, contains('other side'));
    });

    test('no unexplained "move it across and change the sign" shortcut', () {
      final all = visibleText(lesson).join('\n').toLowerCase();
      for (final phrase in [
        'move it across',
        'move across',
        'change the sign',
        'changes sign',
        'swap sides',
        'switch sides',
        'flip the sign',
        'cross over',
      ]) {
        expect(all.contains(phrase), isFalse, reason: phrase);
      }
    });

    test('minus signs are U+2212, never a hyphen', () {
      final hyphenMinus = RegExp(r'(^|[\s(=])-\s?\d|\d\s-\s\d');
      for (final t in [...visibleText(lesson), ...spokenText(lesson)]) {
        expect(hyphenMinus.hasMatch(t), isFalse, reason: t);
      }
    });

    test('x is never used as a times sign', () {
      final xAsTimes = RegExp(r'\d\s*[xX]\s*\d');
      for (final t in visibleText(lesson)) {
        expect(xAsTimes.hasMatch(t), isFalse, reason: t);
      }
    });

    test('every worked-example line with maths has a spoken form', () {
      final maths = RegExp('[=$minus×÷□≠→]');
      final symbols = RegExp('[=$minus×÷□≠→+]');
      for (final e in lesson.workedExamples) {
        for (final s in e.steps) {
          if (maths.hasMatch(s.working)) {
            expect(s.workingSpoken, isNotNull, reason: '${e.id}: ${s.working}');
          }
        }
        if (maths.hasMatch(e.problem)) {
          expect(e.problemSpoken, isNotNull, reason: e.id);
        }
        if (maths.hasMatch(e.answer)) {
          expect(e.answerSpoken, isNotNull, reason: e.id);
        }
      }
      for (final t in spokenText(lesson)) {
        expect(symbols.hasMatch(t), isFalse,
            reason: 'spoken forms use words: $t');
      }
    });

    test('worked-example representations come from the closed list', () {
      for (final e in lesson.workedExamples) {
        expect(lessonItemRepresentations, contains(e.representation),
            reason: e.id);
      }
      expect(lesson.workedExamples.first.representation, 'balance_model');
      expect(lesson.workedExamples[1].representation, 'function_machine');
    });
  });

  group('Algebra Balance relationship (practice only)', () {
    test('studio links open the existing lab route, practice only', () {
      final raw =
          (structureJson()['studioLinks'] as List).cast<Map<String, dynamic>>();
      expect(raw, hasLength(2));
      for (final link in raw) {
        expect(link['route'],
            TopicCapabilityResolver.labRoutes[InteractiveLabId.algebraBalance]);
        expect(link['evidence'], 'practice_only');
      }
      for (final link in lesson.studioLinks) {
        expect(link.text, startsWith('Practice only:'));
        expect(link.text, contains('does not count'));
      }
      expect(
          lesson.sections
              .where((s) => s.studioLinkIds.isNotEmpty)
              .map((s) => s.id),
          ['equality', 'two_step']);
    });
  });
}
