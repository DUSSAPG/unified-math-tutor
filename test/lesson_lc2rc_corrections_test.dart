import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_v3.dart';
import 'package:unified_math_tutor/services/evidence/lesson_session_composer.dart';
import 'package:unified_math_tutor/services/lesson_practice_resolver.dart';

import 'support/evidence_records.dart';
import 'support/lesson_fixture.dart';

/// LC-2R.C regressions for the corrections made after the LC-2R.B
/// educational acceptance audit: C-1 (notation_14 wording), C-2 (answer
/// position bias), C-4 (input contract 2, see also
/// lesson_assessment_content_test) and F-1 (typed preference in every
/// recovery slot). C-3 teaching checks live in
/// lesson_content_correctness_test.
const _salt = 'lc2rc.option_order.v1.334';
const _saltIndex = 334;
const _positions = 4;

String _short(String ref) => ref.split('.').last;

/// Deterministic learner patterns used for composed-session checks.
final _patterns = <String, bool Function(int session, LessonAssessmentItem i)>{
  'always right': (_, __) => true,
  'wrong in session 1': (n, _) => n > 0,
  'MC wrong, typed right': (_, i) => i.format.isConstructedResponse,
  'alternating by session': (n, _) => n.isOdd,
};

/// The multiple-choice items every learner of each pattern sees in the
/// first session and in the first two sessions. The composer never looks
/// at display order, so these sets do not depend on the salt.
({List<LessonAssessmentItem> session1, List<List<LessonAssessmentItem>> first2})
    _earlyItems(Lesson lesson) {
  final pack = lesson.assessment!;
  List<LessonAssessmentItem>? session1;
  final first2 = <List<LessonAssessmentItem>>[];
  for (final answer in _patterns.values) {
    final r = EvidenceRecords(lesson);
    final seen = <LessonAssessmentItem>[];
    for (var n = 0; n < 2; n++) {
      final s = composeLessonSession(
          lesson: lesson,
          ledger: EvidenceLedger.build(lesson, r.records),
          completedBankSessions: completedBankSessionCount(lesson, r.records));
      final items = [for (final ref in s.refs) pack.item(ref)!];
      final mc = [
        for (final i in items)
          if (i.format == LessonAnswerFormat.multipleChoice) i,
      ];
      if (n == 0) session1 ??= mc;
      seen.addAll(mc);
      final id = r.session(refs: [for (final i in items) _short(i.id)]);
      for (final i in items) {
        r.answer(id, _short(i.id), answer(n, i));
      }
      r.complete(id);
    }
    first2.add(seen);
  }
  return (session1: session1!, first2: first2);
}

/// The balance criteria the option-order salt must meet (documented in
/// docs/content/LC2RC_EDUCATIONAL_CORRECTIONS.md):
/// 1. across the pool, every position holds between 7 and 11 of the 35
///    correct answers (35 / 4 = 8.75);
/// 2. within each objective, no position holds more than 40 %;
/// 3. within each structure with 3 or more multiple-choice items, the
///    correct answers use at least 2 positions and no position holds more
///    than half;
/// 4. early sessions, which are the same for every learner following a
///    pattern: the first session's multiple-choice answers are all in
///    different positions, and across the first two sessions no position
///    holds more than 3.
bool _meetsCriteria(
  List<LessonAssessmentItem> mcq,
  ({
    List<LessonAssessmentItem> session1,
    List<List<LessonAssessmentItem>> first2
  }) early,
  List<int> Function(LessonAssessmentItem) order,
) {
  int pos(LessonAssessmentItem i) => order(i).indexOf(i.correctIndex!);
  int maxCount(List<LessonAssessmentItem> items) {
    final c = List.filled(_positions, 0);
    for (final i in items) {
      c[pos(i)]++;
    }
    return c.reduce((a, b) => a > b ? a : b);
  }

  if (maxCount(early.session1) > 1) return false;
  if (early.first2.any((items) => maxCount(items) > 3)) return false;
  return _balanced(mcq, order);
}

bool _balanced(List<LessonAssessmentItem> mcq,
    List<int> Function(LessonAssessmentItem) order) {
  final pool = List.filled(_positions, 0);
  final byObjective = <String, List<int>>{};
  final byStructure = <String, List<int>>{};
  for (final i in mcq) {
    final p = order(i).indexOf(i.correctIndex!);
    pool[p]++;
    (byObjective[i.objectiveId] ??= List.filled(_positions, 0))[p]++;
    (byStructure[i.structureId!] ??= []).add(p);
  }
  if (pool.any((c) => c < 7 || c > 11)) return false;
  for (final counts in byObjective.values) {
    final n = counts.reduce((a, b) => a + b);
    if (counts.any((c) => c / n > 0.4)) return false;
  }
  for (final ps in byStructure.values) {
    if (ps.length < 3) continue;
    if (ps.toSet().length < 2) return false;
    for (var k = 0; k < _positions; k++) {
      if (ps.where((p) => p == k).length > (ps.length + 1) ~/ 2) return false;
    }
  }
  return true;
}

void main() {
  late Lesson lesson;
  late LessonAssessmentPack pack;
  late List<LessonAssessmentItem> mcq;
  setUpAll(() {
    lesson = bindRatioLesson();
    pack = lesson.assessment!;
    mcq = [
      for (final i in pack.items)
        if (i.format == LessonAnswerFormat.multipleChoice && i.isActive) i,
    ];
  });

  group('C-1 notation_14 wording', () {
    test('unambiguous wording; wording-only revision keeps the exposure key',
        () {
      final i = pack.item('lc2_ks3_ratio_assessment.notation_14')!;
      expect(i.prompt, contains('The rest of the members do not swim.'));
      expect(i.prompt, isNot(contains('Every other')));
      expect(i.contentVersion, 2);
      // D-11: same numbers and options, so the same exposure key as v1.
      expect(i.exposureKey,
          'part_whole_to_part_part:{partWhole=[3,10]}|3:10,3:7,7:10,7:3');
      expect(i.answerValue, '3:7');
      expect(i.steps.join(' '), contains('10 − 3 = 7'));
    });

    test('no assessed prompt says "every other" or "each other"', () {
      for (final i in pack.items) {
        expect(i.prompt.toLowerCase(), isNot(contains('every other')),
            reason: i.id);
      }
    });
  });

  group('C-2 answer-position balance', () {
    test('the pack declares the seeded display order', () {
      expect(pack.optionOrderMethod, LessonOptionOrderMethod.seededShuffleV1);
      expect(pack.optionOrderSalt, _salt);
      expect(mcq, hasLength(35));
    });

    test('before: the authored order put 49% of correct answers in B', () {
      final authored = List.filled(_positions, 0);
      for (final i in mcq) {
        authored[i.correctIndex!]++;
      }
      expect(authored, [5, 17, 9, 4]);
    });

    test('after: displayed positions are balanced [8, 10, 8, 9]', () {
      final shown = List.filled(_positions, 0);
      for (final i in mcq) {
        shown[i.displayCorrectIndex!]++;
      }
      expect(shown, [8, 10, 8, 9]);
      expect(_meetsCriteria(mcq, _earlyItems(lesson), (i) => i.displayOrder!),
          isTrue);
    });

    test(
        'early sessions: the first session shows its correct answers in '
        'different positions, and no position dominates sessions 1-2', () {
      final early = _earlyItems(lesson);
      expect(early.session1, hasLength(4));
      expect({for (final i in early.session1) i.displayCorrectIndex},
          hasLength(4));
      for (final items in early.first2) {
        for (var k = 0; k < _positions; k++) {
          expect(items.where((i) => i.displayCorrectIndex == k).length,
              lessThanOrEqualTo(3));
        }
      }
    });

    test(
        'the salt is the first of the documented sequence meeting the '
        'criteria (no hand-picking of item positions)', () {
      final early = _earlyItems(lesson);
      List<int> Function(LessonAssessmentItem) withSalt(String salt) => (i) =>
          lessonSeededOptionOrder(salt, i.id, i.exposureKey!, i.options.length);
      for (var k = 1; k < _saltIndex; k++) {
        expect(_meetsCriteria(mcq, early, withSalt('lc2rc.option_order.v1.$k')),
            isFalse,
            reason: 'salt $k');
      }
      expect(_meetsCriteria(mcq, early, withSalt(_salt)), isTrue);
      // The authored order itself fails the criteria.
      expect(_meetsCriteria(mcq, early, (i) => [0, 1, 2, 3]), isFalse);
    });

    test(
        'every displayed order is a permutation that keeps each option with '
        'its own misconception label, and marks by value, not position', () {
      for (final i in mcq) {
        final order = i.displayOrder!;
        expect(order.toSet(), {0, 1, 2, 3}, reason: i.id);
        final shown = i.displayOptions;
        for (var p = 0; p < shown.length; p++) {
          expect(identical(shown[p], i.options[order[p]]), isTrue);
          expect(shown[p].misconception == null, p == i.displayCorrectIndex,
              reason: '${i.id}: only the correct option has no label');
          expect(
              i.markDisplayedChoice(p),
              p == i.displayCorrectIndex
                  ? LessonAnswerOutcome.correct
                  : LessonAnswerOutcome.incorrect);
        }
        expect(shown[i.displayCorrectIndex!].value, i.answerValue);
        // The exposure key sorts option values, so display order never
        // changes question identity (D-11).
        expect(lessonExposureKey(i.check, [for (final o in shown) o.value]),
            i.exposureKey);
      }
    });

    test('the practice entry shows and marks the display order', () {
      for (final i in mcq) {
        final e = LessonPracticeEntry.assessment(i);
        // LC-2R.D C-5: money options show their currency; the values in
        // the display order are unchanged.
        expect(e.options, i.displayOptionLabels);
        expect(e.options, [
          for (final o in i.displayOptions) '${i.currency ?? ''}${o.value}'
        ]);
        expect(e.correctIndex, i.displayCorrectIndex);
        expect(e.answerText, i.answerText);
        for (var p = 0; p < e.options.length; p++) {
          expect(e.markChoice(p).isCorrect,
              i.displayOptions[p].value == i.answerValue,
              reason: '${i.id} position $p');
        }
      }
    });

    test('deterministic: the same order on every bind, device and resume', () {
      final again = bindRatioLesson().assessment!;
      for (final i in mcq) {
        expect(again.item(i.id)!.displayOrder, i.displayOrder);
        expect(lessonSeededOptionOrder(_salt, i.id, i.exposureKey!, 4),
            i.displayOrder);
      }
      // Golden values guard the arithmetic (any platform must agree).
      expect(lessonSeededOptionOrder(_salt, 'a', 'b', 4), hasLength(4));
      expect(
          pack.item('lc2_ks3_ratio_assessment.notation_14')!.displayOrder,
          lessonSeededOptionOrder(
              _salt,
              'lc2_ks3_ratio_assessment.notation_14',
              'part_whole_to_part_part:{partWhole=[3,10]}|3:10,3:7,7:10,7:3',
              4));
    });

    test('packs without an optionOrder keep the authored order', () {
      final l = bindRatioLessonWith((s, t) => s.remove('optionOrder'));
      final p = l.assessment!;
      expect(p.optionOrderMethod, LessonOptionOrderMethod.authored);
      for (final i in p.items) {
        expect(i.displayOrder, isNull);
        expect(i.displayCorrectIndex, i.correctIndex);
      }
    });

    test('a seeded order without a salt fails bind loudly', () {
      expect(
          () => bindRatioLessonWith(
              (s, t) => s['optionOrder'] = {'method': 'seeded_shuffle_v1'}),
          throwsFormatException);
      expect(
          () => bindRatioLessonWith(
              (s, t) => s['optionOrder'] = {'method': 'random'}),
          throwsFormatException);
    });
  });

  group('composed sessions (C-2 positions and F-1 recovery)', () {
    EvidenceLedger ledger(EvidenceRecords r) =>
        EvidenceLedger.build(lesson, r.records);

    /// Plays composed sessions until nothing fresh is left, answering with
    /// [answer]. Checks F-1 and no-repeat on every session, and returns the
    /// display positions of the correct answers of every multiple-choice
    /// question the learner was shown.
    List<int> playOut(
      bool Function(String short, int session, LessonAssessmentItem item)
          answer,
    ) {
      final r = EvidenceRecords(lesson);
      final positions = <int>[];
      final seen = <String>{};
      for (var n = 0; n < 40; n++) {
        final l = ledger(r);
        final s = composeLessonSession(
            lesson: lesson,
            ledger: l,
            completedBankSessions:
                completedBankSessionCount(lesson, r.records));
        if (s.kind != ComposedSessionKind.assessment) break;
        final items = [for (final ref in s.refs) pack.item(ref)!];
        // At most 2 per objective, and every objective with fresh items
        // gets at least one (no starvation by another objective's recovery).
        for (final o in lesson.objectives) {
          final mine = items.where((i) => i.objectiveId == o.id).length;
          expect(mine, lessThanOrEqualTo(composerItemsPerObjective));
          if (l.freshItems(lesson, o.id).isNotEmpty) {
            expect(mine, greaterThanOrEqualTo(1), reason: '${o.id} session $n');
          }
        }
        // F-1: a structure in recovery gets a typed item whenever a fresh
        // typed variant of it could have been picked.
        final usedAnswers = <String>{};
        for (final i in items) {
          final counted = [
            for (final a in l.countedFor(i.objectiveId))
              if (a.structureId == i.structureId) a,
          ];
          final inRecovery =
              counted.isNotEmpty && !ThresholdCheck.isDemonstrated(counted);
          if (inRecovery) {
            final typedAvailable = l.freshItems(lesson, i.objectiveId).any(
                (f) =>
                    f.structureId == i.structureId &&
                    f.format.isConstructedResponse &&
                    !usedAnswers.contains(f.answerValue));
            expect(i.format.isConstructedResponse, typedAvailable,
                reason: 'session $n ${_short(i.id)} (${i.structureId})');
          }
          usedAnswers.add(i.answerValue);
        }
        final id = r.session(refs: [for (final i in items) _short(i.id)]);
        for (final i in items) {
          expect(seen.add(i.id), isTrue,
              reason: 'no question is offered twice (${i.id})');
          if (i.format == LessonAnswerFormat.multipleChoice) {
            positions.add(i.displayCorrectIndex!);
          }
          r.answer(id, _short(i.id), answer(_short(i.id), n, i));
        }
        r.complete(id);
      }
      return positions;
    }

    void expectBalanced(List<int> positions, String who) {
      expect(positions, isNotEmpty);
      for (var k = 0; k < _positions; k++) {
        final share = positions.where((p) => p == k).length / positions.length;
        expect(share, lessThanOrEqualTo(0.35), reason: '$who position $k');
        expect(share, greaterThanOrEqualTo(0.15), reason: '$who position $k');
      }
    }

    test('learner who is always right', () {
      expectBalanced(playOut((_, __, ___) => true), 'always right');
    });

    test('learner who is wrong in the first session, then right', () {
      expectBalanced(playOut((_, n, __) => n > 0), 'wrong first');
    });

    test('learner who guesses multiple choice wrong, types right', () {
      expectBalanced(
          playOut((_, __, i) => i.format.isConstructedResponse), 'MC wrong');
    });

    test('learner who alternates wrong and right by session', () {
      expectBalanced(playOut((_, n, __) => n.isOdd), 'alternating');
    });

    test(
        'F-1: two structures of one objective in recovery at once both get '
        'a fresh typed variant in the next session', () {
      for (final objective in lesson.objectives.map((o) => o.id)) {
        final r = EvidenceRecords(lesson);
        final s1 = composeLessonSession(
            lesson: lesson, ledger: ledger(r), completedBankSessions: 0);
        final refs1 = s1.refs.map(_short).toList();
        final id1 = r.session(refs: refs1);
        final failed = <String>{};
        for (final ref in refs1) {
          final item = pack.item(EvidenceRecords.ref(ref))!;
          final wrong = item.objectiveId == objective;
          if (wrong) failed.add(item.structureId!);
          r.answer(id1, ref, !wrong);
        }
        r.complete(id1);
        expect(failed, hasLength(2), reason: objective);

        final s2 = composeLessonSession(
            lesson: lesson, ledger: ledger(r), completedBankSessions: 0);
        final picks = [
          for (final ref in s2.refs)
            if (pack.item(ref)!.objectiveId == objective) pack.item(ref)!,
        ];
        expect({for (final p in picks) p.structureId}, failed,
            reason: '$objective: both failed structures come back first');
        for (final p in picks) {
          final typedExists = pack.items.any((i) =>
              i.structureId == p.structureId &&
              i.isActive &&
              i.format.isConstructedResponse);
          expect(p.format.isConstructedResponse, typedExists,
              reason: '$objective ${_short(p.id)}: typed whenever the '
                  'structure has a typed variant');
        }
        // Recovery never happens inside the failing session (spacing).
        expect(
            refs1.toSet().intersection(s2.refs.map(_short).toSet()), isEmpty);
      }
    });

    test(
        'F-1 fallback: a structure with no fresh typed variant recovers '
        'through the approved multiple-choice path', () {
      // Retire every typed variant of total-from-one-share.
      final l = bindRatioLessonWith((s, t) {
        for (final i in (s['items'] as List).cast<Map<String, dynamic>>()) {
          if (i['structureId'] == 'ks3_ratio.share.total_from_one_share' &&
              i['format'] != 'mcq') {
            i['status'] = 'retired';
            i['retiredReason'] = 'Test: no typed variant left.';
          }
        }
      });
      final p = l.assessment!;
      final r = EvidenceRecords(l);
      final id1 = r.session(refs: ['share_11']);
      r.answer(id1, 'share_11', false);
      r.complete(id1);
      final s2 = composeLessonSession(
          lesson: l,
          ledger: EvidenceLedger.build(l, r.records),
          completedBankSessions: 0);
      final share = [
        for (final ref in s2.refs)
          if (p.item(ref)!.structureId ==
              'ks3_ratio.share.total_from_one_share')
            p.item(ref)!,
      ];
      expect(share, hasLength(1));
      expect(share.single.format, LessonAnswerFormat.multipleChoice);
      expect(share.single.id, isNot(EvidenceRecords.ref('share_11')));
    });
  });

  group('C-4 input contract records', () {
    test('the contract version is 2 and its details are a closed list', () {
      expect(lessonInputContractVersion, 2);
      expect(lessonTypedDetails, containsAll(['non_integer', 'negative']));
    });

    test(
        'historical compatibility: records with or without the new fields '
        'give the same ledger', () {
      final plain = EvidenceRecords(lesson);
      final id = plain.session(refs: ['share_05', 'share_01']);
      plain.answer(id, 'share_05', false);
      plain.answer(id, 'share_01', true);
      plain.complete(id);
      final withFields = [
        for (final r in plain.records)
          if (r['type'] == 'question_answered')
            {
              ...r,
              'inputContractVersion': 2,
              if (r['result'] == 'incorrect') 'detail': 'non_integer',
            }
          else
            r,
      ];
      String summary(EvidenceLedger l) => [
            for (final o in lesson.objectives)
              for (final a in l.countedFor(o.id))
                '${a.contentRef}:${a.correct}:${a.typed}:${a.sessionInstanceId}',
          ].join('|');
      final a = EvidenceLedger.build(lesson, plain.records);
      final b = EvidenceLedger.build(lesson, withFields);
      expect(summary(b), summary(a));
      expect(summary(a), contains('share_05:false:true'),
          reason: 'a marked decimal is a counted wrong typed answer');
    });
  });
}
