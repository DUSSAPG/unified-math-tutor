// MI-PRODUCT-15 Phase 3: parent-facing progress compatibility of the
// MI-PRODUCT-14 session resume, with synthetic learner profiles only.
//
// The Parent Intelligence pilot is not on the development branch. These tests
// exercise the shared storage contract it reads, without importing the pilot:
//   * `continue_learning_checkpoint_v1_<scope>`, decoded with
//     ContinueLearningCheckpoint.tryDecode and accepted only when its
//     learnerScopeId equals the requested learner's scope (the pilot's
//     unfinished-session rule, mirrored by [_parentUnfinished]);
//   * SessionHistoryService practice results, which ParentReportService and
//     the Family progress screens read.
// No real parent-child ownership is verified here.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/continue_learning_checkpoint.dart';
import 'package:unified_math_tutor/models/practice_session_restoration_payload.dart';
import 'package:unified_math_tutor/screens/home/home_shell.dart';
import 'package:unified_math_tutor/screens/practice/practice_screen.dart';
import 'package:unified_math_tutor/services/continue_learning_destination_resolver.dart';
import 'package:unified_math_tutor/services/continue_learning_service.dart';
import 'package:unified_math_tutor/services/curriculum_service.dart';
import 'package:unified_math_tutor/services/jsonl_pack_loader.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/learner_scope_resolver.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/mascot_fuel_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'package:unified_math_tutor/services/pack_registry_service.dart';
import 'package:unified_math_tutor/services/parent_report_service.dart';
import 'package:unified_math_tutor/services/session_history_service.dart';
import 'package:unified_math_tutor/services/streak_service.dart';
import 'package:unified_math_tutor/services/topic_catalog_service.dart';

final _service = ContinueLearningService.instance;
final _l10n = lookupAppLocalizations(const Locale('en'));
late List<String> _ids;
const _topic = 'algebra';
const _a = 'mi15_a';
const _b = 'mi15_b';

String _scope(String learner) => LearnerScopeId.learnerProfile(learner).value;

/// Mirror of the pilot's unfinished-session rule: read the learner's own key,
/// strict-decode it, and accept it only for the same learner scope.
Future<ContinueLearningCheckpoint?> _parentUnfinished(String learner) async {
  final prefs = await SharedPreferences.getInstance();
  final raw =
      prefs.getString('continue_learning_checkpoint_v1_${_scope(learner)}');
  if (raw == null) return null;
  final parsed = ContinueLearningCheckpoint.tryDecode(jsonDecode(raw));
  return parsed != null && parsed.learnerScopeId == _scope(learner)
      ? parsed
      : null;
}

/// Completed practice results attributable to [learner] (MI-14 records only).
Future<List<PracticeSessionResult>> _scopedHistory(String learner) async {
  // Parent synthetic projection is explicitly learner-addressed. The normal
  // history API deliberately exposes only the currently selected learner.
  final prefs = await SharedPreferences.getInstance();
  return (jsonDecode(prefs.getString('practice_session_history') ?? '[]')
          as List)
      .whereType<Map<String, dynamic>>()
      .where((s) => s['learnerScopeId'] == _scope(learner))
      .map(PracticeSessionResult.fromJson)
      .toList();
}

Future<void> _init() async {
  await OnboardingProfileService.instance.init();
  await LearnerProfilesService.instance.init();
  await LocalAccountService.instance.init();
  await LocalPreferencesService.instance.init();
  CurriculumService.instance.debugResetForRestart();
  await CurriculumService.instance.init();
  await StreakService.instance.init();
  await MascotFuelService.instance.init();
  await _service.init();
}

ContinueLearningCheckpoint _started(String id) => ContinueLearningCheckpoint(
      schemaVersion: 1,
      checkpointId: id,
      learnerScopeId: _service.currentLearnerScopeId,
      activityType: ContinueLearningActivityType.practiceSession,
      contentVersion: 'ks3',
      curriculumLevel: 'KS3',
      topicId: _topic,
      currentStep: 1,
      totalSteps: _ids.length,
      startedAtUtc: DateTime.utc(2026, 1, 1),
      updatedAtUtc: DateTime.utc(2026, 1, 1),
      resumeCount: 0,
      restorationPayload: PracticeSessionRestorationPayload(
        questionIds: _ids,
        selectedIndices: const [0],
      ).toJson(),
    );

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

Future<ResolvedPracticeResume> _resolve(WidgetTester t) async =>
    (await t.runAsync(() => _service.previewPracticeResume()))!;

Future<T> _io<T>(WidgetTester t, Future<T> Function() f) async =>
    (await t.runAsync(f)) as T;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    for (final stage in PackRegistryService.practiceStages) {
      await JsonlPackLoader.instance
          .load(await PackRegistryService.instance.forStage(stage));
    }
    await TopicCatalogService().load();
    final records = await JsonlPackLoader.instance
        .load(await PackRegistryService.instance.forStage('KS3'));
    _ids = records
        .where((r) => r['topicId'] == _topic)
        .take(3)
        .map((r) => r['id'] as String)
        .toList();
    expect(_ids, hasLength(3));
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'onboarding_user_type': 'parent',
      'active_learner_id': _a,
      'selected_curriculum': 'ks2',
      'learner_profiles': jsonEncode([
        {'id': _a, 'name': 'A synthetic'},
        {'id': _b, 'name': 'B synthetic'},
      ]),
    });
    await _init();
  });

  tearDown(() {
    _service.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
  });

  testWidgets(
      'unfinished -> save and exit -> parent view -> resume -> complete, '
      'with learner isolation', (t) async {
    // 1-2. Learner A has an unfinished session with one submitted answer.
    await _io(t, () => _service.saveCheckpoint(_started('mi15.a.session')));
    final first = await _resolve(t);
    await t.pumpWidget(_app(PracticeScreen(resumeFrom: first)));
    await _settle(t);
    expect(find.text(_l10n.practiceQuestionOf(2)), findsOneWidget);
    final q2Correct = first.questions[1].correctIndex;
    await _tap(t, find.byKey(Key('practiceOption$q2Correct')));
    await _tap(t, find.text(_l10n.practiceCheckAnswer));

    // 3. Save & Exit.
    await _tap(t, find.text(_l10n.practiceExit));
    await _tap(t, find.text(_l10n.practiceSaveExit));

    // 4. Parent-facing contract: correct learner, two of three answers.
    final pausedA = (await _io(t, () => _parentUnfinished(_a)))!;
    expect(pausedA.learnerScopeId, _scope(_a));
    expect(pausedA.checkpointId, 'mi15.a.session');
    expect(pausedA.currentStep, 2);
    expect(pausedA.totalSteps, 3);
    expect(pausedA.curriculumLevel, 'KS3');
    expect(pausedA.topicId, _topic);
    expect(pausedA.restorationPayload['selectedIndices'], [0, q2Correct]);
    expect(await _io(t, () => _parentUnfinished(_b)), isNull);
    expect(await _io(t, () => _scopedHistory(_a)), isEmpty,
        reason: 'an unfinished session is not a completed one');

    // 5. Resume the original session (same identity, order and answers).
    await t.pumpWidget(const SizedBox.shrink());
    _service.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
    await _io(t, _init);
    final resumed = await _resolve(t);
    expect(resumed.questions.map((q) => q.id), _ids);
    expect(resumed.selectedIndices, [0, q2Correct]);
    expect(resumed.answerChecked, isTrue);
    await t.pumpWidget(_app(PracticeScreen(resumeFrom: resumed)));
    await _settle(t);
    expect(find.text(_l10n.practiceQuestionOf(2)), findsOneWidget);
    expect(find.text(_l10n.practiceCheckAnswer), findsNothing,
        reason: 'a checked answer cannot be submitted again');

    // 6-7. Additional answer: progress advances, never duplicates/regresses.
    await _tap(t, find.text(_l10n.practiceNextQuestion));
    expect(find.text(_l10n.practiceQuestionOf(3)), findsOneWidget);
    await _tap(t, find.byKey(const Key('practiceOption0')));
    await _tap(t, find.text(_l10n.practiceCheckAnswer));
    final live = (await _io(t, () => _parentUnfinished(_a)))!;
    expect(live.checkpointId, 'mi15.a.session');
    expect(live.currentStep, 3);
    expect(live.currentStep, greaterThanOrEqualTo(pausedA.currentStep));
    expect(live.restorationPayload['selectedIndices'], [0, q2Correct, 0]);
    expect(await _io(t, () => _scopedHistory(_a)), isEmpty);

    // 8. Complete (a repeated Finish must not record twice).
    final finish = find.text(_l10n.practiceFinishSession);
    await t.ensureVisible(finish);
    await t.tap(finish);
    await t.tap(finish, warnIfMissed: false);
    await _settle(t);

    // 9. Unfinished indicator disappears; exactly one completed result.
    expect(await _io(t, () => _parentUnfinished(_a)), isNull);
    final doneA = await _io(t, () => _scopedHistory(_a));
    expect(doneA, hasLength(1));
    expect(doneA.single.sessionId, 'mi15.a.session');
    expect(doneA.single.stage, 'KS3');
    expect(
        doneA.single.questions.map((q) => q.selectedIndex), [0, q2Correct, 0]);
    final incorrect = doneA.single.questions
        .where((q) => q.selectedIndex != q.correctIndex)
        .length;
    final suggested = const ParentReportService()
        .drillSuggestions(doneA)
        .values
        .fold<int>(0, (a, b) => a + b);
    expect(suggested, incorrect,
        reason: 'parent drill counts derive from the recorded answers only');
    await t.pumpWidget(_app(const ContinueLearningCard()));
    await _settle(t);
    expect(find.byKey(const ValueKey('homeResumeAction')), findsNothing);
    expect(find.text(_l10n.homeContinueNoSession), findsOneWidget);

    // 10. Switch to B: isolated, and B's own session never touches A.
    await t
        .runAsync(() => LearnerProfilesService.instance.setActiveLearner(_b));
    await _settle(t);
    expect(find.byKey(const ValueKey('homeResumeAction')), findsNothing);
    expect(await _io(t, () => _parentUnfinished(_b)), isNull);
    expect(await _io(t, () => _scopedHistory(_b)), isEmpty);
    await _io(t, () => _service.saveCheckpoint(_started('mi15.b.session')));
    final pausedB = (await _io(t, () => _parentUnfinished(_b)))!;
    expect(pausedB.learnerScopeId, _scope(_b));
    expect(pausedB.currentStep, 1);
    expect(await _io(t, () => _parentUnfinished(_a)), isNull);
    expect(await _io(t, () => _scopedHistory(_a)), hasLength(1));
    await t
        .runAsync(() => LearnerProfilesService.instance.setActiveLearner(_a));
    await _settle(t);
    expect(_service.currentCheckpoint, isNull,
        reason: "A's completed session stays completed; B's is not shown");
  });

  test('legacy history is preserved but withheld; checkpoints remain readable',
      () async {
    final prefs = await SharedPreferences.getInstance();
    // A pre-MI-14 history record: no sessionId or learnerScopeId.
    await prefs.setString(
        'practice_session_history',
        jsonEncode([
          {
            'stage': 'KS3',
            'completedAt': '2026-01-01T00:00:00.000Z',
            'questions': [],
          }
        ]));
    final history = await SessionHistoryService.instance.load();
    expect(history, isEmpty);
    expect(
        jsonDecode(prefs.getString('practice_session_history')!), hasLength(1));
    expect(await _scopedHistory(_a), isEmpty,
        reason: 'legacy records are never attributed to a learner');
    // A pre-MI-14 checkpoint payload: no answerChecked flag.
    final legacy = _started('mi15.legacy').toJson();
    (legacy['restorationPayload'] as Map).remove('answerChecked');
    await prefs.setString(
        'continue_learning_checkpoint_v1_${_scope(_a)}', jsonEncode(legacy));
    final parsed = await _parentUnfinished(_a);
    expect(parsed, isNotNull);
    expect(parsed!.currentStep, 1);
    expect(
        PracticeSessionRestorationPayload.tryDecode(parsed.restorationPayload)!
            .answerChecked,
        isFalse);
  });

  test('ParentReportService input is limited to the active learner', () async {
    for (final (learner, id) in [(_a, 'x.a'), (_b, 'x.b')]) {
      await SessionHistoryService.instance.add(PracticeSessionResult(
        stage: 'KS3',
        sessionId: id,
        learnerScopeId: _scope(learner),
        completedAt: DateTime.utc(2026),
        questions: const [],
      ));
    }
    // Both learners' results are in the single history list that the
    // Family/Parent screens load; only the MI-14 fields allow scoping.
    expect(await SessionHistoryService.instance.load(), hasLength(1));
    expect(await _scopedHistory(_a), hasLength(1));
    expect(await _scopedHistory(_b), hasLength(1));
  });
}
