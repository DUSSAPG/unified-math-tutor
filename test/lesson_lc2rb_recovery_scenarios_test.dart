import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_v3.dart';
import 'package:unified_math_tutor/services/evidence/lesson_session_composer.dart';
import 'package:unified_math_tutor/services/lesson_objective_evidence.dart';

import 'support/evidence_records.dart';
import 'support/lesson_fixture.dart';

/// LC-2R.B Phase 6: the ten recovery scenarios, run against the real
/// 62-item pool through the real composer and the real policy-3 ledger.
///
/// Every session below is one the composer chose and the records open and
/// close exactly as the app writes them (assessment_session_started, then
/// item_presented before each answer, then practice_session_completed).
/// No scenario invents a session boundary to make recovery happen: a later
/// session only exists because the previous one was completed.
const _notation = 'ks3_ratio.notation';
const _simplify = 'ks3_ratio.simplify';
const _equivalent = 'ks3_ratio.equivalent';
const _share = 'ks3_ratio.share';
const _units = 'ks3_ratio.simplify.units_then_simplify';

String _short(String ref) => ref.split('.').last;

void main() {
  late Lesson lesson;
  setUpAll(() => lesson = bindRatioLesson());

  EvidenceLedger ledger(EvidenceRecords r, [Lesson? l]) =>
      EvidenceLedger.build(l ?? lesson, r.records);

  ComposedSession compose(EvidenceRecords r, [Lesson? l]) =>
      composeLessonSession(
        lesson: l ?? lesson,
        ledger: ledger(r, l),
        completedBankSessions:
            completedBankSessionCount(l ?? lesson, r.records),
      );

  ObjectiveEvidenceV3 eval(EvidenceRecords r, String objective, [Lesson? l]) =>
      evaluateObjectiveV3(
          lesson: l ?? lesson, ledger: ledger(r, l), objectiveId: objective);

  /// Plays one composed assessment session to completion. [correct] decides
  /// each answer (default: all right). Returns the short refs played.
  List<String> play(EvidenceRecords r,
      {bool Function(String short)? correct, Lesson? l}) {
    final s = compose(r, l);
    expect(s.kind, ComposedSessionKind.assessment);
    final refs = s.refs.map(_short).toList();
    final id = r.session(refs: refs);
    for (final ref in refs) {
      r.answer(id, ref, correct?.call(ref) ?? true);
    }
    r.complete(id);
    return refs;
  }

  String structureOf(String short) =>
      lesson.assessment!.item(EvidenceRecords.ref(short))!.structureId!;

  test(
      '1. initial success: two composed sessions, all right, meet T1-T4 '
      'for every objective; one session never does', () {
    final r = EvidenceRecords(lesson);
    play(r);
    for (final o in [_notation, _simplify, _equivalent, _share]) {
      final e = eval(r, o);
      expect(e.state, ObjectiveEvidenceState.attempted, reason: o);
      expect(e.check.sessions, 1);
      expect(e.availability, ObjectiveAvailability.availableNow);
    }
    play(r);
    for (final o in [_notation, _simplify, _equivalent, _share]) {
      final e = eval(r, o);
      expect(e.state, ObjectiveEvidenceState.thresholdMet, reason: o);
      expect(e.check.demonstrated.length, greaterThanOrEqualTo(3));
      expect(e.check.typedDemonstrated, greaterThanOrEqualTo(1));
      expect(e.check.sessions, 2);
      expect(e.availability, isNull);
    }
  });

  test(
      '2. two early mistakes: both sharing answers wrong in session 1; the '
      'objective is not met in session 2, and recovers in session 3 through '
      'fresh variants of the failed structures', () {
    final r = EvidenceRecords(lesson);
    final s1 = play(r, correct: (s) => !s.startsWith('share'));
    final failed = {
      for (final s in s1.where((s) => s.startsWith('share'))) structureOf(s)
    };
    expect(failed, hasLength(2));
    expect(eval(r, _share).state, ObjectiveEvidenceState.attempted);
    expect(eval(r, _share).availability, ObjectiveAvailability.availableNow);

    expect(s1.where((s) => s.startsWith('share')), ['share_02', 'share_03']);
    bool typed(String s) => lesson.assessment!
        .item(EvidenceRecords.ref(s))!
        .format
        .isConstructedResponse;

    final s2 = play(r);
    final share2 = s2.where((s) => s.startsWith('share')).toList();
    expect(share2.map(structureOf).toSet(), failed,
        reason: 'both failed structures come back first, as fresh variants');
    expect(share2.toSet().intersection(s1.toSet()), isEmpty);
    // LC-2R.C, F-1: every recovery slot prefers a fresh typed variant. In
    // LC-2R.B the second slot was multiple choice (share_11), so
    // total-from-one-share could not recover until a third session.
    expect(share2, ['share_01', 'share_12']);
    expect(typed('share_01'), isTrue);
    expect(typed('share_12'), isTrue);
    final after2 = eval(r, _share);
    expect(after2.check.demonstrated,
        {structureOf('share_01'), structureOf('share_12')},
        reason: 'recovery eligibility: one typed answer recovers each failed '
            'structure (D-3), now in the same later session');
    expect(after2.state, isNot(ObjectiveEvidenceState.thresholdMet),
        reason: 'threshold attainment is separate from recovery');
    expect(after2.check.recentCorrect, 2,
        reason: '2 of the last 4 counted answers are right');

    play(r);
    final after3 = eval(r, _share);
    expect(after3.state, ObjectiveEvidenceState.thresholdMet);
    expect(after3.check.demonstrated.length, greaterThanOrEqualTo(3));
    expect(after3.check.recentCorrect, greaterThanOrEqualTo(3));
  });

  group('3. recovery through fresh variants: simplify_09', () {
    test(
        'a failed units-then-simplify answer is recovered by one typed '
        'answer to simplify_09 in the next composed session', () {
      final r = EvidenceRecords(lesson);
      final s1 = play(r, correct: (s) => structureOf(s) != _units);
      expect(s1, contains('simplify_05'),
          reason: 'the new learner meets units-then-simplify first');
      expect(eval(r, _simplify).check.demonstrated, isNot(contains(_units)));

      final s2 = compose(r).refs.map(_short).toList();
      final simplify2 = s2.where((s) => s.startsWith('simplify')).toList();
      expect(simplify2.first, 'simplify_09');
      final item = lesson.assessment!.item(EvidenceRecords.ref('simplify_09'))!;
      expect(item.structureId, _units);
      expect(item.format.isConstructedResponse, isTrue);

      final id = r.session(refs: s2);
      for (final s in s2) {
        r.answer(id, s, true);
      }
      r.complete(id);
      final l = ledger(r);
      final attempt =
          l.counted.singleWhere((a) => _short(a.contentRef) == 'simplify_09');
      expect(attempt.typed, isTrue);
      expect(attempt.correct, isTrue);
      expect(
          attempt.sessionInstanceId,
          isNot(l.counted
              .singleWhere((a) => _short(a.contentRef) == 'simplify_05')
              .sessionInstanceId),
          reason: 'recovered in a later, genuinely composed session');
      final e = eval(r, _simplify);
      expect(e.check.demonstrated, contains(_units));
      expect(e.state, ObjectiveEvidenceState.thresholdMet,
          reason: '3 structures (one recovered by a typed answer), 2 '
              'sessions, 3 of the last 4 right');
    });

    test('a single multiple-choice variant cannot recover the structure', () {
      final mcq = lesson.assessment!.items
          .where(
              (i) => i.structureId == _units && !i.format.isConstructedResponse)
          .map((i) => _short(i.id))
          .toList();
      expect(mcq, isNotEmpty);
      final r = EvidenceRecords(lesson);
      final s1 = r.session(refs: ['simplify_05']);
      r.answer(s1, 'simplify_05', false);
      r.complete(s1);
      final s2 = r.session(refs: [mcq.first]);
      r.answer(s2, mcq.first, true);
      r.complete(s2);
      expect(eval(r, _simplify).check.demonstrated, isNot(contains(_units)),
          reason: 'D-3: after a failure, one right choice could be a guess');
      expect(
          eval(r, _simplify).availability, ObjectiveAvailability.availableNow,
          reason: 'fresh typed variants remain');
    });

    test(
        'no recovery inside the failing session, even when it is resumed '
        'after an interruption', () {
      final r = EvidenceRecords(lesson);
      final s1 = r.session(refs: ['simplify_05', 'simplify_09']);
      r.answer(s1, 'simplify_05', false);
      // The app is closed and reopened: the same session resumes.
      final open = findOpenLessonSession(lesson.lessonId, r.records)!;
      expect(open.sessionInstanceId, s1);
      r.answer(s1, 'simplify_09', true);
      r.complete(s1);
      expect(eval(r, _simplify).check.demonstrated, isNot(contains(_units)),
          reason: 'contract 3.3: spacing applies within a session');
      expect(
          ledger(r).counted.where((a) => _short(a.contentRef) == 'simplify_09'),
          isEmpty);
    });
  });

  test(
      '4. no credit for memorised repeats: a seen item never counts again '
      'and is never offered again', () {
    final r = EvidenceRecords(lesson);
    final s1 = r.session(refs: ['simplify_05']);
    r.answer(s1, 'simplify_05', false);
    r.complete(s1);
    // The learner returns in a new session and answers the same item.
    final s2 = r.session(refs: ['simplify_05']);
    r.answer(s2, 'simplify_05', true);
    r.complete(s2);
    final counted =
        ledger(r).counted.where((a) => _short(a.contentRef) == 'simplify_05');
    expect(counted, hasLength(1));
    expect(counted.single.correct, isFalse, reason: 'only the first counts');
    expect(eval(r, _simplify).check.demonstrated, isNot(contains(_units)));
    for (var n = 0; n < 8; n++) {
      final s = compose(r);
      if (s.kind != ComposedSessionKind.assessment) break;
      expect(s.refs.map(_short), isNot(contains('simplify_05')));
      final id = r.session(refs: s.refs.map(_short).toList());
      for (final ref in s.refs) {
        r.answer(id, _short(ref), true);
      }
      r.complete(id);
    }
  });

  test(
      '5. no credit for hinted answers: assistance before the answer, or an '
      'answer recorded as assisted, never counts or recovers', () {
    final r = EvidenceRecords(lesson);
    final s1 = r.session(refs: ['simplify_05']);
    r.answer(s1, 'simplify_05', false);
    r.complete(s1);
    final s2 = r.session(refs: ['simplify_09', 'simplify_13']);
    r.present(s2, 'simplify_09');
    r.assist(s2, 'simplify_09', 'hint_before_answer');
    r.answer(s2, 'simplify_09', true, presentFirst: false);
    r.answer(s2, 'simplify_13', true, assistance: 'worked_step_before_answer');
    r.complete(s2);
    final l = ledger(r);
    expect(
        l.counted.where((a) => const {'simplify_09', 'simplify_13'}
            .contains(_short(a.contentRef))),
        isEmpty);
    expect(eval(r, _simplify).check.demonstrated, isNot(contains(_units)));
    // Both items were still exposed: neither is offered again.
    final next = compose(r).refs.map(_short);
    expect(next, isNot(contains('simplify_09')));
    expect(next, isNot(contains('simplify_13')));
  });

  test(
      '6. interrupted session: resume continues the same session, keeps its '
      'answers, and an item shown before the interruption but answered in a '
      'different session does not count', () {
    final r = EvidenceRecords(lesson);
    final s = compose(r).refs.map(_short).toList();
    final id = r.session(refs: s);
    r.answer(id, s[0], true);
    r.answer(id, s[1], false);
    r.present(id, s[2]); // on screen when the app was closed
    final open = findOpenLessonSession(lesson.lessonId, r.records)!;
    expect(open.sessionInstanceId, id);
    expect(open.refs.map(_short), s);
    expect(open.answered, {
      EvidenceRecords.ref(s[0]): true,
      EvidenceRecords.ref(s[1]): false,
    });
    // Resumed: the same session instance, the remaining items.
    r.answer(id, s[2], true, presentFirst: false);
    for (final ref in s.skip(3)) {
      r.answer(id, ref, true);
    }
    r.complete(id);
    final l = ledger(r);
    expect(l.counted, hasLength(s.length));
    expect(l.counted.map((a) => a.sessionInstanceId).toSet(), {id});
    expect(findOpenLessonSession(lesson.lessonId, r.records), isNull);

    // Abandoning instead: an item shown in one session and answered in
    // another is not a fresh opportunity.
    final r2 = EvidenceRecords(lesson);
    final a = r2.session(refs: ['share_03']);
    r2.present(a, 'share_03');
    r2.complete(a);
    final b = r2.session(refs: ['share_03']);
    r2.answer(b, 'share_03', true, presentFirst: false);
    r2.complete(b);
    expect(ledger(r2).counted, isEmpty);
  });

  test(
      '7. exhausted pool: a learner who keeps failing sharing is told no '
      'questions remain, falls back to the bank as practice only, and the '
      'bank never counts', () {
    final r = EvidenceRecords(lesson);
    var sessions = 0;
    while (compose(r).kind == ComposedSessionKind.assessment) {
      play(r, correct: (s) => !s.startsWith('share'));
      expect(++sessions, lessThan(20));
    }
    expect(ledger(r).freshItems(lesson, _share), isEmpty);
    final share = eval(r, _share);
    expect(share.state, isNot(ObjectiveEvidenceState.thresholdMet));
    expect(share.availability, ObjectiveAvailability.noneRemaining);
    for (final o in [_notation, _simplify, _equivalent]) {
      expect(eval(r, o).state, ObjectiveEvidenceState.thresholdMet, reason: o);
    }
    final bank = compose(r);
    expect(bank.kind, ComposedSessionKind.practiceOnly);
    expect(bank.refs, lesson.practice!.sessions[0]);
    for (var q = 0; q < lesson.practice!.items.length; q++) {
      r.bankAnswer(q, true);
    }
    r.bankSessionCompleted();
    expect(eval(r, _share).state, share.state, reason: 'practice only');
    expect(ledger(r).bankAnswers, lesson.practice!.items.length);
  });

  test(
      '8. historical records: LC-2 answers to unchanged items still count; '
      'answers to the five revised items are stale history, and the revised '
      'version is not offered again', () {
    const revised = [
      'notation_03',
      'notation_06',
      'simplify_03',
      'equivalent_04',
      'share_02',
    ];
    for (final s in revised) {
      expect(lesson.assessment!.item(EvidenceRecords.ref(s))!.contentVersion, 2,
          reason: s);
    }
    final r = EvidenceRecords(lesson)..legacySession();
    // LC-2 wrote no exposure keys and no session ids; v1 of a revised item.
    for (final s in revised) {
      final item = lesson.assessment!.item(EvidenceRecords.ref(s))!;
      r.records.add({
        'schemaVersion': 1,
        'type': 'question_answered',
        'lessonId': lesson.lessonId,
        'contentVersion': 3,
        'objectiveId': item.objectiveId,
        'contentRef': item.id,
        'itemContentVersion': 1,
        'answerFormat': item.format.wireValue,
        'result': 'correct',
        'timestamp': '2026-10-01T00:00:00.000Z',
      });
    }
    r.legacyAnswer('simplify_01', true); // unchanged, version 1
    final l = ledger(r);
    expect(l.counted.map((a) => _short(a.contentRef)), ['simplify_01']);
    expect(l.history.map((a) => _short(a.contentRef)).toSet(),
        {...revised, 'simplify_01'});
    // Conservative by design: the stored ref maps to the item's current key,
    // so the revised version counts as seen and is never offered (each such
    // learner has one fewer fresh variant for that structure).
    final next = compose(r).refs.map(_short);
    for (final s in revised) {
      expect(next, isNot(contains(s)));
    }
    for (final o in [_notation, _simplify, _equivalent, _share]) {
      expect(eval(r, o).availability, ObjectiveAvailability.availableNow,
          reason: '$o: the larger pool still reaches the threshold');
    }
  });

  test(
      '9. policy recalculation: records that met policy 2 in one session are '
      'recalculated under policy 3, not carried over', () {
    final r = EvidenceRecords(lesson)..legacySession();
    for (final s in ['simplify_01', 'simplify_05', 'simplify_06']) {
      r.legacyAnswer(s, true);
    }
    final p2 = evaluateObjectiveEvidence(_simplify,
        collectLessonEvidenceUnits(lesson: lesson, lessonRecords: r.records));
    expect(p2.state, ObjectiveEvidenceState.thresholdMet,
        reason: 'policy 2: three groups including a typed one');
    final p3 = eval(r, _simplify);
    expect(p3.check.demonstrated, hasLength(3));
    expect(p3.check.sessions, 1);
    expect(p3.state, isNot(ObjectiveEvidenceState.thresholdMet),
        reason: 'policy 3 also needs two sessions');
    expect(p3.state, isNot(ObjectiveEvidenceState.reassessmentRequired),
        reason: 'it was never met under policy 3, so nothing is withdrawn');
    expect(p3.availability, ObjectiveAvailability.availableNow);
    // One more composed session completes it.
    play(r);
    expect(eval(r, _simplify).state, ObjectiveEvidenceState.thresholdMet);
  });

  test(
      '10. isolation: failing and recovering sharing never changes another '
      "objective's evidence, and other objectives never count for sharing", () {
    final failing = EvidenceRecords(lesson);
    final clean = EvidenceRecords(lesson);
    for (var n = 0; n < 3; n++) {
      play(failing, correct: (s) => !(n == 0 && s.startsWith('share')));
      play(clean);
    }
    for (final o in [_notation, _simplify, _equivalent]) {
      final a = eval(failing, o), b = eval(clean, o);
      expect(a.state, b.state, reason: o);
      expect(a.check.demonstrated, b.check.demonstrated, reason: o);
      expect(ledger(failing).countedFor(o).every((x) => x.objectiveId == o),
          isTrue);
    }
    expect(
        ledger(failing)
            .countedFor(_share)
            .every((a) => _short(a.contentRef).startsWith('share')),
        isTrue);
    // An answer recorded against the wrong objective is ignored.
    final wrong = EvidenceRecords(lesson);
    final s = wrong.session(refs: ['share_03']);
    wrong.present(s, 'share_03');
    wrong.records.add({
      ...wrong.records.last,
      'type': 'question_answered',
      'objectiveId': _notation,
      'result': 'correct',
      'answerFormat': 'integer',
      'assistance': 'none',
    });
    expect(ledger(wrong).counted, isEmpty);
  });
}
