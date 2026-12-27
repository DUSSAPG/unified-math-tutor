import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/services/ali_learning_recommendation.dart';
import 'package:unified_math_tutor/services/curriculum_manifest_service.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'package:unified_math_tutor/services/session_history_service.dart';

/// MI-PRODUCT-23: deterministic ALI next-step rules and the evidence they
/// may use. See lib/services/ali_learning_recommendation.dart.

typedef A = ({String? topic, String? id, bool correct});

A ans(String? topic, bool correct, {String? id}) =>
    (topic: topic, id: id, correct: correct);

int _seq = 0;

/// MI-DEVICE-12: with MI-PRODUCT-22 integrated, history reads return only the
/// active registered learner's records, so fixtures that store learner:a/b/c
/// evidence run as a parent with those learners, learner a active.
Future<void> asParentWithLearnerA() async {
  SharedPreferences.setMockInitialValues({
    'onboarding_user_type': 'parent',
    'active_learner_id': 'a',
    'learner_profiles': jsonEncode([
      {'id': 'a', 'name': 'A synthetic'},
      {'id': 'b', 'name': 'B synthetic'},
      {'id': 'c', 'name': 'C synthetic'},
    ]),
  });
  await OnboardingProfileService.instance.init();
  await LearnerProfilesService.instance.init();
  await LocalAccountService.instance.init();
}

PracticeSessionResult session(
  List<A> answers, {
  String stage = 'KS3',
  String? scope = 'device-guest',
  int minute = 0,
  String? sessionId,
}) =>
    PracticeSessionResult(
      stage: stage,
      sessionId: sessionId ?? 's${_seq++}',
      learnerScopeId: scope,
      completedAt: DateTime.utc(2026, 12, 1, 9, minute),
      questions: [
        for (final a in answers)
          SessionQuestionResult(
            question: 'q',
            options: const ['a', 'b', 'c', 'd'],
            correctIndex: 0,
            selectedIndex: a.correct ? 0 : 1,
            topicId: a.topic,
            questionId: a.id,
          ),
      ],
    );

List<A> many(String topic, int right, int wrong) => [
      for (var i = 0; i < right; i++) ans(topic, true),
      for (var i = 0; i < wrong; i++) ans(topic, false),
    ];

Future<bool> allAvailable(String stage, String topicId) async => true;

Future<AliRecommendation> run(
  List<PracticeSessionResult> history, {
  String stage = 'KS3',
  List<String> topics = const ['number_place_value', 'fractions', 'algebra'],
  AliTopicDrillAvailability? available,
  List<String>? checks,
}) =>
    recommendAliNextStep(
      scopedHistory: history,
      currentStage: stage,
      manifestTopicsForStage: topics,
      isTopicDrillAvailable: (s, t) async {
        checks?.add('$s::$t');
        return (available ?? allAvailable)(s, t);
      },
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('answer patterns', () {
    test('mostly incorrect topic is recommended with its exact evidence',
        () async {
      final r = await run([session(many('fractions', 1, 3))]);
      expect(r.kind, AliRecommendationKind.practiseTopic);
      expect((r.stage, r.topicId), ('KS3', 'fractions'));
      expect((r.evidence!.correct, r.evidence!.answered), (1, 4));
      expect(r.hasAction, isTrue);
    });

    test('70% or better is not flagged; exactly below 70% is', () async {
      final atTarget = await run([session(many('fractions', 7, 3))]);
      expect(atTarget.kind, isNot(AliRecommendationKind.practiseTopic));
      final below = await run([session(many('fractions', 6, 4))]);
      expect(below.kind, AliRecommendationKind.practiseTopic);
    });

    test('all correct leads to the next untried available topic', () async {
      final r = await run([session(many('number_place_value', 5, 0))]);
      expect(r.kind, AliRecommendationKind.tryNewTopic);
      expect(r.topicId, 'fractions', reason: 'manifest order, skip practised');
      expect(r.evidence, isNull);
    });

    test('all topics practised and on target is on track with no action',
        () async {
      final r = await run([
        session([
          ...many('number_place_value', 4, 0),
          ...many('fractions', 4, 0),
          ...many('algebra', 4, 0),
        ])
      ]);
      expect(r.kind, AliRecommendationKind.onTrack);
      expect(r.hasAction, isFalse);
    });
  });

  group('sparse evidence', () {
    test('no history needs more evidence and offers no action', () async {
      final r = await run(const []);
      expect(r.kind, AliRecommendationKind.needMoreEvidence);
      expect(r.hasAction, isFalse);
    });

    test('two wrong answers are not enough to flag a topic', () async {
      final r = await run([session(many('fractions', 0, 2))]);
      expect(r.kind, AliRecommendationKind.needMoreEvidence);
    });

    test('untagged answers are never guessed into a topic', () async {
      final r = await run([session(many('fractions', 0, 0)..addAll([
            for (var i = 0; i < 10; i++) ans(null, false),
          ]))]);
      expect(r.kind, AliRecommendationKind.needMoreEvidence);
      expect(aliTopicEvidence([session([ans(null, false)])]), isEmpty);
    });
  });

  group('repeated mistakes and ranking', () {
    test('mistakes across sessions outrank a lower single-session score',
        () async {
      final r = await run([
        session(many('algebra', 1, 4), minute: 5),
        session(many('fractions', 1, 1), minute: 4),
        session(many('fractions', 1, 1), minute: 3),
      ]);
      // algebra 1/5 (one session) vs fractions 2/4 (mistakes in two).
      expect(r.topicId, 'fractions');
      expect(r.evidence!.mistakesRepeated, isTrue);
      expect(r.evidence!.sessionsWithMistakes, 2);
    });

    test('the same question missed twice counts as a repeated mistake', () {
      final e = aliTopicEvidence([
        session([
          ans('fractions', false, id: 'q1'),
          ans('fractions', false, id: 'q1'),
          ans('fractions', true, id: 'q2'),
        ])
      ]).single;
      expect(e.sessionsWithMistakes, 1);
      expect(e.repeatedQuestionMistake, isTrue);
      expect(e.mistakesRepeated, isTrue);
    });

    test('otherwise lowest accuracy wins, ties broken deterministically',
        () async {
      final history = [
        session([...many('algebra', 1, 3), ...many('fractions', 2, 2)])
      ];
      expect((await run(history)).topicId, 'algebra');
      final tie = [
        session([...many('fractions', 1, 3), ...many('algebra', 1, 3)])
      ];
      final first = await run(tie);
      final second = await run(List.of(tie.reversed));
      expect(first.topicId, 'algebra');
      expect(second.topicId, first.topicId);
    });

    test('stages are separate evidence', () async {
      final r = await run([
        session(many('fractions', 0, 4), stage: 'KS2'),
        session(many('fractions', 4, 0), stage: 'KS3'),
      ]);
      expect((r.stage, r.topicId), ('KS2', 'fractions'));
    });
  });

  group('available and unavailable routes', () {
    test('an unavailable drill is skipped for the next weak topic', () async {
      final checks = <String>[];
      final r = await run(
        [session([...many('fractions', 0, 4), ...many('algebra', 1, 3)])],
        available: (s, t) async => t != 'fractions',
        checks: checks,
      );
      expect(r.topicId, 'algebra');
      expect(checks.first, 'KS3::fractions');
    });

    test('nothing available yields no action at all', () async {
      final r = await run([session(many('fractions', 0, 4))],
          available: (s, t) async => false);
      expect(r.kind, AliRecommendationKind.onTrack);
      expect(r.hasAction, isFalse);
    });

    test('a new-topic suggestion also requires an available drill', () async {
      final r = await run([session(many('number_place_value', 4, 0))],
          available: (s, t) async => t == 'algebra');
      expect((r.kind, r.topicId),
          (AliRecommendationKind.tryNewTopic, 'algebra'));
    });
  });

  group('progress updates the next recommendation', () {
    test('only the latest 10 answers per topic count', () async {
      final before = await run([session(many('fractions', 0, 10), minute: 1)]);
      expect(before.topicId, 'fractions');
      final after = await run([
        session(many('fractions', 10, 0), minute: 2),
        session(many('fractions', 0, 10), minute: 1),
      ]);
      expect(after.kind, AliRecommendationKind.tryNewTopic);
      expect(after.topicId, isNot('fractions'));
    });

    test('partial improvement keeps the topic but updates its evidence',
        () async {
      final r = await run([
        session(many('fractions', 3, 2), minute: 2),
        session(many('fractions', 0, 10), minute: 1),
      ]);
      expect(r.topicId, 'fractions');
      expect((r.evidence!.correct, r.evidence!.answered), (3, 10));
    });
  });

  group('history model and learner isolation', () {
    setUp(asParentWithLearnerA);

    test('new fields round-trip and legacy records decode as null', () {
      const q = SessionQuestionResult(
          question: 'q',
          options: ['a'],
          correctIndex: 0,
          selectedIndex: 0,
          questionId: 'id1',
          topicId: 'fractions');
      final back = SessionQuestionResult.fromJson(q.toJson());
      expect((back.questionId, back.topicId), ('id1', 'fractions'));
      final legacy = SessionQuestionResult.fromJson(const {
        'question': 'q',
        'options': ['a'],
        'correctIndex': 0,
        'selectedIndex': 0,
      });
      expect((legacy.questionId, legacy.topicId), (null, null));
      const untagged = SessionQuestionResult(
          question: 'q', options: ['a'], correctIndex: 0, selectedIndex: 0);
      expect(untagged.toJson().containsKey('topicId'), isFalse);
      expect(
          SessionQuestionResult.fromJson(
              {...untagged.toJson(), 'topicId': '  '}).topicId,
          isNull);
    });

    test('scoped load excludes other learners and legacy unscoped records',
        () async {
      final h = SessionHistoryService.instance;
      await h.add(session(many('fractions', 0, 4), scope: 'learner:a'));
      await h.add(session(many('algebra', 0, 4), scope: 'learner:b'));
      await h.add(session(many('decimals', 0, 4), scope: null));
      final a = await h.loadForLearnerScope('learner:a');
      expect(a.map((s) => s.learnerScopeId), ['learner:a']);
      expect(await h.loadForLearnerScope('device-guest'), isEmpty);
    });

    test('the service recommends from the active learner only', () async {
      final h = SessionHistoryService.instance;
      await h.add(session(many('fractions', 0, 4), scope: 'learner:a'));
      await h.add(session(many('algebra', 0, 4), scope: 'learner:b'));
      final svc = AliLearningRecommendationService(
          isTopicDrillAvailable: allAvailable);
      final a = await svc.recommendFor(
          learnerScopeId: 'learner:a', currentStage: 'KS3');
      await LearnerProfilesService.instance.setActiveLearner('b');
      final b = await svc.recommendFor(
          learnerScopeId: 'learner:b', currentStage: 'KS3');
      await LearnerProfilesService.instance.setActiveLearner('c');
      final c = await svc.recommendFor(
          learnerScopeId: 'learner:c', currentStage: 'KS3');
      expect(a.topicId, 'fractions');
      expect(b.topicId, 'algebra');
      expect(c.kind, AliRecommendationKind.needMoreEvidence);
    });
  });

  group('real curriculum manifest and resolver', () {
    setUp(() async {
      await asParentWithLearnerA();
      CurriculumManifestService.instance.resetForTests();
    });

    test('a weak available KS3 topic routes to its real Topic Drill',
        () async {
      await SessionHistoryService.instance
          .add(session(many('fractions', 0, 4), scope: 'learner:a'));
      final r = await AliLearningRecommendationService().recommendFor(
          learnerScopeId: 'learner:a', currentStage: 'KS3');
      expect((r.kind, r.stage, r.topicId),
          (AliRecommendationKind.practiseTopic, 'KS3', 'fractions'));
    });

    test('a weak topic with no KS3 drill (geometry) is never offered',
        () async {
      await SessionHistoryService.instance.add(session(
          [...many('geometry_measures', 0, 4), ...many('fractions', 3, 1)],
          scope: 'learner:a'));
      final r = await AliLearningRecommendationService().recommendFor(
          learnerScopeId: 'learner:a', currentStage: 'KS3');
      expect(r.topicId, isNot('geometry_measures'));
      expect(r.kind, AliRecommendationKind.tryNewTopic);
    });

    test('new-topic suggestions follow manifest order among real drills',
        () async {
      final manifest = await CurriculumManifestService.instance.load();
      final ready = [
        for (final r in manifest.records.values)
          if (r.stage == 'KS3' && r.topicDrillReady) r.topicId
      ];
      expect(ready, isNotEmpty);
      await SessionHistoryService.instance
          .add(session(many(ready.first, 5, 0), scope: 'learner:a'));
      final r = await AliLearningRecommendationService().recommendFor(
          learnerScopeId: 'learner:a', currentStage: 'KS3');
      expect(r.kind, AliRecommendationKind.tryNewTopic);
      expect(ready.indexOf(r.topicId!), greaterThan(0));
    });
  });
}
