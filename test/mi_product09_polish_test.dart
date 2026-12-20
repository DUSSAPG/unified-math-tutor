import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/app/reading_size_text_scaler.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/continue_learning_checkpoint.dart';
import 'package:unified_math_tutor/models/continue_learning_summary.dart';
import 'package:unified_math_tutor/screens/home/home_shell.dart';
import 'package:unified_math_tutor/screens/settings/curriculum_settings_screen.dart';
import 'package:unified_math_tutor/services/continue_learning_service.dart';
import 'package:unified_math_tutor/services/curriculum_service.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/mascot_fuel_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'package:unified_math_tutor/services/streak_service.dart';
import 'package:unified_math_tutor/shared/continue_learning_progress.dart';
import 'package:unified_math_tutor/shared/responsive/app_breakpoints.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

/// MI-PRODUCT-09: the three product observations left open by MI-PRODUCT-07
/// and MI-PRODUCT-08.
///
/// OB-4  Home "Continue Learning" showed a fixed 35 % progress bar.
/// OB-5  Curriculum Settings stage chips exposed no selected state.
/// OB-6  Curriculum Settings floated short content mid-screen and used a
///       narrow, mismatched column on tablets.
const _stageKey = 'selected_curriculum';
final _curriculum = CurriculumService.instance;
final _continue = ContinueLearningService.instance;

const _viewports = <(String, Size)>[
  ('Pixel 6a portrait', Size(412, 915)),
  ('Pixel 6a landscape', Size(915, 412)),
  ('Lenovo landscape', Size(1333, 800)),
  ('Lenovo portrait', Size(800, 1333)),
];

Widget _app(Widget home, {ThemeMode mode = ThemeMode.light}) => MaterialApp(
      locale: const Locale('en', 'GB'),
      builder: readingSizeAppBuilder,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

void _setView(WidgetTester tester, Size size, {double text = 1.0}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Cold start of the services Home and Curriculum Settings read.
Future<void> _restartWith(Map<String, Object> stored) async {
  SharedPreferences.setMockInitialValues(stored);
  _continue.resetForTests();
  LocalAccountScopeTokenStore.instance.resetForTests();
  _curriculum.debugResetForRestart();
  await OnboardingProfileService.instance.init();
  await LearnerProfilesService.instance.init();
  await LocalAccountService.instance.init();
  await LocalPreferencesService.instance.init();
  await _curriculum.init();
  await StreakService.instance.init();
  await MascotFuelService.instance.init();
  await _continue.init();
}

ContinueLearningCheckpoint _checkpoint({
  required String scope,
  String id = 'clc_mi09',
  String stage = 'KS3',
  int step = 3,
  int total = 10,
}) =>
    ContinueLearningCheckpoint(
      schemaVersion: ContinueLearningCheckpoint.currentSchemaVersion,
      checkpointId: id,
      learnerScopeId: scope,
      activityType: ContinueLearningActivityType.practiceSession,
      contentVersion: stage.toLowerCase(),
      curriculumLevel: stage,
      topicId: null,
      currentStep: step,
      totalSteps: total,
      startedAtUtc: DateTime.utc(2026, 12, 16),
      updatedAtUtc: DateTime.utc(2026, 12, 16),
      resumeCount: 0,
      restorationPayload: {
        'questionIds': [for (var i = 0; i < total; i++) 'q$i'],
        'selectedIndices': [for (var i = 0; i < step; i++) 0],
      },
    );

ContinueLearningSummary _summary({int step = 3, int total = 10}) =>
    ContinueLearningSummary.fromCheckpoint(
        _checkpoint(scope: 'device-guest', step: step, total: total));

final _progressLabel = find.byKey(const ValueKey('homeContinueProgressLabel'));
final _progressBar = find.byKey(const ValueKey('homeContinueProgressBar'));
final _noSession = find.byKey(const ValueKey('homeContinueNoSession'));

Future<void> _pumpHome(WidgetTester tester) async {
  _setView(tester, const Size(412, 915));
  await tester.pumpWidget(_app(const Scaffold(body: HomeTabContent())));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byType(ContinueLearningCard));
  await tester.pumpAndSettle();
}

Future<void> _settle(WidgetTester tester) async {
  await tester
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
  await tester.pumpAndSettle();
}

Finder _stage(String s) => find.byKey(ValueKey('curriculumSettingsStage-$s'));
Finder _section(String t) =>
    find.byKey(ValueKey('curriculumSettingsSection-$t'));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  tearDown(() {
    _continue.resetForTests();
    LocalAccountScopeTokenStore.instance.resetForTests();
    _curriculum.debugResetForRestart();
  });

  group('OB-4: ContinueLearningProgress definition', () {
    test('no checkpoint means no progress', () {
      expect(ContinueLearningProgress.fromSummary(null), isNull);
    });

    test('numerator = answered questions, denominator = session length', () {
      final p = ContinueLearningProgress.fromSummary(_summary())!;
      expect(p.answered, 3);
      expect(p.total, 10);
      expect(p.fraction, closeTo(0.3, 1e-9));
      expect(p.stage, 'KS3');
    });

    test('a fully answered session reports 10 of 10, never more', () {
      final p =
          ContinueLearningProgress.fromSummary(_summary(step: 10, total: 10))!;
      expect(p.fraction, 1.0);
    });

    test('unusable counts make no claim instead of a guessed value', () {
      expect(ContinueLearningProgress.fromSummary(_summary(step: 0, total: 0)),
          isNull);
      expect(
          ContinueLearningProgress.fromSummary(_summary(step: 11, total: 10)),
          isNull);
      expect(
          ContinueLearningProgress.fromSummary(_summary(step: -1, total: 10)),
          isNull);
    });
  });

  group('OB-4: Home Continue Learning shows only real progress', () {
    testWidgets('fresh profile: truthful empty state, no bar', (tester) async {
      await tester.runAsync(() => _restartWith({_stageKey: 'ks3'}));
      await _pumpHome(tester);
      expect(_noSession, findsOneWidget);
      expect(find.text('No practice session in progress'), findsOneWidget);
      expect(_progressBar, findsNothing);
      expect(_progressLabel, findsNothing);
      final fixed = tester
          .widgetList<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator))
          .where((w) => w.value == 0.35);
      expect(fixed, isEmpty, reason: 'the fixed 35 % bar must be gone');
    });

    testWidgets('partial session: "3 of 10" label and a matching 0.3 bar',
        (tester) async {
      await tester.runAsync(() async {
        await _restartWith({_stageKey: 'ks3'});
        await _continue.saveCheckpoint(
            _checkpoint(scope: _continue.currentLearnerScopeId));
      });
      await _pumpHome(tester);
      expect(find.text('KS3 practice in progress: 3 of 10 questions answered'),
          findsOneWidget);
      expect(tester.widget<LinearProgressIndicator>(_progressBar).value,
          closeTo(0.3, 1e-9));
      expect(_noSession, findsNothing);
      // The spoken card carries the numbers, not a bare percentage.
      expect(find.bySemanticsLabel(RegExp('3 of 10 questions answered')),
          findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'\b30\s?%')), findsNothing);
    });

    testWidgets('progress follows the session, then completion clears it',
        (tester) async {
      await tester.runAsync(() async {
        await _restartWith({_stageKey: 'ks3'});
        await _continue.saveCheckpoint(
            _checkpoint(scope: _continue.currentLearnerScopeId, step: 1));
      });
      await _pumpHome(tester);
      expect(find.textContaining('1 of 10 questions answered'), findsOneWidget);

      await tester.runAsync(() => _continue.saveCheckpoint(
          _checkpoint(scope: _continue.currentLearnerScopeId, step: 9)));
      await tester.pumpAndSettle();
      expect(find.textContaining('9 of 10 questions answered'), findsOneWidget);
      expect(tester.widget<LinearProgressIndicator>(_progressBar).value,
          closeTo(0.9, 1e-9));

      // Finishing the session removes the checkpoint (PracticeScreen's
      // _finishSession calls markCompleted): no stale progress remains.
      await tester.runAsync(() => _continue.markCompleted('clc_mi09'));
      await tester.pumpAndSettle();
      expect(_progressBar, findsNothing);
      expect(_noSession, findsOneWidget);
    });

    testWidgets('restart: the stored session is shown unchanged',
        (tester) async {
      late Map<String, Object> stored;
      await tester.runAsync(() async {
        await _restartWith({_stageKey: 'ks3'});
        await _continue.saveCheckpoint(_checkpoint(
            scope: _continue.currentLearnerScopeId, step: 4, total: 8));
        final prefs = await SharedPreferences.getInstance();
        stored = {for (final k in prefs.getKeys()) k: prefs.get(k)!};
        await _restartWith(stored);
      });
      await _pumpHome(tester);
      expect(find.text('KS3 practice in progress: 4 of 8 questions answered'),
          findsOneWidget);
      expect(tester.widget<LinearProgressIndicator>(_progressBar).value, 0.5);
    });

    testWidgets('learner switch shows each learner only their own session',
        (tester) async {
      late String samId;
      late String emilyId;
      await tester.runAsync(() async {
        await _restartWith({_stageKey: 'ks3'});
        await OnboardingProfileService.instance.setUserType('parent');
        samId = await LearnerProfilesService.instance.addLearner('Sam');
        emilyId = await LearnerProfilesService.instance.addLearner('Emily');
        await LearnerProfilesService.instance.setActiveLearner(samId);
        await _continue.saveCheckpoint(
            _checkpoint(scope: _continue.currentLearnerScopeId, step: 2));
      });
      await _pumpHome(tester);
      expect(find.textContaining('2 of 10 questions answered'), findsOneWidget);

      await tester.runAsync(
          () => LearnerProfilesService.instance.setActiveLearner(emilyId));
      await tester.pumpAndSettle();
      expect(_progressBar, findsNothing);
      expect(_noSession, findsOneWidget);

      await tester.runAsync(
          () => LearnerProfilesService.instance.setActiveLearner(samId));
      await tester.pumpAndSettle();
      expect(find.textContaining('2 of 10 questions answered'), findsOneWidget);
    });

    testWidgets('showing Home does not change stored learner data',
        (tester) async {
      late Map<String, Object> before;
      await tester.runAsync(() async {
        await _restartWith({
          _stageKey: 'ks3',
          'learning_streak_days': 4,
        });
        await _continue.saveCheckpoint(
            _checkpoint(scope: _continue.currentLearnerScopeId));
        final prefs = await SharedPreferences.getInstance();
        before = {for (final k in prefs.getKeys()) k: prefs.get(k)!};
      });
      await _pumpHome(tester);
      final prefs =
          (await tester.runAsync(() => SharedPreferences.getInstance()))!;
      final checkpointKey =
          before.keys.firstWhere((k) => k.startsWith('continue_learning'));
      expect(prefs.getString(checkpointKey), before[checkpointKey]);
      expect(prefs.getString(_stageKey), 'ks3');
      expect(prefs.getInt('learning_streak_days'), 4);
    });
  });

  group('OB-5: Curriculum Settings stage semantics', () {
    Future<void> open(WidgetTester tester, String saved,
        {double text = 1.0, Size size = const Size(412, 915)}) async {
      await tester.runAsync(() => _restartWith({_stageKey: saved}));
      _setView(tester, size, text: text);
      await tester.pumpWidget(_app(const CurriculumSettingsScreen()));
      await tester.pumpAndSettle();
    }

    void expectSelected(WidgetTester tester, String selected) {
      for (final s in ['KS2', 'KS3', 'KS4', 'KS5']) {
        expect(
            tester.getSemantics(_stage(s)),
            isSemantics(
              label: s,
              isButton: true,
              isSelected: s == selected,
              isInMutuallyExclusiveGroup: true,
              isFocusable: true,
              hasTapAction: true,
              hasFocusAction: true,
            ),
            reason: s);
      }
    }

    for (final saved in ['ks2', 'ks3', 'ks4', 'ks5']) {
      testWidgets('saved $saved is the one selected stage', (tester) async {
        final handle = tester.ensureSemantics();
        await open(tester, saved);
        expectSelected(tester, saved.toUpperCase());
        handle.dispose();
      });
    }

    testWidgets('a tap updates the selected state and saves the stage',
        (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, 'ks3');
      await tester.tap(_stage('KS4'));
      await _settle(tester);
      expectSelected(tester, 'KS4');
      expect(_curriculum.current, 'ks4');
      final prefs =
          (await tester.runAsync(() => SharedPreferences.getInstance()))!;
      expect(prefs.getString(_stageKey), 'ks4');
      handle.dispose();
    });

    testWidgets('a stage saved elsewhere while open is reflected',
        (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, 'ks3');
      await tester.runAsync(() => _curriculum.select('ks2'));
      await tester.pumpAndSettle();
      expectSelected(tester, 'KS2');
      handle.dispose();
    });

    testWidgets('keyboard: Tab reaches a stage and Enter selects it',
        (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, 'ks3');
      bool focusedOn(String s) {
        final ctx = FocusManager.instance.primaryFocus?.context;
        if (ctx == null) return false;
        var found = false;
        ctx.visitAncestorElements((e) {
          if (e.widget.key == ValueKey('curriculumSettingsStage-$s')) {
            found = true;
            return false;
          }
          return true;
        });
        return found;
      }

      for (var i = 0; i < 12 && !focusedOn('KS5'); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(focusedOn('KS5'), isTrue, reason: 'Tab never reached KS5');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settle(tester);
      expectSelected(tester, 'KS5');
      expect(_curriculum.current, 'ks5');
      handle.dispose();
    });

    testWidgets('screen-reader order is title, stages in order, then modes',
        (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, 'ks3');
      final labels = tester.semantics
          .simulatedAccessibilityTraversal()
          .map((n) => n.label)
          .where((l) => l.isNotEmpty)
          .toList();
      int at(String start) {
        final i = labels.indexWhere((l) => l.startsWith(start));
        expect(i, isNonNegative, reason: '"$start" not in $labels');
        return i;
      }

      final order = [
        at('Curriculum Settings'),
        at('Key Stage'),
        at('KS2'),
        at('KS3'),
        at('KS4'),
        at('KS5'),
        at('Learning Mode'),
        at('School Support'),
        at('Exam Prep'),
        at('Self-Directed'),
      ];
      expect(order, orderedEquals([...order]..sort()));
      // Learning Mode options also report their selection.
      expect(tester.getSemantics(find.text('School Support')),
          isSemantics(isSelected: true, isButton: true));
      expect(tester.getSemantics(find.text('Exam Prep')),
          isSemantics(isSelected: false, isButton: true));
      handle.dispose();
    });

    for (final (name, size) in _viewports) {
      testWidgets('200% text, $name: every control reachable, 48 dp minimum',
          (tester) async {
        await open(tester, 'ks3', text: 2.0, size: size);
        expect(tester.takeException(), isNull);
        for (final s in ['KS2', 'KS3', 'KS4', 'KS5']) {
          await tester.ensureVisible(_stage(s));
          await tester.pumpAndSettle();
          final r = tester.getRect(_stage(s));
          expect(r.height, greaterThanOrEqualTo(48), reason: s);
          expect(r.width, greaterThanOrEqualTo(48), reason: s);
          expect(tester.getSemantics(_stage(s)),
              isSemantics(isSelected: s == 'KS3'),
              reason: s);
        }
        for (final m in ['School Support', 'Exam Prep', 'Self-Directed']) {
          await tester.ensureVisible(find.text(m));
          await tester.pumpAndSettle();
          expect(find.text(m).hitTestable(), findsOneWidget, reason: m);
        }
        await tester.ensureVisible(_stage('KS5'));
        await tester.pumpAndSettle();
        await tester.tap(_stage('KS5'));
        await _settle(tester);
        expect(_curriculum.current, 'ks5');
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('OB-6: Curriculum Settings geometry', () {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final text in [1.0, 2.0]) {
        for (final (name, size) in _viewports) {
          testWidgets(
              '${mode.name}, $name, text ${text}x: top-aligned, '
              'one shared responsive width', (tester) async {
            await tester.runAsync(() => _restartWith({_stageKey: 'ks3'}));
            _setView(tester, size, text: text);
            await tester
                .pumpWidget(_app(const CurriculumSettingsScreen(), mode: mode));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            final keyStage = tester.getRect(_section('Key Stage'));
            final learning = tester.getRect(_section('Learning Mode'));
            final appBar = tester.getRect(find.byType(AppBar));
            final context = tester.element(_section('Key Stage'));
            final expectedWidth = AppResponsive.contentMaxWidth(context)
                .clamp(0.0, size.width - 32);

            // Top-aligned: the first card starts one 16 dp padding below the
            // app bar, never vertically centred.
            expect(keyStage.top - appBar.bottom, closeTo(16, 0.5));
            // One shared width: the phone's full width, or the capped
            // tablet reading width (680 / 760), centred horizontally.
            expect(keyStage.width, closeTo(expectedWidth, 0.5));
            expect(learning.width, closeTo(keyStage.width, 0.5));
            expect(learning.left, closeTo(keyStage.left, 0.5));
            expect(keyStage.left, closeTo(size.width - keyStage.right, 0.5));
            expect(learning.top, greaterThan(keyStage.bottom));
            if (size.width >= 600) {
              expect(keyStage.width, lessThanOrEqualTo(760));
              expect(keyStage.width, greaterThan(430),
                  reason: 'no phone-narrow column on a tablet');
            }
          });
        }
      }
    }
  });
}
