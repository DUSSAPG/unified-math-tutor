// MI-PRODUCT-18: F-18-1 — on Android with predictive back (targetSdk 36),
// system Back reaches Flutter only while the framework has reported
// `SystemNavigator.setFrameworkHandlesBack(true)`. On the Pixel the MI-17
// fix opened the Exit dialog once, but after Cancel the root Navigator
// reported "cannot pop", Android stopped delivering Back, and the next Back
// finished the Activity.
//
// [deviceBack] models that gate: a Back is delivered to
// `handlePopRoute()` only if the last value the framework sent to the engine
// was true; otherwise it counts as Android finishing the app.
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/app/system_back_claims.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/continue_learning_checkpoint.dart';
import 'package:unified_math_tutor/models/practice_session_restoration_payload.dart';
import 'package:unified_math_tutor/screens/practice/practice_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_parent_hub.dart';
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

ContinueLearningCheckpoint checkpoint({String id = 'mi18.session'}) =>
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


bool? engineHandlesBack;

/// Android system Back on a device with predictive back. Returns whether the
/// app handled it.
Future<bool> deviceBack(WidgetTester t) async {
  await t.pump();
  if (engineHandlesBack != true) {
    exits++; // Android finishes the Activity without asking Flutter.
    return false;
  }
  final handled = await t.binding.handlePopRoute();
  await settle(t);
  return handled;
}

Future<void> pumpRouter(WidgetTester t, String location,
    {Object? extra, bool appWiring = true}) async {
  appRouter.go(location, extra: extra);
  await t.pumpWidget(MaterialApp.router(
      routerConfig: appRouter,
      onNavigationNotification:
          appWiring ? SystemBackClaims.onNavigationNotification : null,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate
      ],
      supportedLocales: AppLocalizations.supportedLocales));
  await settle(t);
}

Future<void> resumeFromHome(WidgetTester t, {bool appWiring = true}) async {
  await pumpRouter(t, '/home', appWiring: appWiring);
  await tap(t, find.byKey(_resume));
  expect(find.text(l10n.practiceQuestionOf(2)), findsOneWidget);
}

Finder get dialog => find.byType(AlertDialog);

Future<void> checkCurrent(WidgetTester t) async {
  final correct = (await t.runAsync(() => service.previewPracticeResume()))!
      .questions[1]
      .correctIndex;
  await tap(t, find.byKey(Key('practiceOption$correct')));
  await tap(t, find.text(l10n.practiceCheckAnswer));
  expect(find.text(l10n.practiceNextQuestion), findsOneWidget);
}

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
      'active_learner_id': 'mi18_a',
      'selected_curriculum': 'ks2',
      'learner_profiles': jsonEncode([
        {'id': 'mi18_a', 'name': 'A synthetic'},
        {'id': 'mi18_b', 'name': 'B synthetic'}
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
    engineHandlesBack = null;
    SystemBackClaims.resetForTests();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemNavigator.pop') exits++;
      if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
        engineHandlesBack = call.arguments as bool;
      }
      return null;
    });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    SystemBackClaims.resetForTests();
    service.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
  });

  testWidgets(
      'device reproduction: framework-default wiring loses Back after the '
      'dialog closes (F-18-1)', (t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await service.saveCheckpoint(checkpoint());
    await resumeFromHome(t, appWiring: false);
    await checkCurrent(t);
    expect(await deviceBack(t), isTrue);
    expect(dialog, findsOneWidget);
    await tap(t, find.text(l10n.commonCancel));
    expect(engineHandlesBack, isFalse);
    expect(await deviceBack(t), isFalse);
    expect(exits, 1, reason: 'Android finishes the app: the Pixel failure');
  });

  testWidgets(
      'app wiring: Back → Cancel repeated, Back while dialog open, then '
      'Save & Exit; never exits', (t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await service.saveCheckpoint(checkpoint());
    await resumeFromHome(t);
    expect(engineHandlesBack, isTrue);
    await checkCurrent(t);
    for (var i = 0; i < 3; i++) {
      expect(await deviceBack(t), isTrue, reason: 'cycle $i');
      expect(dialog, findsOneWidget);
      await tap(t, find.text(l10n.commonCancel));
      expect(dialog, findsNothing);
      expect(engineHandlesBack, isTrue, reason: 'claim survives the dialog');
      expect(find.text(l10n.practiceQuestionOf(2)), findsOneWidget);
      expect(find.text(l10n.practiceNextQuestion), findsOneWidget);
    }
    // Back with the dialog open dismisses it; Back again reopens it.
    expect(await deviceBack(t), isTrue);
    expect(await deviceBack(t), isTrue);
    expect(dialog, findsNothing);
    expect(await deviceBack(t), isTrue);
    expect(dialog, findsOneWidget);
    await tap(t, find.text(l10n.practiceSaveExit));
    expect(find.text(l10n.practiceStartButton), findsWidgets);
    expect(service.currentCheckpoint!.checkpointId, 'mi18.session');
    expect(service.currentCheckpoint!.currentStep, 2);
    expect(exits, 0);
    // Plain Practice setup no longer claims Back: tab-root behaviour as before.
    expect(SystemBackClaims.isClaimed, isFalse);
    expect(engineHandlesBack, isFalse);
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'app wiring: cold restart, Back on feedback, complete once, Back on '
      'summary returns to setup', (t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await service.saveCheckpoint(checkpoint());
    await resumeFromHome(t);
    await checkCurrent(t);
    await tap(t, find.text(l10n.practiceExit));
    await tap(t, find.text(l10n.practiceSaveExit));
    await t.pumpWidget(const SizedBox.shrink());
    service.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
    SystemBackClaims.resetForTests();
    engineHandlesBack = null;
    await init();
    await resumeFromHome(t);
    expect(find.text(l10n.practiceNextQuestion), findsOneWidget);
    expect(await deviceBack(t), isTrue);
    await tap(t, find.text(l10n.commonCancel));
    expect(await deviceBack(t), isTrue);
    await tap(t, find.text(l10n.commonCancel));
    await tap(t, find.text(l10n.practiceNextQuestion));
    await tap(t, find.byKey(const Key('practiceOption0')));
    await tap(t, find.text(l10n.practiceCheckAnswer));
    final finish = find.text(l10n.practiceFinishSession);
    await t.ensureVisible(finish);
    await t.tap(finish);
    await t.tap(finish, warnIfMissed: false);
    await settle(t);
    expect(find.text(l10n.practiceSummaryTitle), findsOneWidget);
    expect(engineHandlesBack, isTrue);
    expect(await deviceBack(t), isTrue);
    expect(find.text(l10n.practiceSummaryTitle), findsNothing);
    final history =
        await t.runAsync(() => SessionHistoryService.instance.load());
    expect(history, hasLength(1));
    expect(history!.single.sessionId, 'mi18.session');
    expect(service.currentCheckpoint, isNull);
    expect(exits, 0);
    expect(engineHandlesBack, isFalse);
    expect(t.takeException(), isNull);
  });

  testWidgets('app wiring: Hub-launched setup Back returns to the Hub',
      (t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpRouter(t, '/practice', extra: {
      'topicId': 'ratio_proportion',
      'stage': 'KS3',
      'preselectQuickStart': true,
      'returnToHubTopicId': 'ratio_proportion',
      'hubNavNonce': 18,
    });
    expect(engineHandlesBack, isTrue);
    expect(await deviceBack(t), isTrue);
    expect(find.byType(TopicHubRoutePage), findsOneWidget);
    expect(exits, 0);
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'app wiring: overlay pops first; offstage Practice and profile switch '
      'release the claim', (t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await service.saveCheckpoint(checkpoint());
    await resumeFromHome(t);
    Navigator.of(t.element(find.byType(PracticeScreen)), rootNavigator: true)
        .push(MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('mi18 overlay'))));
    await settle(t);
    expect(await deviceBack(t), isTrue);
    expect(find.text('mi18 overlay'), findsNothing);
    expect(dialog, findsNothing);
    expect(find.text(l10n.practiceQuestionOf(2)), findsOneWidget);
    expect(SystemBackClaims.isClaimed, isTrue);
    appRouter.go('/home');
    await settle(t);
    expect(SystemBackClaims.isClaimed, isFalse, reason: 'Practice offstage');
    await deviceBack(t);
    expect(dialog, findsNothing);
    expect(exits, 1, reason: 'Home tab root: unchanged behaviour');
    // Back into the session through Continue Learning (a bare /practice
    // opens setup by design).
    await tap(t, find.byKey(_resume));
    expect(find.text(l10n.practiceQuestionOf(2)), findsOneWidget);
    expect(SystemBackClaims.isClaimed, isTrue);
    await t.runAsync(
        () => LearnerProfilesService.instance.setActiveLearner('mi18_b'));
    await settle(t);
    expect(SystemBackClaims.isClaimed, isFalse);
    expect(dialog, findsNothing);
    expect(service.currentCheckpoint, isNull);
    await t.runAsync(
        () => LearnerProfilesService.instance.setActiveLearner('mi18_a'));
    await settle(t);
    expect(service.currentCheckpoint!.checkpointId, 'mi18.session');
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'F-18R-1: Backs inside one frame never exit; a built dialog is still '
      'dismissed by Back', (t) async {
    // On the Pixel `input keyevent 4 4 4` delivered two Backs 11 ms apart,
    // before the Exit dialog's first frame, and the app closed.
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await service.saveCheckpoint(checkpoint());
    await resumeFromHome(t);
    await checkCurrent(t);
    // Three Backs with no frame between them.
    expect(await t.binding.handlePopRoute(), isTrue);
    expect(await t.binding.handlePopRoute(), isTrue);
    expect(await t.binding.handlePopRoute(), isTrue);
    expect(exits, 0);
    await settle(t);
    expect(dialog, findsOneWidget, reason: 'one dialog, not a stack');
    expect(engineHandlesBack, isTrue);
    // Once built, Back dismisses it and the next Back reopens it.
    expect(await deviceBack(t), isTrue);
    expect(dialog, findsNothing);
    expect(find.text(l10n.practiceNextQuestion), findsOneWidget);
    // One Back, then a second before the next frame, then a framed third.
    expect(await t.binding.handlePopRoute(), isTrue);
    expect(await t.binding.handlePopRoute(), isTrue);
    await t.pump(const Duration(milliseconds: 100));
    expect(await deviceBack(t), isTrue);
    expect(dialog, findsNothing);
    expect(await deviceBack(t), isTrue);
    expect(dialog, findsOneWidget);
    await tap(t, find.text(l10n.commonCancel));
    expect(find.text(l10n.practiceNextQuestion), findsOneWidget);
    expect(service.currentCheckpoint!.checkpointId, 'mi18.session');
    expect(exits, 0);
    expect(t.takeException(), isNull);
  });

  test('the production app installs the claim-aware notification handler',
      () {
    final main = File('lib/main.dart').readAsStringSync();
    expect(main,
        contains('onNavigationNotification: SystemBackClaims.onNavigationNotification'));
  });
}
