import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/continue_learning_checkpoint.dart';
import 'package:unified_math_tutor/models/continue_learning_resume_outcome.dart';
import 'package:unified_math_tutor/models/practice_session_restoration_payload.dart';
import 'package:unified_math_tutor/screens/home/home_shell.dart';
import 'package:unified_math_tutor/screens/practice/practice_screen.dart';
import 'package:unified_math_tutor/services/continue_learning_destination_resolver.dart';
import 'package:unified_math_tutor/services/continue_learning_service.dart';
import 'package:unified_math_tutor/services/curriculum_service.dart';
import 'package:unified_math_tutor/services/jsonl_pack_loader.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/mascot_fuel_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'package:unified_math_tutor/services/pack_registry_service.dart';
import 'package:unified_math_tutor/services/session_history_service.dart';
import 'package:unified_math_tutor/services/streak_service.dart';
import 'package:unified_math_tutor/services/topic_catalog_service.dart';

final service = ContinueLearningService.instance;
late List<String> ids;
late String topic;
final l10n = lookupAppLocalizations(const Locale('en'));
const _resume = ValueKey('homeResumeAction');

Future<void> init() async {
  await OnboardingProfileService.instance.init();
  await LearnerProfilesService.instance.init();
  await LocalAccountService.instance.init();
  await LocalPreferencesService.instance.init();
  CurriculumService.instance.debugResetForRestart();
  await CurriculumService.instance.init();
  await StreakService.instance.init();
  await MascotFuelService.instance.init();
  await service.init();
}

ContinueLearningCheckpoint checkpoint(
        {int step = 1, bool checked = false, String id = 'mi14.session'}) =>
    ContinueLearningCheckpoint(
      schemaVersion: 1,
      checkpointId: id,
      learnerScopeId: service.currentLearnerScopeId,
      activityType: ContinueLearningActivityType.practiceSession,
      contentVersion: 'ks3',
      curriculumLevel: 'KS3',
      topicId: topic,
      currentStep: step,
      totalSteps: ids.length,
      startedAtUtc: DateTime.utc(2026, 1, 1),
      updatedAtUtc: DateTime.utc(2026, 1, 1),
      resumeCount: 0,
      restorationPayload: PracticeSessionRestorationPayload(
              questionIds: ids,
              selectedIndices: List.filled(step, 0),
              answerChecked: checked)
          .toJson(),
    );
Widget app(Widget home) => MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: home),
    );
Future<void> settle(WidgetTester t) async {
  await t.pump();
  for (var i = 0; i < 8; i++) {
    await t
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
    await t.pump();
  }
  await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.tap(f);
  await settle(t);
}

Future<ResolvedPracticeResume> resolve(WidgetTester t) async =>
    (await t.runAsync(() => service.previewPracticeResume()))!;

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
    final selected =
        records.where((r) => r['topicId'] == 'algebra').take(3).toList();
    expect(selected, hasLength(3));
    topic = 'algebra';
    ids = selected.map((r) => r['id'] as String).toList().reversed.toList();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'onboarding_user_type': 'parent',
      'active_learner_id': 'mi14_a',
      'selected_curriculum': 'ks2',
      'learner_profiles': jsonEncode([
        {'id': 'mi14_a', 'name': 'A synthetic'},
        {'id': 'mi14_b', 'name': 'B synthetic'}
      ]),
    });
    await init();
  });
  tearDown(() {
    service.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
  });

  test('legacy checkpoint preserves order, topic, answers and position',
      () async {
    await service.saveCheckpoint(checkpoint());
    final result = await service.previewPracticeResume();
    expect(result!.questions.map((q) => q.id), ids);
    expect(result.stage, 'KS3');
    expect(result.topicId, topic);
    expect(result.selectedIndices, [0]);
    expect(result.currentStep, 1);
    expect(result.learnerScopeId, 'learner:mi14_a');
  });
  for (final variant in [
    'missing',
    'duplicate',
    'bad-answer',
    'content-version',
    'completed',
    'bad-flag'
  ]) {
    test('refuses $variant without a replacement session', () async {
      final cp = checkpoint();
      final json = cp.toJson();
      final payload = Map<String, Object?>.from(cp.restorationPayload);
      switch (variant) {
        case 'missing':
          payload['questionIds'] = ['missing', ...ids.skip(1)];
        case 'duplicate':
          payload['questionIds'] = [ids.first, ids.first, ids.last];
        case 'bad-answer':
          payload['selectedIndices'] = [999];
        case 'content-version':
          json['contentVersion'] = 'future';
        case 'completed':
          json['currentStep'] = ids.length;
          payload['selectedIndices'] = List.filled(ids.length, 0);
        case 'bad-flag':
          payload['answerChecked'] = 'true';
      }
      json['restorationPayload'] = payload;
      await service.saveCheckpoint(ContinueLearningCheckpoint.tryDecode(json)!);
      expect(await service.previewPracticeResume(), isNull);
      expect(await service.attemptResumePracticeSession(),
          isA<ContinueLearningResumeUnavailable>());
      expect(service.currentCheckpoint, isNull);
      expect(await SessionHistoryService.instance.load(), isEmpty);
    });
  }
  test('refuses topic metadata inconsistent with the saved questions',
      () async {
    final json = checkpoint().toJson()..['topicId'] = 'geometry_measures';
    await service.saveCheckpoint(ContinueLearningCheckpoint.tryDecode(json)!);
    expect(await service.previewPracticeResume(), isNull);
  });
  test('A to B to A during async resolution rejects stale handoff', () async {
    await service.saveCheckpoint(checkpoint());
    final pending = service.attemptResumePracticeSession();
    await LearnerProfilesService.instance.setActiveLearner('mi14_b');
    await LearnerProfilesService.instance.setActiveLearner('mi14_a');
    expect(await pending, isA<ContinueLearningResumeNone>());
    expect(service.currentCheckpoint!.checkpointId, 'mi14.session');
  });
  test(
      'completion identity is idempotent and stale completed checkpoint cannot resume',
      () async {
    final cp = checkpoint();
    final result = PracticeSessionResult(
        stage: 'KS3',
        sessionId: cp.checkpointId,
        learnerScopeId: cp.learnerScopeId,
        completedAt: DateTime.utc(2026),
        questions: const []);
    await SessionHistoryService.instance.add(result);
    await SessionHistoryService.instance.add(result);
    expect(await SessionHistoryService.instance.load(), hasLength(1));
    await service.saveCheckpoint(cp);
    expect(await service.previewPracticeResume(), isNull);
  });
  test('completed identity from A never suppresses B with the same opaque ID',
      () async {
    final a = checkpoint();
    await SessionHistoryService.instance.add(PracticeSessionResult(
        stage: 'KS3',
        sessionId: a.checkpointId,
        learnerScopeId: a.learnerScopeId,
        completedAt: DateTime.utc(2026),
        questions: const []));
    await LearnerProfilesService.instance.setActiveLearner('mi14_b');
    await service.saveCheckpoint(checkpoint());
    final resumed = await service.previewPracticeResume();
    expect(resumed, isNotNull);
    expect(resumed!.learnerScopeId, 'learner:mi14_b');
  });
  testWidgets('incompatible session has an honest error and no Resume',
      (t) async {
    final cp = checkpoint();
    await service.saveCheckpoint(cp.copyWith(restorationPayload: {
      'questionIds': ['missing', ...ids.skip(1)],
      'selectedIndices': [0],
    }));
    await t.pumpWidget(app(const ContinueLearningCard()));
    await settle(t);
    expect(find.text(l10n.homeResumeUnavailable), findsOneWidget);
    expect(find.byKey(_resume), findsNothing);
    expect(find.byType(PracticeScreen), findsNothing);
    await t.runAsync(
        () => LearnerProfilesService.instance.setActiveLearner('mi14_b'));
    await settle(t);
    expect(find.text(l10n.homeContinueNoSession), findsOneWidget);
    expect(find.byKey(const ValueKey('homeContinueTopicStage')), findsNothing);
  });
  testWidgets('real route rejects a resolved session from another profile',
      (t) async {
    await service.saveCheckpoint(checkpoint());
    final stale = await resolve(t);
    await t.runAsync(
        () => LearnerProfilesService.instance.setActiveLearner('mi14_b'));
    appRouter.go('/practice', extra: stale);
    await t.pumpWidget(MaterialApp.router(
        routerConfig: appRouter,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate
        ],
        supportedLocales: AppLocalizations.supportedLocales));
    await settle(t);
    expect(find.text(l10n.homeResumeUnavailable), findsOneWidget);
    expect(find.byType(PracticeScreen), findsNothing);
    expect(service.currentCheckpoint, isNull);
  });
  testWidgets('empty and corrupt storage never offer Resume', (t) async {
    await t.pumpWidget(app(const ContinueLearningCard()));
    await settle(t);
    expect(find.byKey(_resume), findsNothing);
    expect(find.text(l10n.homeContinueNoSession), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'continue_learning_checkpoint_v1_${service.currentLearnerScopeId}',
        '{broken');
    await service.refreshForScopeChange();
    await settle(t);
    expect(find.byKey(_resume), findsNothing);
    expect(await SessionHistoryService.instance.load(), isEmpty);
  });
  for (final size in [const Size(412, 915), const Size(915, 412)]) {
    testWidgets('Home Resume keyboard usable at 200 percent $size', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await service.saveCheckpoint(checkpoint());
      final router = GoRouter(routes: [
        GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(
                body: SingleChildScrollView(child: ContinueLearningCard()))),
        GoRoute(
            path: '/practice',
            builder: (_, s) => Scaffold(
                body:
                    Text((s.extra as ResolvedPracticeResume).questions[1].id)))
      ]);
      addTearDown(router.dispose);
      await t.pumpWidget(MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate
          ],
          supportedLocales: AppLocalizations.supportedLocales));
      await settle(t);
      expect(t.takeException(), isNull);
      expect(find.textContaining('KS3'), findsWidgets);
      final button = find.byKey(_resume);
      await t.ensureVisible(button);
      Focus.of(t.element(find.text(l10n.homeResumeAction))).requestFocus();
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(t);
      expect(find.text(ids[1]), findsOneWidget);
    });
  }
  testWidgets(
      'real router resume, checked answer pause, cold restart, cancel, complete once',
      (t) async {
    await service.saveCheckpoint(checkpoint());
    appRouter.go('/home');
    await t.pumpWidget(MaterialApp.router(
        routerConfig: appRouter,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate
        ],
        supportedLocales: AppLocalizations.supportedLocales));
    await settle(t);
    expect(find.text('KS3 · Algebra'), findsOneWidget);
    final correctChoice = (await resolve(t)).questions[1].correctIndex;
    await tap(t, find.byKey(_resume));
    expect(find.text(l10n.practiceQuestionOf(2)), findsOneWidget);
    await tap(t, find.byKey(Key('practiceOption$correctChoice')));
    final check = t
        .widget<FilledButton>(
            find.widgetWithText(FilledButton, l10n.practiceCheckAnswer))
        .onPressed!;
    final missionBefore = MascotFuelService.instance.dailyMissionProgress.value;
    check();
    check(); // A stale callback cannot submit the same answer twice.
    await settle(t);
    expect(MascotFuelService.instance.dailyMissionProgress.value,
        missionBefore + 1);
    final saved = service.currentCheckpoint!;
    expect(saved.currentStep, 2);
    expect(saved.topicId, topic);
    expect(saved.restorationPayload['answerChecked'], true);
    final fuel = MascotFuelService.instance.fuel.value;
    await tap(t, find.text(l10n.practiceExit));
    await tap(t, find.text(l10n.commonCancel));
    expect(service.currentCheckpoint!.restorationPayload['selectedIndices'],
        [0, correctChoice]);
    await tap(t, find.text(l10n.practiceExit));
    await tap(t, find.text(l10n.practiceSaveExit));
    appRouter.go('/home');
    await settle(t);
    expect(find.text(l10n.homeContinueSessionProgress('KS3', 2, 3)),
        findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    service.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
    await init();
    final resumed = await resolve(t);
    expect(resumed.questions.map((q) => q.id), ids);
    expect(resumed.currentStep, 1);
    expect(resumed.answerChecked, true);
    await t.pumpWidget(app(PracticeScreen(resumeFrom: resumed)));
    await settle(t);
    expect(find.text(l10n.practiceQuestionOf(2)), findsOneWidget);
    expect(find.text(l10n.practiceCheckAnswer), findsNothing);
    expect(MascotFuelService.instance.fuel.value, fuel);
    expect(await SessionHistoryService.instance.load(), isEmpty);
    await tap(t, find.text(l10n.practiceNextQuestion));
    expect(service.currentCheckpoint!.topicId, topic);
    expect(find.text(l10n.practiceQuestionOf(3)), findsOneWidget);
    await tap(t, find.byKey(const Key('practiceOption0')));
    await tap(t, find.text(l10n.practiceCheckAnswer));
    // Cold restart from the final feedback must preserve Finish, not index past the list.
    await t.pumpWidget(const SizedBox.shrink());
    service.resetForTests();
    await service.init();
    final finalResume = await resolve(t);
    expect(finalResume.currentStep, 2);
    expect(finalResume.answerChecked, true);
    await t.pumpWidget(app(PracticeScreen(resumeFrom: finalResume)));
    await settle(t);
    final finish = find.text(l10n.practiceFinishSession);
    await t.ensureVisible(finish);
    await t.tap(finish);
    await t.tap(finish, warnIfMissed: false);
    await settle(t);
    final history =
        await t.runAsync(() => SessionHistoryService.instance.load());
    expect(history, hasLength(1));
    expect(history!.single.questions.map((q) => q.selectedIndex),
        [0, correctChoice, 0]);
    expect(history.single.sessionId, saved.checkpointId);
    expect(service.currentCheckpoint, isNull);
    await t.pumpWidget(app(const ContinueLearningCard()));
    await settle(t);
    expect(find.byKey(_resume), findsNothing);
  });
  testWidgets('profile switch clears visible session and cannot overwrite B',
      (t) async {
    await service.saveCheckpoint(checkpoint());
    final old = await resolve(t);
    await t.pumpWidget(app(PracticeScreen(resumeFrom: old)));
    await settle(t);
    await t.runAsync(
        () => LearnerProfilesService.instance.setActiveLearner('mi14_b'));
    await settle(t);
    expect(find.text(l10n.practiceQuestionOf(2)), findsNothing);
    expect(service.currentCheckpoint, isNull);
    await t.runAsync(() => service.saveCheckpoint(checkpoint(id: 'mi14.b')));
    await settle(t);
    expect(service.currentCheckpoint!.checkpointId, 'mi14.b');
    await t.runAsync(
        () => LearnerProfilesService.instance.setActiveLearner('mi14_a'));
    await settle(t);
    expect(service.currentCheckpoint!.checkpointId, 'mi14.session');
  });
}
