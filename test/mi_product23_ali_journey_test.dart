import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_shared_models/question_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/app/reading_size_text_scaler.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/graph_question.dart';
import 'package:unified_math_tutor/screens/practice/practice_screen.dart';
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
import 'package:unified_math_tutor/services/practice_pack_question_mapper.dart';
import 'package:unified_math_tutor/services/session_history_service.dart';
import 'package:unified_math_tutor/services/streak_service.dart';
import 'package:unified_math_tutor/services/topic_catalog_service.dart';
import 'package:unified_math_tutor/shared/math_notation_formatter.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

/// MI-PRODUCT-23 acceptance through the real app router: practise →
/// evidence-based recommendation → open the recommended Topic Drill → its
/// answers update the next recommendation. Plus save/resume, Back,
/// fail-closed routing, learner isolation, themes and 200% text.

final service = ContinueLearningService.instance;
final l10n = lookupAppLocalizations(const Locale('en'));
late List<QuestionItem> ks3Fractions;
late String fractionsTitle;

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

Future<void> settle(WidgetTester t) async {
  await t.pump();
  for (var i = 0; i < 10; i++) {
    await t
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump();
  }
  await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, Finder f) async {
  expect(f, findsOneWidget);
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  expect(f.hitTestable(), findsOneWidget, reason: 'must be tappable');
  await t.tap(f);
  await settle(t);
}

Future<void> pumpRouter(WidgetTester t, String location,
    {Object? extra}) async {
  appRouter.go(location, extra: extra);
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
}

Map<String, dynamic> drill(String topicId, String nonce) => {
      'topicId': topicId,
      'stage': 'KS3',
      'autoStartTopicDrill': true,
      'hubNavNonce': nonce,
    };

/// Answers the question on screen deliberately right or wrong. The pack
/// answer key is looked up from the displayed stem (options are not
/// shuffled), so the evidence each test produces is deterministic.
Future<void> answer(WidgetTester t, {required bool correct}) async {
  final shown = ks3Fractions.where((q) =>
      find.text(MathNotationFormatter.format(q.question)).evaluate().isNotEmpty);
  expect(shown, hasLength(1), reason: 'exactly one known question on screen');
  final q = shown.single;
  final index =
      correct ? q.correctIndex : (q.correctIndex + 1) % q.options.length;
  await tap(t, find.byKey(Key('practiceOption$index')));
  await tap(t, find.text(l10n.practiceCheckAnswer));
  final finish = find.text(l10n.practiceFinishSession);
  await tap(t,
      finish.evaluate().isNotEmpty ? finish : find.text(l10n.practiceNextQuestion));
}

Future<void> answerUntilSummary(WidgetTester t, {required bool correct}) async {
  for (var i = 0; i < 30; i++) {
    if (find.text(l10n.practiceSummaryTitle).evaluate().isNotEmpty) return;
    await answer(t, correct: correct);
  }
  fail('session did not finish');
}

Future<List<PracticeSessionResult>> history(WidgetTester t) async =>
    (await t.runAsync(() => SessionHistoryService.instance.load()))!;

Future<AliRecommendation> expected(WidgetTester t) async => (await t.runAsync(
    () => AliLearningRecommendationService.instance.recommendFor(
        learnerScopeId: service.currentLearnerScopeId,
        currentStage: 'KS3')))!;

Future<String> titleOf(WidgetTester t, String topicId) async =>
    (await t.runAsync(() =>
            TopicCatalogService.instance.byId(topicId, const Locale('en'))))!
        .title;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final stage in PackRegistryService.practiceStages) {
      await JsonlPackLoader.instance
          .load(await PackRegistryService.instance.forStage(stage));
    }
    await TopicCatalogService.instance.load();
    final records = await JsonlPackLoader.instance
        .load(await PackRegistryService.instance.forStage('KS3'));
    ks3Fractions = [
      for (final r in records)
        if (r['topicId'] == 'fractions') questionFromPackJson(r)
    ];
    expect(ks3Fractions, isNotEmpty);
    fractionsTitle = (await TopicCatalogService.instance
            .byId('fractions', const Locale('en')))
        .title;
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'onboarding_user_type': 'parent',
      'active_learner_id': 'mi23_a',
      'selected_curriculum': 'ks3',
      'learner_profiles': jsonEncode([
        {'id': 'mi23_a', 'name': 'A synthetic'},
        {'id': 'mi23_b', 'name': 'B synthetic'}
      ]),
    });
    PackageInfo.setMockInitialValues(
        appName: 'Math Intelligence',
        packageName: 'test',
        version: '1.0.0',
        buildNumber: '1',
        buildSignature: '');
    await init();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    service.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
  });

  testWidgets(
      'practise → recommendation → open drill → progress updates the next '
      'recommendation', (t) async {
    t.view.physicalSize = const Size(412, 915);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final scopeA = service.currentLearnerScopeId;

    // 1. Real practice: a KS3 fractions Topic Drill, every answer wrong.
    await pumpRouter(t, '/practice', extra: drill('fractions', 'mi23-1'));
    expect(find.text(l10n.practiceQuestionOf(1)), findsWidgets);
    await answerUntilSummary(t, correct: false);

    final first = await history(t);
    expect(first, hasLength(1));
    final answered = first.single.questions.length;
    expect(first.single.learnerScopeId, scopeA);
    expect(first.single.questions.map((q) => q.topicId).toSet(), {'fractions'},
        reason: 'every answer carries its exact topic tag');
    expect(first.single.questions.every((q) => q.questionId != null), isTrue);
    // MI-PRODUCT-23A: a 0% session is not praised.
    expect(find.text(l10n.practiceSummaryEncouragementLow), findsOneWidget);
    expect(find.text(l10n.practiceSummaryEncouragement), findsNothing);
    expect(find.text(l10n.practiceSummaryEncouragementFull), findsNothing);

    // 2. Evidence-based recommendation with its reason and action.
    expect(find.byKey(const Key('aliRecommendationCard')), findsOneWidget);
    expect(find.text(l10n.aliRecommendationTitle), findsOneWidget);
    expect(find.text(l10n.aliRecommendationPractiseHeading(fractionsTitle)),
        findsOneWidget);
    expect(
        find.text(l10n.aliRecommendationPractiseReason(
            0, answered.clamp(0, 10), fractionsTitle)),
        findsOneWidget);
    expect(find.text(l10n.aliRecommendationBasis), findsOneWidget);
    expect(find.text(l10n.aliRecommendationStartAction(fractionsTitle)),
        findsOneWidget);

    // 3. The action opens the real Topic Drill, already started.
    await tap(t, find.byKey(const Key('aliRecommendationStart')));
    final screen = t.widget<PracticeScreen>(find.byType(PracticeScreen));
    expect((screen.selectedTopicId, screen.initialStage,
        screen.autoStartTopicDrill), ('fractions', 'KS3', true));
    expect(find.text(l10n.practiceQuestionOf(1)), findsWidgets);

    // 4. Its outcome is recorded and changes the next recommendation.
    await answerUntilSummary(t, correct: true);
    final second = await history(t);
    expect(second, hasLength(2));
    expect(find.text(l10n.practiceSummaryEncouragementFull), findsOneWidget);
    expect(find.text(l10n.practiceSummaryEncouragementLow), findsNothing);
    expect(second.first.questions.every((q) => q.topicId == 'fractions'),
        isTrue);
    final next = await expected(t);
    expect(next.topicId, isNot('fractions'),
        reason: 'the latest fractions answers are now all correct');
    expect(find.text(l10n.aliRecommendationPractiseHeading(fractionsTitle)),
        findsNothing);
    if (next.hasAction) {
      final nextTitle = await titleOf(t, next.topicId!);
      expect(
          find.text(next.kind == AliRecommendationKind.tryNewTopic
              ? l10n.aliRecommendationTryHeading(nextTitle)
              : l10n.aliRecommendationPractiseHeading(nextTitle)),
          findsOneWidget);
    }

    // Learner isolation: learner B sees none of A's evidence.
    await t.runAsync(
        () => LearnerProfilesService.instance.setActiveLearner('mi23_b'));
    await settle(t);
    final scopeB = service.currentLearnerScopeId;
    expect(scopeB, isNot(scopeA));
    final forB = await t.runAsync(() => AliLearningRecommendationService
        .instance
        .recommendFor(learnerScopeId: scopeB, currentStage: 'KS3'));
    expect(forB!.kind, AliRecommendationKind.needMoreEvidence);
    expect(t.takeException(), isNull);
  });

  testWidgets('system Back and Close from the summary return to setup',
      (t) async {
    t.view.physicalSize = const Size(412, 915);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await pumpRouter(t, '/practice', extra: drill('fractions', 'mi23-2a'));
    await answerUntilSummary(t, correct: false);
    expect(find.byKey(const Key('aliRecommendationCard')), findsOneWidget);
    expect(await t.binding.handlePopRoute(), isTrue,
        reason: 'the summary handles system Back itself');
    await settle(t);
    expect(find.text(l10n.practiceSummaryTitle), findsNothing);
    expect(find.byKey(const Key('aliRecommendationCard')), findsNothing);

    await pumpRouter(t, '/practice', extra: drill('fractions', 'mi23-2b'));
    await answerUntilSummary(t, correct: false);
    await tap(t, find.text(l10n.practiceSummaryClose));
    expect(find.byKey(const Key('aliRecommendationCard')), findsNothing);
    expect(find.text(l10n.practiceSummaryTitle), findsNothing);
    expect(await history(t), hasLength(2));
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'save and resume inside a recommended drill keeps every answer\'s '
      'topic evidence', (t) async {
    t.view.physicalSize = const Size(412, 915);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await pumpRouter(t, '/practice', extra: drill('fractions', 'mi23-3'));
    await answer(t, correct: false);
    expect(find.text(l10n.practiceQuestionOf(2)), findsWidgets);

    // System Back → Save & exit.
    await t.binding.handlePopRoute();
    await settle(t);
    await tap(t, find.text(l10n.practiceSaveExit));
    expect(service.currentCheckpoint?.topicId, 'fractions');
    expect(service.currentCheckpoint?.curriculumLevel, 'KS3');

    final resume = (await t.runAsync(() => service.previewPracticeResume()))!;
    await pumpRouter(t, '/practice', extra: resume);
    expect(find.text(l10n.practiceQuestionOf(2)), findsWidgets);
    await answerUntilSummary(t, correct: false);

    final recorded = await history(t);
    expect(recorded, hasLength(1));
    expect(recorded.single.questions.map((q) => q.topicId).toSet(),
        {'fractions'},
        reason: 'the answer given before Save & exit keeps its topic too');
    expect(find.text(l10n.aliRecommendationPractiseHeading(fractionsTitle)),
        findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('an unavailable recommended route fails closed', (t) async {
    t.view.physicalSize = const Size(412, 915);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    // KS3 geometry has no Topic Drill in the curriculum manifest.
    await pumpRouter(t, '/practice',
        extra: drill('geometry_measures', 'mi23-4'));
    expect(find.text(l10n.practiceQuestionOf(1)), findsNothing);
    expect(find.text(l10n.practiceCheckAnswer), findsNothing);
    expect(await history(t), isEmpty);
    expect(t.takeException(), isNull);
  });

  for (final dark in const [false, true]) {
    for (final scale in const [1.0, 2.0]) {
      for (final (name, size) in const [
        ('Pixel 6a portrait', Size(412, 915)),
        ('Pixel 6a landscape', Size(915, 412)),
      ]) {
        testWidgets(
            'recommendation card: $name ${scale}x${dark ? ' dark' : ' light'}',
            (t) async {
          t.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          t.view.physicalSize = size;
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);

          final scope = service.currentLearnerScopeId;
          await t.runAsync(() => SessionHistoryService.instance.add(
                PracticeSessionResult(
                  stage: 'KS3',
                  sessionId: 'seed',
                  learnerScopeId: scope,
                  completedAt: DateTime.utc(2026, 12, 1),
                  questions: [
                    for (final q in ks3Fractions.take(4))
                      SessionQuestionResult(
                        question: q.question,
                        options: q.options,
                        correctIndex: q.correctIndex,
                        selectedIndex:
                            (q.correctIndex + 1) % q.options.length,
                        questionId: q.id,
                        topicId: 'fractions',
                      ),
                  ],
                ),
              ));
          final q = ks3Fractions.first;
          final resume = ResolvedPracticeResume(
            checkpointId: 'mi23_layout',
            learnerScopeId: scope,
            startedAtUtc: DateTime.utc(2026, 12, 2),
            resumeCount: 0,
            stage: 'KS3',
            topicId: 'fractions',
            questions: [q],
            graphsByQuestionId: const <String, GraphQuestion>{},
            topicIdsByQuestionId: {q.id: 'fractions'},
            currentStep: 0,
            selectedIndices: const [],
          );
          await t.pumpWidget(MaterialApp(
            theme: dark ? AppTheme.dark() : AppTheme.light(),
            builder: readingSizeAppBuilder,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: PracticeScreen(
                  key: ValueKey('$name-$scale-$dark'), resumeFrom: resume),
            ),
          ));
          await settle(t);
          await answer(t, correct: false);
          await settle(t);

          expect(find.text(l10n.practiceSummaryTitle), findsOneWidget);
          // MI-PRODUCT-23A: the headline is never broken mid-word or
          // clipped, at any text size; 0 of 1 correct gets the low copy.
          final headline = find
              .byKey(const ValueKey('practiceSummaryAccuracyHeadline'));
          final paragraph = t.renderObject<RenderParagraph>(find.descendant(
              of: headline, matching: find.byType(RichText)));
          expect(paragraph.didExceedMaxLines, isFalse);
          expect(t.getSize(headline).width, lessThanOrEqualTo(size.width));
          expect(find.text(l10n.practiceSummaryEncouragementLow),
              findsOneWidget);
          final start = find.byKey(const Key('aliRecommendationStart'));
          expect(
              find.text(l10n.aliRecommendationPractiseReason(
                  0, 5, fractionsTitle)),
              findsOneWidget);
          await t.ensureVisible(start);
          await t.pumpAndSettle();
          expect(start.hitTestable(), findsOneWidget);
          expect(t.getSize(start).height, greaterThanOrEqualTo(48));
          await t.ensureVisible(find.text(l10n.practiceSummaryClose));
          await t.pumpAndSettle();
          expect(find.text(l10n.practiceSummaryClose).hitTestable(),
              findsOneWidget);
          expect(t.takeException(), isNull);
        });
      }
    }
  }
}
