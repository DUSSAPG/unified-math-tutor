import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/screens/home/home_shell.dart';
import 'package:unified_math_tutor/screens/practice/practice_screen.dart';
import 'package:unified_math_tutor/screens/settings/curriculum_settings_screen.dart';
import 'package:unified_math_tutor/screens/settings/profile_screen.dart';
import 'package:unified_math_tutor/services/curriculum_service.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/mascot_fuel_service.dart';
import 'package:unified_math_tutor/services/streak_service.dart';
import 'package:unified_math_tutor/shared/subtitle_fields.dart';
import 'package:unified_math_tutor/widgets/mascot_card.dart';

/// MI-PRODUCT-06: the three Pixel observations from MI-PRODUCT-05.
///
/// OB-2  Profile showed "KS2 · School Support · ks2" (fixed placeholder copy)
///       while the saved learner stage was KS3.
/// OB-1  The Home subtitle began with a stray "·" (baked into the copy).
/// OB-3  The daily-mission card's spoken label began with a bare number
///       (the progress bar's percentage).
const _enGb = Locale('en', 'GB');
const _deCh = Locale('de', 'CH');
const _stageKey = 'selected_curriculum';
const _placeholder = 'KS2 · School Support · ks2';

final _curriculum = CurriculumService.instance;

Widget _localized(Widget home, {Locale locale = _enGb}) => MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

Widget _profileApp() => MaterialApp.router(
      locale: _enGb,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: GoRouter(
        initialLocation: '/profile',
        routes: [
          GoRoute(
            path: '/profile',
            builder: (_, __) => const Scaffold(body: ProfileScreen()),
            routes: [
              GoRoute(
                path: 'curriculum',
                builder: (_, __) => const CurriculumSettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    );

/// Simulates a cold start with [stored] as the saved learner data.
Future<void> _restartWith(Map<String, Object> stored) async {
  SharedPreferences.setMockInitialValues(stored);
  _curriculum.debugResetForRestart();
  await _curriculum.init();
}

Finder get _curriculumTile =>
    find.byKey(const ValueKey('profile-curriculum-settings'));

Future<void> _openProfile(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_profileApp());
  await tester.pumpAndSettle();
  await tester.ensureVisible(_curriculumTile);
  await tester.pumpAndSettle();
}

String _tileText(WidgetTester tester) => tester
    .widgetList<Text>(
        find.descendant(of: _curriculumTile, matching: find.byType(Text)))
    .map((t) => t.data)
    .join(' | ');

bool _settingsStageSelected(WidgetTester tester, String stage) {
  final text = tester.widget<Text>(find.descendant(
      of: find.byKey(ValueKey('curriculumSettingsStage-$stage')),
      matching: find.byType(Text)));
  return text.style?.fontWeight == FontWeight.w600;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
        appName: 'Math Intelligence',
        packageName: 'test',
        version: '1.0.0',
        buildNumber: '1',
        buildSignature: '');
    await LocalPreferencesService.instance.init();
    await LocalAccountService.instance.init();
  });

  tearDown(() => _curriculum.debugResetForRestart());

  group('OB-2: one authoritative learner stage', () {
    for (final stage in ['ks2', 'ks3']) {
      final label = stage.toUpperCase();

      test(
          'restart with saved $label: the service reports $label and '
          'writes nothing', () async {
        await _restartWith({_stageKey: stage, 'learning_streak_days': 4});
        expect(_curriculum.current, stage);
        expect(_curriculum.stage, label);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(_stageKey), stage);
        expect(prefs.getInt('learning_streak_days'), 4);
        expect(prefs.getKeys(), {_stageKey, 'learning_streak_days'});
      });

      testWidgets('Profile shows saved $label, never the placeholder',
          (tester) async {
        await tester.runAsync(() => _restartWith({_stageKey: stage}));
        await _openProfile(tester);
        expect(_tileText(tester), contains(label));
        expect(find.text(_placeholder), findsNothing);
        expect(find.textContaining('School Support'), findsNothing);
        final other = label == 'KS2' ? 'KS3' : 'KS2';
        expect(_tileText(tester), isNot(contains(other)));
      });

      testWidgets('Curriculum Settings opens on saved $label', (tester) async {
        await tester.runAsync(() => _restartWith({_stageKey: stage}));
        await _openProfile(tester);
        await tester.tap(_curriculumTile);
        await tester.pumpAndSettle();
        expect(find.byType(CurriculumSettingsScreen), findsOneWidget);
        for (final s in ['KS2', 'KS3', 'KS4', 'KS5']) {
          expect(_settingsStageSelected(tester, s), s == label, reason: s);
        }
      });

      testWidgets('Practice setup preselects saved $label', (tester) async {
        await tester.runAsync(() => _restartWith({_stageKey: stage}));
        await tester
            .pumpWidget(_localized(const Scaffold(body: PracticeScreen())));
        await tester.pump();
        expect(tester.getSemantics(find.byKey(Key('practiceStageChip-$label'))),
            isSemantics(isSelected: true));
        final other = label == 'KS2' ? 'KS3' : 'KS2';
        expect(tester.getSemantics(find.byKey(Key('practiceStageChip-$other'))),
            isSemantics(isSelected: false));
      });
    }

    testWidgets('Home never invents a saved session from the global stage',
        (tester) async {
      await tester.runAsync(() => _restartWith({_stageKey: 'ks3'}));
      await StreakService.instance.init();
      await MascotFuelService.instance.init();
      await tester
          .pumpWidget(_localized(const Scaffold(body: HomeTabContent())));
      await tester.pumpAndSettle();
      expect(find.text('Solving equations'), findsNothing);
      expect(find.text('Equivalent fractions'), findsNothing);
      expect(find.byKey(const ValueKey('homeResumeAction')), findsNothing);
      expect(
          find.byKey(const ValueKey('homeContinueTopicStage')), findsNothing);
    });

    testWidgets(
        'a stage change in Curriculum Settings is saved and shown on '
        'Profile, and survives a restart', (tester) async {
      await tester.runAsync(() => _restartWith({_stageKey: 'ks3'}));
      await _openProfile(tester);
      await tester.tap(_curriculumTile);
      await tester.pumpAndSettle();
      await tester
          .tap(find.byKey(const ValueKey('curriculumSettingsStage-KS2')));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();
      expect(_settingsStageSelected(tester, 'KS2'), isTrue);
      expect(_curriculum.current, 'ks2');
      final prefs =
          await tester.runAsync(() => SharedPreferences.getInstance());
      expect(prefs!.getString(_stageKey), 'ks2');

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(_tileText(tester), contains('KS2'));

      await tester.runAsync(() async {
        _curriculum.debugResetForRestart();
        await _curriculum.init();
      });
      expect(_curriculum.stage, 'KS2');
    });

    test('onboarding choice (CurriculumService.select) is what Profile reads',
        () async {
      await _restartWith({});
      expect(_curriculum.stage, 'KS2'); // default before any choice
      await _curriculum.select('ks3'); // the onboarding stage selector's call
      expect(_curriculum.stage, 'KS3');
      final source = File('lib/screens/onboarding/stage_selector_screen.dart')
          .readAsStringSync();
      expect(source, contains('CurriculumService.instance.select('));
    });

    test('a stage chosen while the saved one is loading wins', () async {
      SharedPreferences.setMockInitialValues({_stageKey: 'ks3'});
      _curriculum.debugResetForRestart();
      final loading = _curriculum.init();
      await _curriculum.select('ks4');
      await loading;
      expect(_curriculum.current, 'ks4');
    });

    test('app bootstrap waits for the saved stage', () {
      final boot = File('lib/core/bootstrap.dart').readAsStringSync();
      final wait = boot.indexOf('await Future.wait([');
      final init = boot.indexOf('CurriculumService.instance.init()');
      expect(wait, greaterThan(0));
      expect(init, greaterThan(wait));
      expect(init, lessThan(boot.indexOf(']);', wait)));
    });
  });

  group('OB-1: subtitle separators only between non-empty fields', () {
    test('empty', () {
      expect(joinSubtitleFields(const []), '');
      expect(joinSubtitleFields(const [null, '', '  ', ' · ']), '');
    });

    test('single field, with and without a stray separator', () {
      expect(
          joinSubtitleFields(const ['10 minutes to go']), '10 minutes to go');
      expect(
          joinSubtitleFields(const ['· 10 minutes to go']), '10 minutes to go');
      expect(
          joinSubtitleFields(const ['10 minutes to go ·']), '10 minutes to go');
      expect(joinSubtitleFields(const [null, '· 10 minutes to go', '']),
          '10 minutes to go');
    });

    test('multiple fields', () {
      expect(joinSubtitleFields(const ['KS3', '· 10 minutes to go']),
          'KS3 · 10 minutes to go');
      expect(joinSubtitleFields(const ['KS3', '', null, 'Algebra', '·']),
          'KS3 · Algebra');
      expect(joinSubtitleFields(const ['a', 'b', 'c']), 'a · b · c');
    });

    test('content dots inside a field are kept', () {
      expect(joinSubtitleFields(const ['3 · 4 = 12', 'done']),
          '3 · 4 = 12 · done');
    });

    for (final (locale, expected) in [
      (_enGb, '10 minutes to hit your streak goal'),
      (_deCh, 'Noch 10 Minuten bis zum Serienziel'),
    ]) {
      testWidgets('Home subtitle has no leading separator ($locale)',
          (tester) async {
        await StreakService.instance.init();
        await MascotFuelService.instance.init();
        await tester.pumpWidget(
            _localized(const Scaffold(body: HomeTabContent()), locale: locale));
        await tester.pumpAndSettle();
        final subtitle =
            tester.widget<Text>(find.byKey(const ValueKey('homeHeroSubtitle')));
        expect(subtitle.data, expected);
        // Typography unchanged.
        expect(subtitle.style?.fontSize, 13);
        expect(find.textContaining(RegExp(r'^\s*·')), findsNothing);
      });
    }
  });

  group('OB-3: fuel-card semantics start with a meaningful description', () {
    Future<void> pumpHome(WidgetTester tester, {int mission = 0}) async {
      await StreakService.instance.init();
      await MascotFuelService.instance.init();
      MascotFuelService.instance.dailyMissionProgress.value = mission;
      await tester
          .pumpWidget(_localized(const Scaffold(body: HomeTabContent())));
      await tester.pumpAndSettle();
    }

    for (final mission in [0, 3]) {
      testWidgets('daily mission card, $mission of 5 done', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpHome(tester, mission: mission);
        final node =
            tester.getSemantics(find.text('Captain Number needs fuel!'));
        expect(node.label, startsWith('Captain Number needs fuel!'));
        expect(node.label,
            contains("Solve 5 questions to power today's mission."));
        expect(node.label, contains('$mission / 5 completed'));
        expect(node.label, isNot(contains('$mission/5')),
            reason: 'the visible "n/5" is replaced by its spoken form');
        expect(node.label, isNot(matches(RegExp(r'^\d'))));
        expect(node.value, isEmpty, reason: 'no bare percentage value');
        // Visible text and the underlying value are unchanged.
        expect(find.text('$mission/5'), findsOneWidget);
        expect(MascotFuelService.instance.dailyMissionProgress.value, mission);
        handle.dispose();
      });
    }

    testWidgets('the two fuel bars add no bare number node', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHome(tester, mission: 3);
      // Scope: the mission card and the mascot fuel card (OB-3). Other Home
      // progress bars are outside MI-PRODUCT-06 and recorded in the report.
      final missionCard = find
          .ancestor(
              of: find.text('Captain Number needs fuel!'),
              matching: find.byType(InkWell))
          .first;
      final bars = [
        ...find
            .descendant(
                of: missionCard, matching: find.byType(LinearProgressIndicator))
            .evaluate(),
        ...find
            .descendant(
                of: find.byType(MascotCard),
                matching: find.byType(LinearProgressIndicator))
            .evaluate(),
      ];
      expect(bars, hasLength(2));
      for (final bar in bars) {
        final node = tester.getSemantics(find.byWidget(bar.widget));
        expect(RegExp(r'^\d+%?$').hasMatch(node.label), isFalse,
            reason: 'label "${node.label}"');
        expect(RegExp(r'^\d+%?$').hasMatch(node.value), isFalse,
            reason: 'value "${node.value}"');
      }
      // The mascot fuel text is still spoken once, as written.
      final fuel = MascotFuelService.instance.fuel.value;
      expect(find.text('$fuel / 100'), findsOneWidget);
      handle.dispose();
    });
  });
}
