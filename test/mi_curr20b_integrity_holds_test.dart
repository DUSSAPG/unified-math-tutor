import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/core/integrity_holds/mi_curr20_hold_selectors.g.dart';
import 'package:unified_math_tutor/core/integrity_holds/question_integrity_holds.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/continue_learning_checkpoint.dart';
import 'package:unified_math_tutor/models/continue_learning_resume_outcome.dart';
import 'package:unified_math_tutor/models/pack_quarantine_diagnostic.dart';
import 'package:unified_math_tutor/models/practice_session_restoration_payload.dart';
import 'package:unified_math_tutor/screens/home/home_shell.dart';
import 'package:unified_math_tutor/services/ali_learning_recommendation.dart';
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
import 'package:unified_math_tutor/services/practice_availability_resolver.dart';
import 'package:unified_math_tutor/services/session_history_service.dart';
import 'package:unified_math_tutor/services/streak_service.dart';
import 'package:unified_math_tutor/services/topic_catalog_service.dart';

/// MI-CURR-20B: the MI-CURR-20A question-integrity holds, enforced by exact
/// identity against the real bundled packs and the real services.
const _assets = <String, int>{
  'assets/packs/en-GB/KS4_merged_deduped.jsonl': 36,
  'assets/packs/en-GB/KS5_merged_deduped.jsonl': 32,
  'assets/packs/de-CH/KS4_merged_deduped.jsonl': 36,
  'assets/packs/de-CH/KS5_merged_deduped.jsonl': 32,
  'assets/packs/fr-CH/KS4_merged_deduped.jsonl': 36,
  'assets/packs/fr-CH/KS5_merged_deduped.jsonl': 32,
  'assets/packs/it-CH/KS4_merged_deduped.jsonl': 36,
  'assets/packs/it-CH/KS5_merged_deduped.jsonl': 32,
  'assets/packs/en-GB/ALL_merged_deduped.jsonl': 68,
};

final service = ContinueLearningService.instance;
final l10n = lookupAppLocalizations(const Locale('en'));
late Map<String, dynamic> holdList;

/// Raw rows of a bundled asset, keyed by id (bypasses the loader).
Future<Map<String, Map<String, dynamic>>> rawRows(String path) async {
  final raw = await rootBundle.loadString(path);
  return {
    for (final line in raw.split('\n'))
      if (line.trim().isNotEmpty)
        (jsonDecode(line) as Map<String, dynamic>)['id'] as String:
            jsonDecode(line) as Map<String, dynamic>,
  };
}

PackEntry entryFor(String path) => PackEntry(
    id: path.contains('/ALL_')
        ? 'all'
        : path.contains('KS4')
            ? 'ks4'
            : 'ks5',
    path: path);

Set<String> heldIds(String stage) => {
      for (final s in miCurr20HoldSelectors)
        if (s.scored && s.stage == stage) s.questionId
    };

Future<void> initServices() async {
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

ContinueLearningCheckpoint checkpoint(List<String> ids, String stage,
        {int step = 1, String id = 'mi20b.session'}) =>
    ContinueLearningCheckpoint(
      schemaVersion: 1,
      checkpointId: id,
      learnerScopeId: service.currentLearnerScopeId,
      activityType: ContinueLearningActivityType.practiceSession,
      contentVersion: stage.toLowerCase(),
      curriculumLevel: stage,
      topicId: null,
      currentStep: step,
      totalSteps: ids.length,
      startedAtUtc: DateTime.utc(2026, 1, 1),
      updatedAtUtc: DateTime.utc(2026, 1, 1),
      resumeCount: 0,
      restorationPayload: PracticeSessionRestorationPayload(
              questionIds: ids,
              selectedIndices: List.filled(step, 0),
              answerChecked: false)
          .toJson(),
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

Widget app(Widget home) => MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: home)),
    );

late List<String> ks4Served;
late String ks4Held;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    holdList = jsonDecode(
            File('tool/integrity_holds/mi_curr20b_hold_list.json')
                .readAsStringSync())
        as Map<String, dynamic>;
    for (final stage in PackRegistryService.practiceStages) {
      await JsonlPackLoader.instance
          .load(await PackRegistryService.instance.forStage(stage));
    }
    await TopicCatalogService().load();
    final ks4 = await JsonlPackLoader.instance
        .load(await PackRegistryService.instance.forStage('KS4'));
    ks4Served = ks4.take(3).map((r) => r['id'] as String).toList();
    ks4Held = heldIds('KS4').first;
  });

  group('exact identities', () {
    test('generated constant matches the reviewed hold list', () {
      expect(miCurr20LogicalHoldCount, 68);
      expect(miCurr20ExactSelectorCount, 340);
      expect(miCurr20HoldSelectors, hasLength(340));
      expect(miCurr20HoldListSha256, holdList['hold_list_sha256']);
      expect(miCurr20SourceManifestSha256,
          holdList['source']['manifest_sha256']);
      expect(holdList['answer_keys_modified'], false);
      expect(holdList['learner_history_modified'], false);
      expect(holdList['educational_acceptance'], 'NO-GO');
      expect(holdList['public_release'], 'NO-GO');
      expect(
          (holdList['holds'] as List)
              .every((h) => (h as Map)['review_state'] == 'PENDING'),
          isTrue);
    });

    test('no duplicated identity; every hold is in every locale variant', () {
      final keys = <String>{};
      for (final s in miCurr20HoldSelectors) {
        expect(keys.add('${s.assetPath}|${s.questionId}'), isTrue,
            reason: 'duplicate ${s.assetPath} ${s.questionId}');
      }
      final perAsset = <String, int>{};
      for (final s in miCurr20HoldSelectors) {
        perAsset.update(s.assetPath, (n) => n + 1, ifAbsent: () => 1);
      }
      expect(perAsset, _assets);
      expect(heldIds('KS4'), hasLength(36));
      expect(heldIds('KS5'), hasLength(32));
      expect(heldIds('KS2'), isEmpty);
      expect(heldIds('KS3'), isEmpty);
    });

    test(
        'every selector names exactly one bundled row at its pinned line; '
        'answer keys are untouched', () async {
      for (final path in _assets.keys) {
        final raw = await rootBundle.loadString(path);
        final lines =
            raw.split('\n').where((l) => l.trim().isNotEmpty).toList();
        for (final s in miCurr20HoldSelectors.where((s) => s.assetPath == path)) {
          final matches = [
            for (var i = 0; i < lines.length; i++)
              if ((jsonDecode(lines[i]) as Map)['id'] == s.questionId) i + 1
          ];
          expect(matches, [s.sourceLine], reason: '$path ${s.questionId}');
          final row = jsonDecode(lines[s.sourceLine - 1]) as Map;
          expect(row.containsKey('answer_index') || row.containsKey('correct_index'),
              isTrue);
        }
      }
    });
  });

  group('question availability', () {
    for (final entry in _assets.entries) {
      test('loader excludes exactly the held rows of ${entry.key}', () async {
        final rows = await JsonlPackLoader.instance.load(entryFor(entry.key));
        final diagnostics = JsonlPackLoader.instance
            .quarantineFor(entry.key)
            .where((d) => d.reason == QuarantineReason.integrityHold)
            .toList();
        expect(diagnostics, hasLength(entry.value));
        final held = QuestionIntegrityHolds.heldIdsForAsset(entry.key);
        expect(diagnostics.map((d) => d.rawId).toSet(), held);
        expect(rows.where((r) => held.contains(r['id'])), isEmpty);
      });
    }

    test('default English stage pools match MI-CURR-20A expectations',
        () async {
      final expected = (holdList['expected_default_en']
          as Map<String, dynamic>)['stage_pools'] as Map<String, dynamic>;
      for (final stage in ['KS2', 'KS3', 'KS4', 'KS5']) {
        final pack = await PackRegistryService.instance.forStage(stage);
        final rows = await JsonlPackLoader.instance.load(pack);
        final want = expected[stage] as Map<String, dynamic>;
        expect(pack.path, want['asset_path']);
        expect(rows, hasLength(want['after']), reason: stage);
        expect(JsonlPackLoader.instance.quarantineFor(pack.path),
            hasLength((want['raw'] as int) - (want['after'] as int)),
            reason: stage);
      }
    });

    test(
        'topic pools match MI-CURR-20A; no configuration becomes unfillable',
        () async {
      final expected = (holdList['expected_default_en']
          as Map<String, dynamic>)['topic_pools'] as List;
      expect(
          (holdList['expected_default_en'] as Map)[
              'newly_unfillable_context_count_variants'],
          isEmpty);
      final counts = <String, int>{};
      for (final stage in ['KS2', 'KS3', 'KS4', 'KS5']) {
        final rows = await JsonlPackLoader.instance
            .load(await PackRegistryService.instance.forStage(stage));
        for (final r in rows) {
          final topic = r['topicId'];
          if (topic is String) {
            counts.update('$stage::$topic', (n) => n + 1, ifAbsent: () => 1);
          }
        }
      }
      for (final t in expected.cast<Map<String, dynamic>>()) {
        final key = '${t['stage']}::${t['topic']}';
        expect(counts[key] ?? 0, t['after'], reason: key);
        for (final size in [10, 20, 30]) {
          if ((t['before'] as int) >= size) {
            expect(t['after'] as int, greaterThanOrEqualTo(size), reason: key);
          }
        }
      }
    });

    test('Quick Start and Topic Drill never offer a held question', () async {
      for (final stage in ['KS4', 'KS5']) {
        final quick = await PracticeAvailabilityResolver.resolveQuickStart(stage);
        expect(quick, isA<PracticeLoadReady>());
        final ids = (quick as PracticeLoadReady).records.map((r) => r['id']);
        expect(ids.where((id) => heldIds(stage).contains(id)), isEmpty);
      }
      final ks4Raw = await rawRows('assets/packs/en-GB/KS4_merged_deduped.jsonl');
      final topics = {
        for (final id in heldIds('KS4'))
          if (ks4Raw[id]!['topicId'] is String) ks4Raw[id]!['topicId'] as String
      };
      for (final topic in topics) {
        final drill =
            await PracticeAvailabilityResolver.resolveTopicDrill('KS4', topic);
        if (drill is PracticeLoadReady) {
          expect(drill.records.where((r) => heldIds('KS4').contains(r['id'])),
              isEmpty);
          expect(drill.records, isNotEmpty);
        }
      }
    });

    test('packs without holds are returned unchanged', () async {
      final pack = await PackRegistryService.instance.forId('build_confidence');
      final raw = await rootBundle.loadString(pack.path);
      final rows = await JsonlPackLoader.instance.load(pack);
      expect(rows, hasLength(raw.split('\n').where((l) => l.trim().isNotEmpty).length));
      expect(JsonlPackLoader.instance.quarantineFor(pack.path), isEmpty);
    });
  });

  group('saved sessions and profile ownership', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'onboarding_user_type': 'parent',
        'active_learner_id': 'mi20b_a',
        'selected_curriculum': 'ks4',
        'learner_profiles': jsonEncode([
          {'id': 'mi20b_a', 'name': 'A synthetic'},
          {'id': 'mi20b_b', 'name': 'B synthetic'}
        ]),
      });
      await initServices();
    });
    tearDown(() {
      service.resetForTests();
      LocalAccountScopeTokenStore.instance.resetForTests();
    });

    Future<Map<String, Object?>> prefsSnapshot() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      return {for (final k in prefs.getKeys()) k: prefs.get(k)};
    }

    test(
        'a session paused on a held question is kept byte-for-byte, never '
        'replaced or restarted', () async {
      final ids = [ks4Served[0], ks4Held, ks4Served[1]];
      final cp = checkpoint(ids, 'KS4', step: 2);
      await service.saveCheckpoint(cp);
      expect(ContinueLearningDestinationResolver.referencesIntegrityHold(cp),
          isTrue);
      expect(service.currentCheckpointReferencesIntegrityHold, isTrue);
      final before = await prefsSnapshot();
      expect(await service.previewPracticeResume(), isNull);
      final outcome = await service.attemptResumePracticeSession();
      expect(outcome, isA<ContinueLearningResumeOnHold>());
      expect(await prefsSnapshot(), before);
      expect(service.currentCheckpoint!.checkpointId, cp.checkpointId);
      expect(service.currentCheckpoint!.restorationPayload,
          cp.restorationPayload);
      expect(await SessionHistoryService.instance.load(), isEmpty);
    });

    test('an unrelated stale checkpoint keeps the existing fail-closed rule',
        () async {
      final cp = checkpoint([ks4Served[0], 'ks4_missing_question_id'], 'KS4');
      await service.saveCheckpoint(cp);
      expect(ContinueLearningDestinationResolver.referencesIntegrityHold(cp),
          isFalse);
      expect(await service.attemptResumePracticeSession(),
          isA<ContinueLearningResumeUnavailable>());
      expect(service.currentCheckpoint, isNull);
    });

    test('a checkpoint with only served questions still resumes', () async {
      await service.saveCheckpoint(checkpoint(ks4Served, 'KS4'));
      final outcome = await service.attemptResumePracticeSession();
      expect(outcome, isA<ContinueLearningResumeAvailable>());
      expect(
          (outcome as ContinueLearningResumeAvailable)
              .resume
              .questions
              .map((q) => q.id),
          ks4Served);
    });

    test(
        'holds read no learner data: each profile keeps its own checkpoint '
        'and history untouched', () async {
      final cpA = checkpoint([ks4Held, ks4Served[0]], 'KS4', id: 'mi20b.a');
      await service.saveCheckpoint(cpA);
      final scopeA = service.currentLearnerScopeId;
      await SessionHistoryService.instance.add(PracticeSessionResult(
        stage: 'KS4',
        sessionId: 'mi20b.history.a',
        learnerScopeId: scopeA,
        completedAt: DateTime.utc(2026, 2, 1),
        questions: [
          SessionQuestionResult(
              question: 'Q',
              options: const ['1', '2'],
              correctIndex: 0,
              selectedIndex: 1,
              questionId: ks4Held,
              topicId: 'held_topic'),
        ],
      ));
      await LearnerProfilesService.instance.setActiveLearner('mi20b_b');
      await service.refreshForScopeChange();
      expect(service.currentCheckpoint, isNull);
      final cpB = checkpoint(ks4Served, 'KS4', id: 'mi20b.b');
      await service.saveCheckpoint(cpB);
      expect(await service.attemptResumePracticeSession(),
          isA<ContinueLearningResumeAvailable>());
      final snapshot = await prefsSnapshot();
      await LearnerProfilesService.instance.setActiveLearner('mi20b_a');
      await service.refreshForScopeChange();
      expect(await service.attemptResumePracticeSession(),
          isA<ContinueLearningResumeOnHold>());
      expect(service.currentCheckpoint!.checkpointId, 'mi20b.a');
      final after = await prefsSnapshot();
      expect(after['practice_session_history'],
          snapshot['practice_session_history']);
      for (final key in snapshot.keys
          .where((k) => k.startsWith('continue_learning_checkpoint'))) {
        expect(after[key], snapshot[key], reason: key);
      }
      final history = await SessionHistoryService.instance.load();
      expect(history.single.questions.single.questionId, ks4Held);
      expect(history.single.questions.single.selectedIndex, 1);
    });
  });

  group('ALI compatibility', () {
    PracticeSessionResult session(String id, List<(String, bool)> answers,
            {String stage = 'KS4'}) =>
        PracticeSessionResult(
          stage: stage,
          sessionId: id,
          learnerScopeId: 'learner:x',
          completedAt: DateTime.utc(2026, 3, int.parse(id.substring(1))),
          questions: [
            for (final (qid, ok) in answers)
              SessionQuestionResult(
                  question: 'Q',
                  options: const ['a', 'b'],
                  correctIndex: 0,
                  selectedIndex: ok ? 0 : 1,
                  questionId: qid,
                  topicId: 'algebra'),
          ],
        );

    test('answers to held questions are not used as evidence', () {
      final held = heldIds('KS4').take(3).toList();
      final evidence = aliTopicEvidence([
        session('s1', [for (final h in held) (h, false)]),
      ]);
      expect(evidence, isEmpty);
    });

    test('served answers keep counting; held ones never fill the window', () {
      final held = heldIds('KS4').take(2).toList();
      final evidence = aliTopicEvidence([
        session('s2', [
          (held[0], false),
          ('ks4_served_a', true),
          (held[1], false),
          ('ks4_served_b', false),
          ('ks4_served_c', true),
        ]),
      ]);
      expect(evidence, hasLength(1));
      expect(evidence.single.answered, 3);
      expect(evidence.single.correct, 2);
      expect(evidence.single.repeatedQuestionMistake, isFalse);
    });

    test('hold lookup is stage-exact: a KS4 id under KS5 is not held', () {
      final id = heldIds('KS4').first;
      expect(QuestionIntegrityHolds.isHeldQuestion('KS4', id), isTrue);
      expect(QuestionIntegrityHolds.isHeldQuestion('ks4', id), isTrue);
      expect(QuestionIntegrityHolds.isHeldQuestion('KS5', id), isFalse);
      expect(QuestionIntegrityHolds.isHeldQuestion('KS4', null), isFalse);
      final evidence = aliTopicEvidence([
        session('s3', [(id, false), ('x', false), ('y', false)],
            stage: 'KS5'),
      ]);
      expect(evidence.single.answered, 3);
    });

    test('a learner whose only mistakes were on held questions is not '
        'sent to remedial practice by them', () async {
      final held = heldIds('KS4').take(3).toList();
      final rec = await recommendAliNextStep(
        scopedHistory: [
          session('s4', [for (final h in held) (h, false)]),
          session('s5', [for (final h in held) (h, false)]),
        ],
        currentStage: 'KS4',
        manifestTopicsForStage: const ['algebra'],
        isTopicDrillAvailable: (_, __) async => true,
      );
      expect(rec.kind, isNot(AliRecommendationKind.practiseTopic));
    });
  });

  group('Home copy', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'onboarding_user_type': 'parent',
        'active_learner_id': 'mi20b_a',
        'selected_curriculum': 'ks4',
        'learner_profiles': jsonEncode([
          {'id': 'mi20b_a', 'name': 'A synthetic'},
        ]),
      });
      await initServices();
    });
    tearDown(() {
      service.resetForTests();
      LocalAccountScopeTokenStore.instance.resetForTests();
    });

    testWidgets('a held session says so, offers no Resume, and is kept',
        (t) async {
      final cp = checkpoint([ks4Served[0], ks4Held], 'KS4');
      await t.runAsync(() => service.saveCheckpoint(cp));
      await t.pumpWidget(app(const ContinueLearningCard()));
      await settle(t);
      expect(find.byKey(const ValueKey('homeResumeOnHold')), findsOneWidget);
      expect(find.text(l10n.homeResumeOnHold), findsOneWidget);
      expect(find.byKey(const ValueKey('homeResumeAction')), findsNothing);
      expect(service.currentCheckpoint!.checkpointId, cp.checkpointId);
    });

    testWidgets('an unrelated stale session keeps the generic copy',
        (t) async {
      await t.runAsync(() => service.saveCheckpoint(
          checkpoint([ks4Served[0], 'ks4_missing_question_id'], 'KS4')));
      await t.pumpWidget(app(const ContinueLearningCard()));
      await settle(t);
      expect(find.byKey(const ValueKey('homeResumeUnavailable')),
          findsOneWidget);
      expect(find.text(l10n.homeResumeOnHold), findsNothing);
    });
  });
}
