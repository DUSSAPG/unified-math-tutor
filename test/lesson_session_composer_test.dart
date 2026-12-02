import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/services/evidence/lesson_evidence_v3.dart';
import 'package:unified_math_tutor/services/evidence/lesson_session_composer.dart';

import 'support/evidence_records.dart';
import 'support/lesson_fixture.dart';

/// The policy-3 session composer (contract 10.3, D-9) and resume.
String _short(String ref) => ref.split('.').last;

void main() {
  late Lesson lesson;
  setUpAll(() => lesson = bindRatioLesson());

  ComposedSession compose(EvidenceRecords r, [Lesson? l]) =>
      composeLessonSession(
        lesson: l ?? lesson,
        ledger: EvidenceLedger.build(l ?? lesson, r.records),
        completedBankSessions:
            completedBankSessionCount(l ?? lesson, r.records),
      );

  test('a new learner gets two items per objective, multiple choice first', () {
    final s = compose(EvidenceRecords(lesson));
    expect(s.kind, ComposedSessionKind.assessment);
    expect(s.refs.map(_short), [
      'notation_01', 'notation_04', //
      'simplify_01', 'simplify_05',
      'equivalent_01', 'equivalent_02',
      'share_02', 'share_03',
    ]);
    expect(compose(EvidenceRecords(lesson)).refs, s.refs,
        reason: 'deterministic');
  });

  test('A8 and structure diversity hold in every composed session', () {
    final r = EvidenceRecords(lesson);
    for (var n = 0; n < 6; n++) {
      final s = compose(r);
      if (s.kind != ComposedSessionKind.assessment) break;
      final items = [for (final ref in s.refs) lesson.assessment!.item(ref)!];
      expect(items.map((i) => i.answerValue).toSet(), hasLength(items.length),
          reason: 'session $n repeats a correct answer');
      expect(items.map((i) => i.structureId).toSet(), hasLength(items.length),
          reason: 'session $n repeats a structure');
      final id = r.session(refs: s.refs.map(_short).toList());
      for (final i in items) {
        r.answer(id, _short(i.id), true);
      }
      r.complete(id);
    }
  });

  test(
      'never offers a seen item; when nothing fresh is left it falls back to '
      'the bank as practice only, rotating with completed bank sessions', () {
    final r = EvidenceRecords(lesson);
    final offered = <String>[];
    var sessions = 0;
    while (true) {
      final s = compose(r);
      if (s.kind == ComposedSessionKind.practiceOnly) {
        expect(s.setId, lesson.practice!.setId);
        expect(s.refs, lesson.practice!.sessions[0]);
        break;
      }
      expect(++sessions, lessThan(20));
      offered.addAll(s.refs);
      final id = r.session(refs: s.refs.map(_short).toList());
      for (final ref in s.refs) {
        r.answer(id, _short(ref), true);
      }
      r.complete(id);
    }
    expect(offered.toSet(), hasLength(offered.length), reason: 'no repeats');
    expect(offered.toSet(), {for (final i in lesson.assessment!.items) i.id},
        reason: 'every item is eventually offered once');
    r.bankSessionCompleted();
    expect(compose(r).refs, lesson.practice!.sessions[1]);
  });

  test('a retired bank is never offered', () {
    final r = EvidenceRecords(lesson);
    final s = r.session();
    for (final i in lesson.assessment!.items) {
      r.present(s, _short(i.id));
    }
    final base = bindRatioLessonOnly();
    final retiredBank = Lesson(
      lessonId: base.lessonId,
      schemaVersion: base.schemaVersion,
      contentVersion: base.contentVersion,
      reviewStatus: base.reviewStatus,
      curriculumMapping: base.curriculumMapping,
      topicId: base.topicId,
      stage: base.stage,
      curriculumObjectiveIds: base.curriculumObjectiveIds,
      curriculumObjectiveIdAuthority: base.curriculumObjectiveIdAuthority,
      curriculumCoverage: base.curriculumCoverage,
      provenance: base.provenance,
      locale: base.locale,
      title: base.title,
      summary: base.summary,
      objectives: base.objectives,
      prerequisites: base.prerequisites,
      sections: base.sections,
      workedExamples: base.workedExamples,
      practice: LessonPracticeSet(
        setId: base.practice!.setId,
        objectiveId: base.practice!.objectiveId,
        sourcePackId: base.practice!.sourcePackId,
        sourceStage: base.practice!.sourceStage,
        sourceTopicId: base.practice!.sourceTopicId,
        sourceLocale: base.practice!.sourceLocale,
        selectionRule: base.practice!.selectionRule,
        items: base.practice!.items,
        sessions: base.practice!.sessions,
        evidenceScopeText: base.practice!.evidenceScopeText,
        evidenceRole: LessonEvidenceRole.retired,
      ),
      studioLinks: base.studioLinks,
      assessment: lesson.assessment,
    );
    final composed = compose(r, retiredBank);
    expect(composed.kind, ComposedSessionKind.practiceOnly);
    expect(composed.refs, isEmpty);
  });

  test(
      'a structure in recovery comes first for its objective, preferring a '
      'typed variant where one exists', () {
    final r = EvidenceRecords(lesson);
    final s1 = r.session();
    r.answer(s1, 'equivalent_01', true);
    r.answer(s1, 'equivalent_04', false); // scale down (multiple choice)
    r.answer(s1, 'share_05', false); // part:whole (typed)
    r.answer(s1, 'share_02', true);
    r.complete(s1);
    final next = compose(r).refs.map(_short).toList();
    final share = next.where((n) => n.startsWith('share')).toList();
    expect(share.first, 'share_10',
        reason: 'part:whole needs recovery; its fresh typed variant '
            '(LC-2R.B) recovers in one answer, ahead of share_06 and '
            'share_09 (multiple choice)');
    final equivalent = next.where((n) => n.startsWith('equivalent')).toList();
    expect(equivalent.first, 'equivalent_11',
        reason: 'scale down needs recovery: a fresh typed variant');
    expect(equivalent, isNot(contains('equivalent_04')),
        reason: 'a seen item is never offered again');

    // On the LC-2 pool, part:whole recovery could only use multiple choice
    // and scale down had no fresh variant at all.
    final thin = bindRatioLessonLc2Pool();
    final thinNext = compose(r, thin).refs.map(_short).toList();
    expect(thinNext.where((n) => n.startsWith('share')).first, 'share_06');
    expect(thinNext.where((n) => n.startsWith('equivalent')),
        isNot(contains(startsWith('equivalent_1'))));
  });

  group('resume', () {
    test('an unfinished session is found with its answers', () {
      final r = EvidenceRecords(lesson);
      final s = r.session(refs: ['share_02', 'share_03']);
      r.answer(s, 'share_02', false);
      final open = findOpenLessonSession(lesson.lessonId, r.records)!;
      expect(open.sessionInstanceId, s);
      expect(open.kind, ComposedSessionKind.assessment);
      expect(open.refs.map(_short), ['share_02', 'share_03']);
      expect(open.answered, {EvidenceRecords.ref('share_02'): false});
    });

    test('a completed or fully answered session is closed', () {
      final r = EvidenceRecords(lesson);
      final s = r.session(refs: ['share_02']);
      r.answer(s, 'share_02', true);
      expect(findOpenLessonSession(lesson.lessonId, r.records), isNull);
      final t = r.session(refs: ['share_03']);
      expect(
          findOpenLessonSession(lesson.lessonId, r.records)!.sessionInstanceId,
          t);
      r.complete(t);
      expect(findOpenLessonSession(lesson.lessonId, r.records), isNull);
    });

    test('records from before policy 3 never form an open session', () {
      final r = EvidenceRecords(lesson)
        ..legacySession()
        ..legacyAnswer('share_01', true);
      expect(findOpenLessonSession(lesson.lessonId, r.records), isNull);
    });
  });
}
