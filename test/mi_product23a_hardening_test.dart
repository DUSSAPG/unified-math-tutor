import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/screens/family_studio/family_progress_snapshot_screen.dart';
import 'package:unified_math_tutor/screens/family_studio/what_your_child_is_learning_screen.dart';
import 'package:unified_math_tutor/screens/journey/journey_screen.dart';
import 'package:unified_math_tutor/screens/practice/practice_screen.dart';
import 'package:unified_math_tutor/screens/settings/parent_cheat_sheet_screen.dart';
import 'package:unified_math_tutor/services/continue_learning_service.dart';
import 'package:unified_math_tutor/services/current_learner_session_history.dart';
import 'package:unified_math_tutor/services/curriculum_service.dart';
import 'package:unified_math_tutor/services/family_activity_catalog_service.dart';
import 'package:unified_math_tutor/services/interactive_labs_progress_service.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/mascot_fuel_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'package:unified_math_tutor/services/session_history_service.dart';
import 'package:unified_math_tutor/services/streak_service.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

/// MI-PRODUCT-23A: summary feedback bands, and learner isolation of every
/// progress view that reads practice history (Journey, Family progress,
/// "What your child is learning", Parent cheat sheet).

final service = ContinueLearningService.instance;

const topicA = 'MI23A learner A topic';
const topicB = 'MI23A learner B topic';
const topicLegacy = 'MI23A legacy topic';

PracticeSessionResult session(String? scope, String topic, int count) =>
    PracticeSessionResult(
      stage: 'KS3',
      sessionId: 'mi23a-$topic',
      learnerScopeId: scope,
      completedAt: DateTime.now(),
      questions: [
        for (var i = 0; i < count; i++)
          SessionQuestionResult(
            question: '$topic question $i',
            options: const ['1', '2'],
            correctIndex: 0,
            selectedIndex: 1,
            topic: topic,
          ),
      ],
    );

Future<void> settle(WidgetTester t) async {
  await t.pump();
  // Real asset loads (e.g. the family activity catalogue) finish only in
  // runAsync; wait for the loading spinner to go, failing loudly if not.
  for (var i = 0; i < 200; i++) {
    await t
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump();
    if (i >= 10 &&
        find.byType(CircularProgressIndicator).evaluate().isEmpty) {
      break;
    }
  }
  expect(find.byType(CircularProgressIndicator), findsNothing,
      reason: 'screen finished loading');
  await t.pumpAndSettle();
}

Future<void> pumpScreen(WidgetTester t, Widget screen) async {
  await t.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: screen),
  ));
  await settle(t);
}

/// Finds [text] anywhere on screen, including inside a joined list such as
/// "Topic A, Topic B".
Finder mentions(String text) => find.byWidgetPredicate((w) =>
    (w is Text && (w.data ?? w.textSpan?.toPlainText() ?? '').contains(text)) ||
    (w is RichText && w.text.toPlainText().contains(text)));

void expectOnlyLearnerA() {
  expect(mentions(topicA), findsWidgets);
  expect(mentions(topicB), findsNothing, reason: 'another learner');
  expect(mentions(topicLegacy), findsNothing, reason: 'unattributed legacy');
}

double journeyDailyGoal(WidgetTester t) =>
    t.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value!;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    // Preload outside fake async (rootBundle loads hang inside it).
    await FamilyActivityCatalogService.instance.all();
  });

  group('practice summary feedback band', () {
    test('0% and below half are low, never praised', () {
      expect(practiceSummaryBand(0, 10), PracticeSummaryBand.low);
      expect(practiceSummaryBand(0, 1), PracticeSummaryBand.low);
      expect(practiceSummaryBand(4, 10), PracticeSummaryBand.low);
    });
    test('half or more but not all is partial', () {
      expect(practiceSummaryBand(5, 10), PracticeSummaryBand.partial);
      expect(practiceSummaryBand(9, 10), PracticeSummaryBand.partial);
      expect(practiceSummaryBand(0, 0), PracticeSummaryBand.partial,
          reason: 'no questions: neither praise nor "not quite"');
    });
    test('every answer correct is full', () {
      expect(practiceSummaryBand(10, 10), PracticeSummaryBand.full);
      expect(practiceSummaryBand(1, 1), PracticeSummaryBand.full);
    });
    test('UK English copy matches its band', () {
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(l10n.practiceSummaryEncouragementLow, isNot(contains('Great')));
      expect(l10n.practiceSummaryEncouragementFull, contains('every question'));
    });
  });

  group('learner isolation of progress views', () {
    late String scopeA;
    late String scopeB;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'onboarding_user_type': 'parent',
        'active_learner_id': 'mi23a_a',
        'selected_curriculum': 'ks3',
        'parent_tools_enabled': true,
        'learner_profiles': jsonEncode([
          {'id': 'mi23a_a', 'name': 'A synthetic'},
          {'id': 'mi23a_b', 'name': 'B synthetic'}
        ]),
      });
      await OnboardingProfileService.instance.init();
      await LearnerProfilesService.instance.init();
      await LocalAccountService.instance.init();
      await LocalPreferencesService.instance.init();
      CurriculumService.instance.debugResetForRestart();
      await CurriculumService.instance.init();
      await StreakService.instance.init();
      await MascotFuelService.instance.init();
      await InteractiveLabsProgressService.instance.init();
      await service.init();
      scopeA = service.currentLearnerScopeId;
      scopeB = 'learner:mi23a_b';
      expect(scopeA, 'learner:mi23a_a');
      // Oldest first: legacy, then B, then A.
      await SessionHistoryService.instance.add(session(null, topicLegacy, 5));
      await SessionHistoryService.instance.add(session(scopeB, topicB, 7));
      await SessionHistoryService.instance.add(session(scopeA, topicA, 3));
    });
    tearDown(() {
      service.resetForTests();
      LocalAccountScopeTokenStore.instance.resetForTests();
    });

    test('helper reads only the current learner and fails closed', () async {
      final forA = await loadCurrentLearnerSessionHistory();
      expect(forA.map((s) => s.learnerScopeId), [scopeA]);

      await LearnerProfilesService.instance.setActiveLearner('mi23a_b');
      final forB = await loadCurrentLearnerSessionHistory();
      expect(forB.map((s) => s.learnerScopeId), [scopeB]);

      service.resetForTests();
      expect(await loadCurrentLearnerSessionHistory(), isEmpty,
          reason: 'unresolved scope never falls back to everyone');

      // Raw storage (MI-PRODUCT-22 load() is itself owner-scoped).
      final prefs = await SharedPreferences.getInstance();
      final all = (jsonDecode(prefs.getString('practice_session_history')!)
              as List)
          .cast<Map<String, dynamic>>();
      expect(all, hasLength(3), reason: 'nothing deleted or reassigned');
      expect(all.where((s) => s['learnerScopeId'] == null), hasLength(1));
    });

    testWidgets('Journey counts only the current learner and follows a switch',
        (t) async {
      t.view.physicalSize = const Size(412, 915);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await pumpScreen(t, const JourneyScreen());
      expect(journeyDailyGoal(t), closeTo(3 / 15, 1e-9),
          reason: "learner A's 3 answers today, not 3 + 7 + 5");

      await t.runAsync(
          () => LearnerProfilesService.instance.setActiveLearner('mi23a_b'));
      await settle(t);
      expect(journeyDailyGoal(t), closeTo(7 / 15, 1e-9));
      expect(t.takeException(), isNull);
    });

    testWidgets('What your child is learning shows only the active learner',
        (t) async {
      await pumpScreen(t, const WhatYourChildIsLearningScreen());
      expectOnlyLearnerA();
      expect(t.takeException(), isNull);
    });

    testWidgets('Family progress snapshot shows only the active learner',
        (t) async {
      t.view.physicalSize = const Size(412, 1400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await pumpScreen(t, const FamilyProgressSnapshotScreen());
      expectOnlyLearnerA();
      expect(t.takeException(), isNull);
    });

    testWidgets('Parent cheat sheet shows only the active learner', (t) async {
      LocalPreferencesService.instance.grantParentToolsAfterPinCreation();
      addTearDown(LocalPreferencesService.instance.clearSessionAccess);
      await pumpScreen(t, const ParentCheatSheetScreen());
      expectOnlyLearnerA();
      expect(find.text('KS3 session'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });
}
