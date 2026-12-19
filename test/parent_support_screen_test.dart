import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/core/config/build_flags.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_progress.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_support.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_support_view.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_lab_storage.dart';
import 'package:unified_math_tutor/models/continue_learning_checkpoint.dart';
import 'package:unified_math_tutor/services/continue_learning_service.dart';
import 'package:unified_math_tutor/services/jsonl_pack_loader.dart';
import 'package:unified_math_tutor/services/pack_registry_service.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'parent_intelligence_screen_test.dart' as host;
import 'parent_maths_help_screen_test.dart' as help;
import 'parent_support_test.dart' as fixtures;

Map<String, Object> stored(SharedPreferences p) =>
    {for (final k in p.getKeys()) k: p.get(k)!};

Future<void> prepare() async {
  LessonProgressService.instance.resetForTests();
  ContinueLearningService.instance.resetForTests();
  LocalAccountScopeTokenStore.instance.resetForTests();
  SharedPreferences.setMockInitialValues({
    'learner_profiles': jsonEncode([
      {'id': 'synthetic-a', 'name': 'Ada synthetic'},
      {'id': 'synthetic-b', 'name': 'Ben synthetic'},
      {'id': 'family-profile', 'name': 'Unverified family'}
    ]),
    'active_learner_id': 'synthetic-a',
    'practice_session_history': 'legacy unowned must not be used',
    'cheat_sheet_history': 'legacy unowned must not be used',
  });
  await OnboardingProfileService.instance.init();
  await OnboardingProfileService.instance.setUserType('parent');
  await LearnerProfilesService.instance.init();
  await LocalAccountService.instance.init();
  final access = LocalPreferencesService.instance;
  await access.init();
  access.clearSessionAccess();
  await access.setParentToolsEnabled(true);
  await access.setParentPin('1234');
  access.unlockParentTools('1234');
}

Future<void> realCheckpoint(
    {String topic = 'algebra', String stage = 'KS3'}) async {
  final pack = await PackRegistryService.instance.forStage(stage);
  final rows = await JsonlPackLoader.instance.load(pack);
  final ids = rows
      // MI-PARENT-08: a guide-covered subtopic, not merely the topic tag.
      .where((r) =>
          r['topicId'] == topic && r['subtopicId'] == 'linear_equations_basic')
      .take(2)
      .map((r) => r['id'] as String)
      .toList();
  expect(ids.length, 2, reason: 'Use real current content identities');
  final service = ContinueLearningService.instance;
  await service.init();
  final c = ContinueLearningCheckpoint(
      schemaVersion: 1,
      checkpointId: 'real-synthetic-session',
      learnerScopeId: 'learner:synthetic-a',
      activityType: ContinueLearningActivityType.practiceSession,
      contentVersion: stage.toLowerCase(),
      curriculumLevel: stage,
      topicId: topic,
      currentStep: 1,
      totalSteps: 2,
      startedAtUtc: fixtures.now.subtract(const Duration(hours: 1)),
      updatedAtUtc: fixtures.now,
      resumeCount: 4,
      restorationPayload: {
        'questionIds': ids,
        'selectedIndices': [0],
        'answerChecked': true,
        'checkedFeedback': {'retain': true}
      });
  expect(await service.saveCheckpoint(c), isTrue);
  service
      .resetForTests(); // Parent must not rely on a live resume-service cache.
}

class ScopedSource implements ParentProgressSource {
  ScopedSource({this.kind = ParentEvidenceState.active});
  final ParentEvidenceState kind;
  @override
  Future<ParentProgressSnapshot> load(String id) async =>
      ParentProgressSnapshot(
          learnerId: id,
          support: fixtures.recommend(
              learner: id,
              cp: id != 'synthetic-a'
                  ? null
                  : fixtures.checkpoint(
                      age: kind == ParentEvidenceState.stale ? 31 : 0)));
}

// Asset-channel I/O must run outside the widget test's fake async clock.
class WidgetLocalSource implements ParentProgressSource {
  WidgetLocalSource(this.t);
  final WidgetTester t;
  Future<ParentProgressSnapshot>? pending;
  @override
  Future<ParentProgressSnapshot> load(String id) => pending = t
      .runAsync(
          () => LocalParentProgressSource(clock: () => fixtures.now).load(id))
      .then((result) => result!);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  if (!BuildFlags.parentIntelligencePilot) {
    testWidgets('support view refuses default-off, prod and UAT even with data',
        (t) async {
      await t.pumpWidget(MaterialApp(
          home: ParentSupportView(
              learnerId: 'synthetic-a',
              recommendation: fixtures.recommend(cp: fixtures.checkpoint()),
              onOpenGuide: (_) => fail('gate bypass'))));
      expect(find.text('What Your Child Is Learning'), findsNothing);
      expect(find.byKey(const Key('parentSupportOpenGuide')), findsNothing);
    });
    test(
        'local source cannot activate support under the compiled disabled gate',
        () async {
      SharedPreferences.setMockInitialValues({
        'continue_learning_checkpoint_v1_learner:synthetic-a':
            jsonEncode(fixtures.checkpoint())
      });
      final s = await LocalParentProgressSource(clock: () => fixtures.now)
          .load('synthetic-a');
      expect(s.support!.state, ParentEvidenceState.unavailable);
      expect(s.support!.guideId, isNull);
    });
    return;
  }
  setUp(prepare);
  setUpAll(() async {
    for (final font in [
      ('DMSans', 'assets/fonts/DMSans-Variable.ttf'),
      ('DMSerifDisplay', 'assets/fonts/DMSerifDisplay-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf')
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });
  tearDown(() {
    LessonProgressService.instance.resetForTests();
    ContinueLearningService.instance.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
  });
  test(
      'fresh dedicated lab offers active support; old ready data never upgraded',
      () async {
    SharedPreferences.setMockInitialValues({});
    LessonProgressService.instance.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
    await ParentLabStorage().prepare(nativePackageName: parentLabAppId);
    final prefs = await SharedPreferences.getInstance();
    final before = stored(prefs);
    final source = LocalParentProgressSource();
    final ada = await source.load('parent03_ada');
    final ben = await source.load('parent03_ben');
    // The host clock can give both seeded completions the same timestamp.
    // Tied latest sessions intentionally remain ambiguous, even for one topic.
    expect(ada.support!.state,
        isIn([ParentEvidenceState.completed, ParentEvidenceState.ambiguous]));
    expect(ben.support!.state, ParentEvidenceState.active);
    if (ada.support!.state == ParentEvidenceState.completed) {
      expect(ada.support!.topicId, 'ratio_proportion');
    } else {
      expect(ada.support!.guideId, isNull);
    }
    expect(ben.support!.topicId, 'ratio_proportion');
    expect(stored(prefs), before);
    const key = 'continue_learning_checkpoint_v1_learner:parent03_ben';
    final legacy = jsonDecode(prefs.getString(key)!) as Map<String, dynamic>;
    legacy['contentVersion'] = '1';
    await prefs.setString(key, jsonEncode(legacy));
    final readyBefore = stored(prefs);
    await ParentLabStorage().prepare(nativePackageName: parentLabAppId);
    expect((await source.load('parent03_ben')).support!.guideId, isNull);
    expect(stored(prefs), readyBefore);
  });
  test(
      'real current pack/checkpoint, cache restart and parent reads preserve every byte',
      () async {
    await realCheckpoint();
    final p = await SharedPreferences.getInstance();
    final before = stored(p);
    final source = LocalParentProgressSource(clock: () => fixtures.now);
    final a = await source.load('synthetic-a');
    final b = await source.load('synthetic-b');
    expect(a.support!.state, ParentEvidenceState.active);
    expect(a.support!.topicId, 'algebra');
    expect(b.support!.state, ParentEvidenceState.missing);
    expect(stored(p), before);
    final serial = LessonProgressService.instance.updateSerial.value;
    SharedPreferences.setMockInitialValues(before);
    final restarted = await LocalParentProgressSource(clock: () => fixtures.now)
        .load('synthetic-a');
    expect(restarted.support!.toJson(), a.support!.toJson());
    expect(stored(await SharedPreferences.getInstance()), before);
    expect(LessonProgressService.instance.updateSerial.value, serial);
  });
  test(
      'genuine completed lesson writer evidence resolves current catalogue read-only',
      () async {
    final writer = LessonProgressService.instance;
    await writer.init();
    final version = (await LessonCatalogService.instance
            .load('lc1_ks3_ratio_foundations', const Locale('en', 'GB')))
        .contentVersion;
    await writer.recordQuestionAnswered(
        lessonId: 'lc1_ks3_ratio_foundations',
        contentVersion: version,
        objectiveId: 'synthetic-only',
        contentRef: 'synthetic-ref',
        correct: false,
        sessionInstanceId: 'completed-real');
    await writer.recordPracticeSessionCompleted(
        lessonId: 'lc1_ks3_ratio_foundations',
        contentVersion: version,
        setId: 'synthetic-set',
        sessionIndex: 0,
        correctCount: 0,
        questionCount: 1,
        sessionInstanceId: 'completed-real');
    final p = await SharedPreferences.getInstance();
    final before = stored(p);
    final stamp = DateTime.parse((jsonDecode(
            p.getStringList('lesson_evidence_v1_learner:synthetic-a')!.last)
        as Map)['timestamp'] as String);
    final s =
        await LocalParentProgressSource(clock: () => stamp).load('synthetic-a');
    expect(s.support!.state, ParentEvidenceState.completed);
    expect(s.support!.topicId, 'ratio_proportion');
    expect(s.support!.sessionId, 'completed-real');
    expect(stored(p), before);
  });
  test(
      'corrupt persisted checkpoint remains stored, never quarantined by parent reader',
      () async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
        'continue_learning_checkpoint_v1_learner:synthetic-a', '{broken');
    final before = stored(p);
    final s = await LocalParentProgressSource(clock: () => fixtures.now)
        .load('synthetic-a');
    expect(s.support!.state, ParentEvidenceState.unavailable);
    expect(stored(p), before);
  });
  testWidgets(
      'real persistence opens existing guide, switch clears it and Back returns',
      (t) async {
    await t.runAsync(() async {
      await realCheckpoint();
      await LocalParentProgressSource(clock: () => fixtures.now)
          .load('synthetic-a');
    });
    final p = await SharedPreferences.getInstance();
    final before = stored(p);
    final source = WidgetLocalSource(t);
    await host.open(t, source: source);
    await help.chooseLearner(t, 'Ada synthetic');
    await source.pending;
    await t.pumpAndSettle();
    final link = find.byKey(const Key('parentSupportOpenGuide'));
    await help.reveal(t, link);
    await t.tap(link);
    await t.pumpAndSettle();
    expect(t.widget<Text>(find.byKey(const Key('parentHelpTitle'))).data,
        'Introductory algebra');
    await help.chooseLearner(t, 'Ben synthetic');
    await source.pending;
    await t.pumpAndSettle();
    expect(find.byKey(const Key('parentHelpTitle')), findsNothing);
    expect(find.byKey(const Key('parentSupportOpenGuide')), findsNothing);
    await t.ensureVisible(find.byType(BackButton));
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('Open developer workspace'), findsOneWidget);
    expect(stored(p), before);
  });
  testWidgets(
      'explicit unverified family selection never receives synthetic recommendation',
      (t) async {
    await host.open(t, source: ScopedSource());
    await help.chooseLearner(t, 'Unverified family');
    await t.pumpAndSettle();
    final state = find.byKey(const Key('parentSupportState'));
    await help.reveal(t, state);
    expect(t.widget<Text>(state).data, 'Evidence state: unavailable');
    expect(find.byKey(const Key('parentSupportOpenGuide')), findsNothing);
  });
  testWidgets('stale evidence has plain no-guide state', (t) async {
    await host.open(t, source: ScopedSource(kind: ParentEvidenceState.stale));
    await help.chooseLearner(t, 'Ada synthetic');
    await t.pumpAndSettle();
    final state = find.byKey(const Key('parentSupportState'));
    await help.reveal(t, state);
    expect(t.widget<Text>(state).data, 'Evidence state: stale');
    expect(find.byKey(const Key('parentSupportOpenGuide')), findsNothing);
  });
  for (final viewport in [
    (const Size(320, 640), 2.0),
    (const Size(915, 412), 2.0),
    (const Size(412, 915), 1.0)
  ]) {
    testWidgets(
        'all support controls reachable at ${viewport.$1} / ${viewport.$2}',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = viewport.$1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await host.open(t,
          source: ScopedSource(), scale: viewport.$2, mode: ThemeMode.dark);
      await help.chooseLearner(t, 'Ada synthetic');
      await t.pumpAndSettle();
      for (final heading in [
        'What Your Child Is Learning',
        'Why This Topic Is Shown',
        'How You Can Help Today',
        'Suggested Coaching Question',
        'Optional Home Maths Activity'
      ]) {
        await help.reveal(t, find.text(heading));
        expect(t.takeException(), isNull);
      }
      final activity = find.byKey(const Key('parentSupportActivity'));
      await help.reveal(t, activity);
      await t.tap(find.text('Optional Home Maths Activity'));
      await t.pumpAndSettle();
      final link = find.byKey(const Key('parentSupportOpenGuide'));
      await help.reveal(t, link);
      await t.tap(link);
      await t.pumpAndSettle();
      await help.reveal(t, find.byKey(const Key('parentHelpTitle')));
      expect(find.byKey(const Key('parentHelpTitle')), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.ensureVisible(find.byTooltip('Close Parent Intelligence'));
      await t.tap(find.byTooltip('Close Parent Intelligence'));
      await t.pumpAndSettle();
      expect(find.text('Open developer workspace'), findsOneWidget);
    });
  }
  testWidgets('role, tools and PIN gates refuse direct support view',
      (t) async {
    for (final boundary in ['role', 'tools', 'pin']) {
      if (boundary == 'role') {
        await OnboardingProfileService.instance.setUserType('student');
      }
      if (boundary == 'tools') {
        await LocalPreferencesService.instance.setParentToolsEnabled(false);
      }
      if (boundary == 'pin') {
        LocalPreferencesService.instance.clearSessionAccess();
      }
      await t.pumpWidget(MaterialApp(
          home: ParentSupportView(
              learnerId: 'synthetic-a',
              recommendation: fixtures.recommend(cp: fixtures.checkpoint()),
              onOpenGuide: (_) => fail('gate bypass'))));
      expect(find.text('What Your Child Is Learning'), findsNothing);
      await OnboardingProfileService.instance.setUserType('parent');
      await LocalPreferencesService.instance.setParentToolsEnabled(true);
      LocalPreferencesService.instance.unlockParentTools('1234');
    }
  });
}
