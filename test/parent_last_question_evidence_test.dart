// MI-PARENT-11A: last-question evidence (F-10-1) under PR #16 + Parent
// Intelligence. PR #16 saves the final question with its feedback showing
// (`currentStep == totalSteps`, `answerChecked: true`); parent support must
// treat that as unfinished practice, never fall back to older unrelated
// history, and tell it apart from a completion already committed to practice
// history. Synthetic developer profiles only. Parent code never writes.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/core/config/build_flags.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_maths_help_catalog.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_progress.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_support.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/continue_learning_checkpoint.dart';
import 'package:unified_math_tutor/models/practice_session_restoration_payload.dart';
import 'package:unified_math_tutor/screens/practice/practice_screen.dart';
import 'package:unified_math_tutor/services/continue_learning_service.dart';
import 'package:unified_math_tutor/services/curriculum_service.dart';
import 'package:unified_math_tutor/services/jsonl_pack_loader.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/mascot_fuel_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'package:unified_math_tutor/services/pack_registry_service.dart';
import 'package:unified_math_tutor/services/session_history_service.dart';
import 'package:unified_math_tutor/services/streak_service.dart';
import 'package:unified_math_tutor/services/topic_catalog_service.dart';

import 'parent_support_test.dart' as h;

String get _algebraGuide =>
    parentMathsHelp.singleWhere((g) => g.topicId == 'algebra').id;
String get _ratioGuide =>
    parentMathsHelp.singleWhere((g) => g.topicId == 'ratio_proportion').id;

/// The final question answered with its feedback showing, as PR #16 saves it.
Map<String, dynamic> finalChecked(
        {String topic = 'algebra',
        String learner = 'synthetic-a',
        int age = 0,
        bool checked = true}) =>
    {
      ...h.checkpoint(topic: topic, learner: learner, age: age),
      'currentStep': 2,
      'totalSteps': 2,
      'restorationPayload': {
        'questionIds': ['q1', 'q2'],
        'selectedIndices': [0, 1],
        if (checked) 'answerChecked': true,
      },
    };

Map<String, dynamic> olderRatio() =>
    h.completion(lesson: 'lc1_ks3_ratio_foundations', age: 3);

ParentSupportRecommendation recommend(
        {Map<String, dynamic>? cp,
        List<Map<String, dynamic>> records = const [],
        List<Map<String, dynamic>>? content,
        bool contentAvailable = true,
        Set<String> committed = const {},
        bool historyReadable = true}) =>
    recommendParentSupport(
        learnerId: 'synthetic-a',
        nowUtc: h.now,
        checkpoint: cp == null ? null : jsonEncode(cp),
        records: records.map(jsonEncode).toList(),
        packRecords: contentAvailable ? (content ?? h.pack()) : null,
        lessonTopics: const {
          'lc3_ks3_linear_equations': 'algebra',
          'lc1_ks3_ratio_foundations': 'ratio_proportion'
        },
        lessonStages: const {
          'lc3_ks3_linear_equations': 'KS3',
          'lc1_ks3_ratio_foundations': 'KS3'
        },
        lessonVersions: const {
          'lc3_ks3_linear_equations': 1,
          'lc1_ks3_ratio_foundations': 1
        },
        committedPracticeSessionIds: committed,
        practiceHistoryReadable: historyReadable);

void expectActiveAlgebra(ParentSupportRecommendation r) {
  expect(r.state, ParentEvidenceState.active);
  expect(r.source, 'continue_learning_checkpoint_v1');
  expect(r.sessionId, 'cp-a');
  expect(r.topicId, 'algebra');
  expect(r.stageId, 'KS3');
  expect(r.guideId, _algebraGuide);
}

void expectNoGuideFor(ParentSupportRecommendation r, String? topic,
    {ParentEvidenceState? state}) {
  if (state != null) expect(r.state, state);
  expect(r.guideId, isNull);
  expect(r.topicId, topic);
  expect(r.source, isNot('lesson_evidence_v1'),
      reason: 'no older completed lesson may be substituted');
}

void main() {
  group('MI-PARENT-10 probe (F-10-1), kept as a permanent regression', () {
    // Verbatim MI-PARENT-10 probe fixtures and calls (parent_support_test.dart
    // helpers). Before MI-PARENT-11A, case B was `missing` and case C chose
    // the ratio guide from lesson_evidence_v1 while algebra was in progress.
    Map<String, dynamic> probeFinal({String topic = 'algebra'}) {
      final cp = h.checkpoint(topic: topic);
      return {
        ...cp,
        'currentStep': 2,
        'totalSteps': 2,
        'restorationPayload': {
          'questionIds': ['q1', 'q2'],
          'selectedIndices': [0, 1],
          'answerChecked': true,
        },
      };
    }

    test('A: mid-session 1/2 algebra (control)', () {
      expectActiveAlgebra(h.recommend(cp: h.checkpoint()));
    });
    test('B: final-checked 2/2 algebra with no records is active', () {
      expectActiveAlgebra(h.recommend(cp: probeFinal()));
    });
    test('C: final-checked 2/2 algebra beats an older ratio completion', () {
      final r = h.recommend(cp: probeFinal(), records: [
        h.completion(lesson: 'lc1_ks3_ratio_foundations', age: 3)
      ]);
      expectActiveAlgebra(r);
      expect(r.guideId, isNot(_ratioGuide));
    });
    test('D: mid-session 1/2 algebra beats an older ratio completion', () {
      expectActiveAlgebra(h.recommend(cp: h.checkpoint(), records: [
        h.completion(lesson: 'lc1_ks3_ratio_foundations', age: 3)
      ]));
    });
  });

  group('1-3: final question answered, feedback visible', () {
    test('1: no history', () {
      expectActiveAlgebra(recommend(cp: finalChecked()));
    });
    test('2: older same-topic history stays behind the checkpoint', () {
      expectActiveAlgebra(recommend(cp: finalChecked(), records: [
        h.completion(lesson: 'lc3_ks3_linear_equations', age: 3)
      ]));
    });
    test('3: older different-topic history is never substituted', () {
      final r = recommend(cp: finalChecked(), records: [olderRatio()]);
      expectActiveAlgebra(r);
    });
    test('a newer completion still does not outrank the unfinished session',
        () {
      expectActiveAlgebra(recommend(
          cp: finalChecked(age: 2), records: [h.completion(age: 1)]));
    });
    test('over 30 days old, it yields to a recent completion (existing rule)',
        () {
      final r = recommend(
          cp: finalChecked(age: 31),
          records: [h.completion(lesson: 'lc1_ks3_ratio_foundations')]);
      expect(r.state, ParentEvidenceState.completed);
      expect(r.topicId, 'ratio_proportion');
      expect(recommend(cp: finalChecked(age: 31)).state,
          ParentEvidenceState.stale);
    });
  });

  group('4: completion committed to practice history', () {
    test('a committed but uncleared checkpoint equals the cleared state', () {
      for (final records in [
        <Map<String, dynamic>>[],
        [olderRatio()],
        [h.completion(lesson: 'lc3_ks3_linear_equations', age: 3)],
      ]) {
        final committed = recommend(
            cp: finalChecked(), records: records, committed: {'cp-a'});
        final cleared = recommend(records: records);
        expect(committed.toJson(), cleared.toJson());
        expect(committed.source, isNot('continue_learning_checkpoint_v1'));
      }
    });
    test('another session ID in history does not complete this checkpoint',
        () {
      expectActiveAlgebra(recommend(
          cp: finalChecked(),
          records: [olderRatio()],
          committed: {'cp-other'}));
    });
    test('all answers saved, no feedback, nothing committed: explicit, no '
        'older topic', () {
      final r = recommend(
          cp: finalChecked(checked: false), records: [olderRatio()]);
      expectNoGuideFor(r, 'algebra', state: ParentEvidenceState.unavailable);
    });
    test('unreadable history at the final step fails closed', () {
      final r = recommend(
          cp: finalChecked(), records: [olderRatio()], historyReadable: false);
      expectNoGuideFor(r, 'algebra', state: ParentEvidenceState.unavailable);
    });
    test('unreadable history cannot affect a mid-session checkpoint', () {
      expectActiveAlgebra(recommend(
          cp: h.checkpoint(), records: [olderRatio()], historyReadable: false));
    });
    test('progress snapshot: committed is not unfinished; final feedback is',
        () {
      ParentProgressSnapshot project(Set<String> committed) =>
          projectParentProgress(
              learnerId: 'synthetic-a',
              records: const [],
              checkpoint: jsonEncode(finalChecked()),
              lessonTopics: const {},
              committedPracticeSessionIds: committed);
      final open = project(const {}).unfinished!;
      expect([open.currentStep, open.totalSteps], [2, 2]);
      expect(project({'cp-a'}).unfinished, isNull);
      expect(project({'cp-a'}).incompleteRecords, isFalse);
    });
  });

  group('committed session IDs are read for exactly one profile', () {
    const scope = 'learner:synthetic-a';
    test('scoped, legacy-tolerant, fail-closed on corruption', () {
      expect(parentCommittedPracticeSessionIds(null, scope), isEmpty);
      expect(
          parentCommittedPracticeSessionIds(
              jsonEncode([
                {'sessionId': 'mine', 'learnerScopeId': scope},
                {'sessionId': 'theirs', 'learnerScopeId': 'learner:synthetic-b'},
                {'sessionId': 'guest', 'learnerScopeId': 'device_guest'},
                {'stage': 'KS3', 'completedAt': '2026-01-01T00:00:00.000Z'},
                {'sessionId': '', 'learnerScopeId': scope},
              ]),
              scope),
          {'mine'});
      for (final corrupt in ['legacy unowned must not be used', '{}', '[1]']) {
        expect(parentCommittedPracticeSessionIds(corrupt, scope), isNull);
      }
    });
  });

  group('7: unsupported active topic with older supported history', () {
    test('known topic without a guide shows its own topic', () {
      expectNoGuideFor(
          recommend(
              cp: finalChecked(topic: 'decimals'),
              content: h.pack(topic: 'decimals'),
              records: [olderRatio()]),
          'decimals',
          state: ParentEvidenceState.unsupported);
    });
    test('unmapped subtopic of a guided topic shows its own topic', () {
      expectNoGuideFor(
          recommend(
              cp: finalChecked(),
              content: h.pack(subtopic: 'sequences_linear'),
              records: [olderRatio()]),
          'algebra',
          state: ParentEvidenceState.unsupported);
    });
    test('unfiltered session no longer falls back to an older guide', () {
      final cp = finalChecked()..['topicId'] = null;
      expectNoGuideFor(recommend(cp: cp, records: [olderRatio()]), null,
          state: ParentEvidenceState.unsupported);
      final mid = h.checkpoint()..['topicId'] = null;
      expectNoGuideFor(recommend(cp: mid, records: [olderRatio()]), null,
          state: ParentEvidenceState.unsupported);
    });
    test('unavailable current content no longer falls back to an older guide',
        () {
      expectNoGuideFor(
          recommend(
              cp: finalChecked(),
              contentAvailable: false,
              records: [olderRatio()]),
          'algebra',
          state: ParentEvidenceState.unavailable);
    });
  });

  group('8: corrupt or incompatible checkpoint', () {
    final variants = <String, Map<String, dynamic> Function()>{
      'duplicate question IDs': () => finalChecked()
        ..['restorationPayload'] = {
          'questionIds': ['q1', 'q1'],
          'selectedIndices': [0, 1],
          'answerChecked': true
        },
      'answers do not match the step': () => finalChecked()
        ..['restorationPayload'] = {
          'questionIds': ['q1', 'q2'],
          'selectedIndices': [0],
          'answerChecked': true
        },
      'non-boolean answerChecked': () => finalChecked()
        ..['restorationPayload'] = {
          'questionIds': ['q1', 'q2'],
          'selectedIndices': [0, 1],
          'answerChecked': 'true'
        },
      'step beyond the total': () => finalChecked()..['currentStep'] = 3,
      'another profile': () => finalChecked(learner: 'synthetic-b'),
      'future schema': () => finalChecked()..['schemaVersion'] = 99,
    };
    for (final MapEntry(:key, :value) in variants.entries) {
      test('$key: unavailable, no guide, no older topic', () {
        final cp = value();
        final before = jsonEncode(cp);
        final r = recommend(cp: cp, records: [olderRatio()]);
        expect(r.state, ParentEvidenceState.unavailable);
        expect(r.guideId, isNull);
        expect(r.source, isNot('lesson_evidence_v1'));
        expect(jsonEncode(cp), before, reason: 'input never repaired');
      });
    }
  });

  group('5, 6, 9, 10: real PR #16 writer, synthetic profiles', () {
    realWriterJourney();
  });
}

// ---------------------------------------------------------------------------
// Real writer journey: PracticeScreen (PR #16) writes the checkpoint; Parent
// Intelligence reads it. One real session start per file (asset cost).

const _a = 'synthetic-p11a_a';
const _b = 'synthetic-p11a_b';
final _service = ContinueLearningService.instance;
final _l10n = lookupAppLocalizations(const Locale('en'));
late List<String> _ids;

String _key(String learner) => 'continue_learning_checkpoint_v1_learner:$learner';

Future<void> _init() async {
  await OnboardingProfileService.instance.init();
  await LearnerProfilesService.instance.init();
  await LocalAccountService.instance.init();
  await LocalPreferencesService.instance.init();
  CurriculumService.instance.debugResetForRestart();
  await CurriculumService.instance.init();
  await StreakService.instance.init();
  await MascotFuelService.instance.init();
  await LessonProgressService.instance.init();
  await _service.init();
}

void _reset() {
  _service.resetForTests();
  LessonProgressService.instance.resetForTests();
  LocalAccountScopeTokenStore.instance.resetForTests();
}

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

Future<void> _settle(WidgetTester t) async {
  await t.pump();
  for (var i = 0; i < 8; i++) {
    await t
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
    await t.pump();
  }
  await t.pumpAndSettle();
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.tap(f);
  await _settle(t);
}

Future<T> _io<T>(WidgetTester t, Future<T> Function() f) async =>
    (await t.runAsync(f)) as T;

Map<String, Object> _stored(SharedPreferences p) =>
    {for (final k in p.getKeys()) k: p.get(k)!};

/// Loads the parent view for [learner] and proves the read wrote nothing.
Future<ParentProgressSnapshot> _parent(WidgetTester t, String learner) async {
  final prefs = await _io(t, SharedPreferences.getInstance);
  final before = jsonEncode(_stored(prefs));
  final s = await _io(t, () => LocalParentProgressSource().load(learner));
  expect(jsonEncode(_stored(prefs)), before,
      reason: 'parent reads never write learner progress');
  return s;
}

void _expectLiveAlgebra(ParentProgressSnapshot s, String checkpointId) {
  if (BuildFlags.parentIntelligencePilot) {
    final r = s.support!;
    expect(r.state, ParentEvidenceState.active);
    expect(r.source, 'continue_learning_checkpoint_v1');
    expect(r.sessionId, checkpointId);
    expect(r.topicId, 'algebra');
    expect(r.stageId, 'KS3');
    expect(r.guideId, _algebraGuide);
  } else {
    // Compiled gate off: no personalised support, counts still projected.
    expect(s.support!.state, ParentEvidenceState.unavailable);
    expect(s.support!.guideId, isNull);
  }
  final u = s.unfinished!;
  expect(u.checkpointId, checkpointId);
  expect([u.currentStep, u.totalSteps], [3, 3]);
}

void realWriterJourney() {
  setUpAll(() async {
    for (final stage in PackRegistryService.practiceStages) {
      await JsonlPackLoader.instance
          .load(await PackRegistryService.instance.forStage(stage));
    }
    await TopicCatalogService().load();
    await LessonCatalogService.instance.index();
    final rows = await JsonlPackLoader.instance
        .load(await PackRegistryService.instance.forStage('KS3'));
    // MI-PARENT-08: a guide-covered subtopic, so a guide is expected.
    _ids = rows
        .where((r) =>
            r['topicId'] == 'algebra' &&
            r['subtopicId'] == 'linear_equations_basic')
        .take(3)
        .map((r) => r['id'] as String)
        .toList();
    expect(_ids, hasLength(3));
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'onboarding_user_type': 'parent',
      'active_learner_id': _a,
      'selected_curriculum': 'ks3',
      'learner_profiles': jsonEncode([
        {'id': _a, 'name': 'A synthetic'},
        {'id': _b, 'name': 'B synthetic'},
      ]),
    });
    await _init();
  });

  tearDown(_reset);

  testWidgets(
      'final feedback, Save & Exit, cold restart, resume, profile switch, '
      'commit; parent reads never write', (t) async {
    // Older ratio lesson completion for A, written by the real lesson writer.
    final ratio = await _io(t,
        () => LessonCatalogService.instance.load(
            'lc1_ks3_ratio_foundations', const Locale('en', 'GB')));
    await _io(
        t,
        () => LessonProgressService.instance.recordPracticeSessionCompleted(
              lessonId: 'lc1_ks3_ratio_foundations',
              contentVersion: ratio.contentVersion,
              setId: 'p11a.synthetic',
              sessionIndex: 0,
              correctCount: 1,
              questionCount: 2,
              sessionInstanceId: 'p11a.a.ratio',
            ));
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
    final now = DateTime.now().toUtc();
    expect(
        await _io(
            t,
            () => _service.saveCheckpoint(ContinueLearningCheckpoint(
                  schemaVersion: 1,
                  checkpointId: 'p11a.a.session',
                  learnerScopeId: _service.currentLearnerScopeId,
                  activityType: ContinueLearningActivityType.practiceSession,
                  contentVersion: 'ks3',
                  curriculumLevel: 'KS3',
                  topicId: 'algebra',
                  currentStep: 1,
                  totalSteps: 3,
                  startedAtUtc: now,
                  updatedAtUtc: now,
                  resumeCount: 0,
                  restorationPayload: PracticeSessionRestorationPayload(
                    questionIds: _ids,
                    selectedIndices: const [0],
                  ).toJson(),
                ))),
        isTrue);

    // Real PracticeScreen: answer 2 and 3; the final answer is checked and
    // its feedback is showing (Finish visible, not yet tapped).
    var resume = (await _io(t, () => _service.previewPracticeResume()))!;
    await t.pumpWidget(_app(PracticeScreen(resumeFrom: resume)));
    await _settle(t);
    await _tap(t, find.byKey(const Key('practiceOption0')));
    await _tap(t, find.text(_l10n.practiceCheckAnswer));
    await _tap(t, find.text(_l10n.practiceNextQuestion));
    expect(find.text(_l10n.practiceQuestionOf(3)), findsOneWidget);
    await _tap(t, find.byKey(const Key('practiceOption0')));
    await _tap(t, find.text(_l10n.practiceCheckAnswer));
    expect(find.text(_l10n.practiceFinishSession), findsOneWidget);
    var prefs = await _io(t, SharedPreferences.getInstance);
    final saved = jsonDecode(prefs.getString(_key(_a))!) as Map<String, dynamic>;
    expect([saved['currentStep'], saved['totalSteps']], [3, 3]);
    expect(saved['restorationPayload']['answerChecked'], isTrue);
    _expectLiveAlgebra(await _parent(t, _a), 'p11a.a.session');

    // 5. Save & Exit keeps the final-feedback checkpoint.
    await _tap(t, find.text(_l10n.practiceExit));
    await _tap(t, find.text(_l10n.practiceSaveExit));
    _expectLiveAlgebra(await _parent(t, _a), 'p11a.a.session');
    final finalJson = prefs.getString(_key(_a))!;

    // 6. Cold restart from persisted storage only.
    await t.pumpWidget(const SizedBox.shrink());
    final persisted = _stored(prefs);
    _reset();
    SharedPreferences.setMockInitialValues(persisted);
    await _io(t, _init);
    // setMockInitialValues replaces the singleton; drop the stale handle.
    prefs = await _io(t, SharedPreferences.getInstance);
    expect(prefs.getString(_key(_a)), finalJson);
    _expectLiveAlgebra(await _parent(t, _a), 'p11a.a.session');

    // 5 (resume). PR #16 resumes into the same final feedback.
    resume = (await _io(t, () => _service.previewPracticeResume()))!;
    expect(resume.answerChecked, isTrue);
    expect(resume.selectedIndices, hasLength(3));
    await t.pumpWidget(_app(PracticeScreen(resumeFrom: resume)));
    await _settle(t);
    expect(find.text(_l10n.practiceFinishSession), findsOneWidget);
    _expectLiveAlgebra(await _parent(t, _a), 'p11a.a.session');

    // 9. Profile switching: B never sees A's session; A's view is unchanged
    // whichever learner is active.
    final b = await _parent(t, _b);
    expect(b.unfinished, isNull);
    expect(b.support!.sessionId, isNull);
    expect(b.support!.guideId, isNull);
    await t.pumpWidget(const SizedBox.shrink());
    await t.runAsync(() => LearnerProfilesService.instance.setActiveLearner(_b));
    await _settle(t);
    _expectLiveAlgebra(await _parent(t, _a), 'p11a.a.session');
    expect((await _parent(t, _b)).unfinished, isNull);
    await t.runAsync(() => LearnerProfilesService.instance.setActiveLearner(_a));
    await _settle(t);

    // 4. Complete: PR #16 commits history, then clears the checkpoint.
    resume = (await _io(t, () => _service.previewPracticeResume()))!;
    await t.pumpWidget(_app(PracticeScreen(resumeFrom: resume)));
    await _settle(t);
    await _tap(t, find.text(_l10n.practiceFinishSession));
    expect(prefs.getString(_key(_a)), isNull);
    final history = await _io(t, SessionHistoryService.instance.load);
    expect(history.where((s) => s.sessionId == 'p11a.a.session'), hasLength(1));
    final done = await _parent(t, _a);
    expect(done.unfinished, isNull);
    expect(done.support!.source, isNot('continue_learning_checkpoint_v1'));

    // A committed completion whose checkpoint was not cleared (PR #16's
    // early-return path) reads exactly like the cleared state. Test-only
    // write of the exact JSON the real writer saved at final feedback.
    await _io(t, () => prefs.setString(_key(_a), finalJson));
    expect(await _io(t, () => _service.previewPracticeResume()), isNull,
        reason: 'Home already treats it as completed');
    final lingering = await _parent(t, _a);
    expect(lingering.unfinished, isNull);
    expect(lingering.support!.toJson(), done.support!.toJson());
    expect(lingering.completedSessions, done.completedSessions);
    expect(lingering.answered, done.answered);
  });
}
