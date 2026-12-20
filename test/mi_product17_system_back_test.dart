// MI-PRODUCT-17: F-16-1 — Android system Back during an active practice
// session must open the Exit Session confirmation, never exit the app.
//
// System Back is driven exactly as Android delivers it: through
// `WidgetsBinding.handlePopRoute()`, i.e. the Router's back-button dispatcher
// and go_router's `popRoute()`. Earlier tests called
// `Navigator.of(element).maybePop()` directly on the branch Navigator, which
// honours PopScope but is not the path a device takes. An unhandled request
// ends in `SystemNavigator.pop`, which is recorded here as an app exit.
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/continue_learning_checkpoint.dart';
import 'package:unified_math_tutor/models/practice_session_restoration_payload.dart';
import 'package:unified_math_tutor/screens/practice/practice_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_parent_hub.dart';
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
const topic = 'algebra';
final l10n = lookupAppLocalizations(const Locale('en'));
const _resume = ValueKey('homeResumeAction');
var exits = 0;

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

ContinueLearningCheckpoint checkpoint({String id = 'mi17.session'}) =>
    ContinueLearningCheckpoint(
      schemaVersion: 1,
      checkpointId: id,
      learnerScopeId: service.currentLearnerScopeId,
      activityType: ContinueLearningActivityType.practiceSession,
      contentVersion: 'ks3',
      curriculumLevel: 'KS3',
      topicId: topic,
      currentStep: 1,
      totalSteps: ids.length,
      startedAtUtc: DateTime.utc(2026, 1, 1),
      updatedAtUtc: DateTime.utc(2026, 1, 1),
      resumeCount: 0,
      restorationPayload: PracticeSessionRestorationPayload(
              questionIds: ids, selectedIndices: const [0], answerChecked: false)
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

Future<void> tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.tap(f);
  await settle(t);
}

/// Android system Back. Returns whether the app handled it.
Future<bool> back(WidgetTester t) async {
  final handled = await t.binding.handlePopRoute();
  await settle(t);
  return handled;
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

/// Home → Continue Learning → the saved session at Q2 (Q1 answered).
Future<void> resumeFromHome(WidgetTester t) async {
  await pumpRouter(t, '/home');
  await tap(t, find.byKey(_resume));
  expect(find.text(l10n.practiceQuestionOf(2)), findsOneWidget);
}

Future<ResolvedPracticeResume> resolve(WidgetTester t) async =>
    (await t.runAsync(() => service.previewPracticeResume()))!;

Finder get dialog => find.byType(AlertDialog);

bool checkEnabled(WidgetTester t) =>
    t
        .widget<FilledButton>(
            find.widgetWithText(FilledButton, l10n.practiceCheckAnswer))
        .onPressed !=
    null;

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
        records.where((r) => r['topicId'] == topic).take(3).toList();
    expect(selected, hasLength(3));
    ids = selected.map((r) => r['id'] as String).toList();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'onboarding_user_type': 'parent',
      'active_learner_id': 'mi17_a',
      'selected_curriculum': 'ks2',
      'learner_profiles': jsonEncode([
        {'id': 'mi17_a', 'name': 'A synthetic'},
        {'id': 'mi17_b', 'name': 'B synthetic'}
      ]),
    });
    PackageInfo.setMockInitialValues(
        appName: 'Math Intelligence',
        packageName: 'test',
        version: '1.0.0',
        buildNumber: '1',
        buildSignature: '');
    await init();
    exits = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemNavigator.pop') exits++;
      return null;
    });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    service.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
  });

  testWidgets(
      'root cause: go_router does not consult a PopScope on a shell-branch '
      'root page', (t) async {
    // Characterises the dependency behaviour the fix works around. If a
    // go_router upgrade starts honouring this PopScope, revisit the guard.
    var popScopeCalls = 0;
    final router = GoRouter(initialLocation: '/a', routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => shell,
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/a',
                builder: (_, __) => PopScope(
                    canPop: false,
                    onPopInvokedWithResult: (_, __) => popScopeCalls++,
                    child: const Text('branch root'))),
          ]),
        ],
      ),
    ]);
    addTearDown(router.dispose);
    await t.pumpWidget(MaterialApp.router(routerConfig: router));
    await t.pumpAndSettle();
    expect(await t.binding.handlePopRoute(), isFalse);
    expect(popScopeCalls, 0);
    expect(exits, 1);
  });

  testWidgets(
      'active question: Back opens exactly one confirmation and never exits',
      (t) async {
    await service.saveCheckpoint(checkpoint());
    await resumeFromHome(t);
    await tap(t, find.byKey(const Key('practiceOption1')));
    expect(checkEnabled(t), isTrue);

    expect(await back(t), isTrue);
    expect(dialog, findsOneWidget);
    expect(find.text(l10n.practiceExitSessionTitle), findsOneWidget);
    expect(find.text(l10n.practiceSaveExit), findsOneWidget);

    // Back with the dialog open dismisses it (same as Cancel); it never
    // stacks a second dialog or leaves the app.
    expect(await back(t), isTrue);
    expect(dialog, findsNothing);
    expect(find.text(l10n.practiceQuestionOf(2)), findsOneWidget);
    expect(checkEnabled(t), isTrue, reason: 'selected answer kept');

    // Repeated Back alternates open/closed, never more than one dialog.
    for (var i = 0; i < 4; i++) {
      expect(await back(t), isTrue);
      expect(dialog, i.isEven ? findsOneWidget : findsNothing);
    }
    // In-app Exit then system Back: still a single dialog, then none.
    await tap(t, find.text(l10n.practiceExit));
    expect(dialog, findsOneWidget);
    expect(await back(t), isTrue);
    expect(dialog, findsNothing);
    expect(find.text(l10n.practiceQuestionOf(2)), findsOneWidget);
    expect(exits, 0);
    expect(service.currentCheckpoint!.restorationPayload['selectedIndices'],
        [0], reason: 'an unchecked selection is never saved as an answer');
    expect(await SessionHistoryService.instance.load(), isEmpty);
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'feedback: Back → Cancel keeps it; Back → Save & Exit, cold restart, '
      'Back again, complete once, summary Back', (t) async {
    await service.saveCheckpoint(checkpoint());
    final correct = (await resolve(t)).questions[1].correctIndex;
    await resumeFromHome(t);
    await tap(t, find.byKey(Key('practiceOption$correct')));
    await tap(t, find.text(l10n.practiceCheckAnswer));
    expect(find.text(l10n.practiceNextQuestion), findsOneWidget);
    final fuel = MascotFuelService.instance.fuel.value;

    expect(await back(t), isTrue);
    await tap(t, find.text(l10n.commonCancel));
    expect(dialog, findsNothing);
    expect(find.text(l10n.practiceQuestionOf(2)), findsOneWidget);
    expect(find.text(l10n.practiceNextQuestion), findsOneWidget);
    expect(find.text(l10n.practiceCheckAnswer), findsNothing);
    expect(service.currentCheckpoint!.restorationPayload['selectedIndices'],
        [0, correct]);

    expect(await back(t), isTrue);
    await tap(t, find.text(l10n.practiceSaveExit));
    expect(find.text(l10n.practiceQuestionOf(2)), findsNothing);
    expect(find.text(l10n.practiceStartButton), findsWidgets);
    final saved = service.currentCheckpoint!;
    expect(saved.checkpointId, 'mi17.session');
    expect(saved.currentStep, 2);
    expect(saved.restorationPayload['answerChecked'], true);
    expect(await SessionHistoryService.instance.load(), isEmpty);
    appRouter.go('/home');
    await settle(t);
    expect(find.text(l10n.homeContinueSessionProgress('KS3', 2, 3)),
        findsOneWidget);

    // Cold restart: fresh services and a fresh app on the real router.
    await t.pumpWidget(const SizedBox.shrink());
    service.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
    await init();
    await resumeFromHome(t);
    expect(find.text(l10n.practiceNextQuestion), findsOneWidget);
    expect(MascotFuelService.instance.fuel.value, fuel);
    expect(await back(t), isTrue);
    expect(dialog, findsOneWidget);
    await tap(t, find.text(l10n.commonCancel));
    await tap(t, find.text(l10n.practiceNextQuestion));
    expect(find.text(l10n.practiceQuestionOf(3)), findsOneWidget);
    await tap(t, find.byKey(const Key('practiceOption0')));
    await tap(t, find.text(l10n.practiceCheckAnswer));
    final finish = find.text(l10n.practiceFinishSession);
    await t.ensureVisible(finish);
    await t.tap(finish);
    await t.tap(finish, warnIfMissed: false);
    await settle(t);
    expect(find.text(l10n.practiceSummaryTitle), findsOneWidget);
    // A Back during completion cannot record the session twice.
    expect(await back(t), isTrue);
    expect(find.text(l10n.practiceSummaryTitle), findsNothing);
    expect(dialog, findsNothing);
    final history =
        await t.runAsync(() => SessionHistoryService.instance.load());
    expect(history, hasLength(1));
    expect(history!.single.sessionId, 'mi17.session');
    expect(history.single.questions.map((q) => q.selectedIndex),
        [0, correct, 0]);
    expect(service.currentCheckpoint, isNull);
    expect(exits, 0);
    // Practice setup is a tab root: Back there keeps today's behaviour.
    expect(await back(t), isFalse);
    expect(exits, 1);
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'shell navigation: overlays pop normally, inactive Practice never '
      'answers, Home/Profile Back unchanged', (t) async {
    await service.saveCheckpoint(checkpoint());
    await resumeFromHome(t);
    // A page pushed above the shell on the root Navigator pops first.
    final rootNav = Navigator.of(t.element(find.byType(PracticeScreen)),
        rootNavigator: true);
    rootNav.push(MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('mi17 overlay'))));
    await settle(t);
    expect(await back(t), isTrue);
    expect(find.text('mi17 overlay'), findsNothing);
    expect(dialog, findsNothing);
    expect(find.text(l10n.practiceQuestionOf(2)), findsOneWidget);
    expect(exits, 0);

    // Practice (still holding a live session) is offstage on another tab.
    appRouter.go('/home');
    await settle(t);
    expect(await back(t), isFalse);
    expect(dialog, findsNothing);
    expect(exits, 1);
    appRouter.go('/profile');
    await settle(t);
    expect(await back(t), isFalse);
    expect(exits, 2);
    // A root-Navigator sub-page of Profile still pops back to Profile.
    appRouter.push('/profile/settings');
    await settle(t);
    expect(await back(t), isTrue);
    expect(dialog, findsNothing);
    expect(exits, 2);
    appRouter.go('/journey');
    await settle(t);
    expect(await back(t), isFalse);
    expect(dialog, findsNothing);
    expect(exits, 3);
    // The session itself was never touched.
    expect(service.currentCheckpoint!.checkpointId, 'mi17.session');
    expect(await SessionHistoryService.instance.load(), isEmpty);
    expect(t.takeException(), isNull);
  });

  testWidgets('Hub-launched Practice setup: Back re-opens that Hub',
      (t) async {
    await pumpRouter(t, '/practice', extra: {
      'topicId': 'ratio_proportion',
      'stage': 'KS3',
      'preselectQuickStart': true,
      'returnToHubTopicId': 'ratio_proportion',
      'hubNavNonce': 17,
    });
    expect(find.byType(PracticeScreen), findsOneWidget);
    expect(await back(t), isTrue);
    expect(find.byType(TopicHubRoutePage), findsOneWidget);
    expect(exits, 0);
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'timed challenge: Cancel keeps question and running timer; Exit '
      'leaves no checkpoint', (t) async {
    await pumpRouter(t, '/practice');
    await tap(t, find.text(l10n.practiceModeTimedChallenge));
    await tap(t, find.text(l10n.practiceStartButton));
    expect(find.text(l10n.practiceQuestionOf(1)), findsOneWidget);
    final clock = RegExp(r'^\d+:\d\d$');
    int seconds() {
      final text = t
          .widgetList<Text>(find.byType(Text))
          .map((w) => w.data)
          .whereType<String>()
          .firstWhere(clock.hasMatch);
      final parts = text.split(':');
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    }

    final start = seconds();
    await t.pump(const Duration(seconds: 2));
    final beforeBack = seconds();
    expect(beforeBack, lessThan(start));
    await tap(t, find.byKey(const Key('practiceOption0')));
    expect(await back(t), isTrue);
    expect(find.text(l10n.practiceExit), findsWidgets);
    expect(find.text(l10n.practiceSaveExit), findsNothing);
    await tap(t, find.text(l10n.commonCancel));
    expect(find.text(l10n.practiceQuestionOf(1)), findsOneWidget);
    expect(checkEnabled(t), isTrue);
    final afterCancel = seconds();
    expect(afterCancel, lessThanOrEqualTo(beforeBack));
    expect(afterCancel, greaterThan(0));
    await t.pump(const Duration(seconds: 2));
    expect(seconds(), lessThan(afterCancel), reason: 'timer still running');

    expect(await back(t), isTrue);
    await tap(t, find.widgetWithText(FilledButton, l10n.practiceExit));
    expect(find.text(l10n.practiceQuestionOf(1)), findsNothing);
    expect(service.currentCheckpoint, isNull);
    expect(exits, 0);
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'profile isolation: after a learner switch Back shows no stale '
      'dialog and A keeps its session', (t) async {
    await service.saveCheckpoint(checkpoint());
    await resumeFromHome(t);
    await t.runAsync(
        () => LearnerProfilesService.instance.setActiveLearner('mi17_b'));
    await settle(t);
    expect(find.text(l10n.practiceQuestionOf(2)), findsNothing);
    expect(await back(t), isFalse);
    expect(dialog, findsNothing);
    expect(service.currentCheckpoint, isNull);
    await t.runAsync(
        () => LearnerProfilesService.instance.setActiveLearner('mi17_a'));
    await settle(t);
    expect(service.currentCheckpoint!.checkpointId, 'mi17.session');
    expect(service.currentCheckpoint!.restorationPayload['selectedIndices'],
        [0]);
    expect(t.takeException(), isNull);
  });

  for (final (name, size, scale, keyboard) in [
    ('Pixel portrait 200%', const Size(412, 915), 2.0, false),
    ('Pixel landscape 200%', const Size(915, 412), 2.0, false),
    ('Lenovo landscape 200%', const Size(1333, 800), 2.0, false),
    ('Pixel portrait keyboard', const Size(412, 915), 1.0, true),
    ('Pixel landscape keyboard 200%', const Size(915, 412), 2.0, true),
  ]) {
    testWidgets('large text / keyboard: $name Back dialog usable', (t) async {
      t.view.physicalSize = const Size(1333, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await service.saveCheckpoint(checkpoint());
      // Reach the session on a wide window at default text: the Home hero
      // learner chip has a pre-existing narrow/large-text overflow for
      // multi-profile learners (F-17-2), outside the Back path under test.
      // The session itself then runs at the target size and [scale].
      await resumeFromHome(t);
      t.view.physicalSize = size;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      await settle(t);
      if (keyboard) {
        t.view.viewInsets = FakeViewPadding(bottom: size.height * 0.4);
        await settle(t);
      }
      expect(await back(t), isTrue);
      expect(dialog, findsOneWidget);
      await tap(t, find.text(l10n.commonCancel));
      expect(dialog, findsNothing);
      expect(find.text(l10n.practiceQuestionOf(2)), findsOneWidget);
      expect(await back(t), isTrue);
      await tap(t, find.text(l10n.practiceSaveExit));
      expect(service.currentCheckpoint!.checkpointId, 'mi17.session');
      expect(exits, 0);
      expect(t.takeException(), isNull);
    });
  }
}
