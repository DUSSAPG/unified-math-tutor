import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/core/config/build_flags.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_content.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_intelligence_screen.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_progress.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

class ImmediateSource implements ParentProgressSource {
  @override
  Future<ParentProgressSnapshot> load(String id) async =>
      ParentProgressSnapshot(
          learnerId: id,
          completedSessions: id == 'a' ? 2 : 0,
          answered: id == 'a' ? 5 : 0,
          correct: id == 'a' ? 3 : 0,
          topics: id == 'a' ? ['Algebra'] : [],
          days: id == 'a'
              ? {
                  '2026-01-01': [2, 1],
                  '2026-01-02': [3, 2]
                }
              : {});
}

class DeferredSource implements ParentProgressSource {
  final requests = <String, Completer<ParentProgressSnapshot>>{};
  @override
  Future<ParentProgressSnapshot> load(String id) =>
      (requests[id] = Completer<ParentProgressSnapshot>()).future;
}

Widget host(
    {ParentProgressSource? source,
    ThemeMode mode = ThemeMode.light,
    double scale = 1}) {
  final router = GoRouter(initialLocation: '/profile', routes: [
    GoRoute(
        path: '/profile',
        builder: (context, state) => Scaffold(
            body: Center(
                child: FilledButton(
                    onPressed: () => context.push(parentIntelligenceLocation),
                    child: const Text('Open developer workspace'))))),
    GoRoute(
        path: parentIntelligenceLocation,
        builder: (context, state) =>
            ParentIntelligenceScreen(source: source ?? ImmediateSource())),
  ]);
  addTearDown(router.dispose);
  return MaterialApp.router(
      routerConfig: router,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child:
              RepaintBoundary(key: const Key('parentCapture'), child: child!)));
}

Future<void> open(WidgetTester t,
    {ParentProgressSource? source,
    ThemeMode mode = ThemeMode.light,
    double scale = 1}) async {
  await t.pumpWidget(host(source: source, mode: mode, scale: scale));
  await t.tap(find.text('Open developer workspace'));
  await t.pumpAndSettle();
}

Future<void> reveal(WidgetTester t, Finder f) async {
  if (f.evaluate().isNotEmpty) {
    await Scrollable.ensureVisible(t.element(f), alignment: 0.5);
    await t.pump();
    return;
  }
  final scrollable = find.byType(Scrollable).first;
  t.state<ScrollableState>(scrollable).position.jumpTo(0);
  await t.pump();
  await t.scrollUntilVisible(f, 140, scrollable: scrollable, maxScrolls: 100);
  await Scrollable.ensureVisible(t.element(f), alignment: 0.5);
  await t.pump();
}

Future<void> choose(WidgetTester t, String name) async {
  final field = find.byType(DropdownButtonFormField<String>);
  await reveal(t, field);
  await t.tap(field);
  await t.pump(const Duration(milliseconds: 300));
  await t.tap(find.text(name).last);
  await t.pump();
}

Future<void> area(WidgetTester t, String name) async {
  await reveal(t, find.widgetWithText(OutlinedButton, name));
  await t.tap(find.widgetWithText(OutlinedButton, name));
  await t.pumpAndSettle();
}

Future<void> capture(WidgetTester t, String name) async {
  await t.runAsync(() async {
    final boundary = t.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('parentCapture')));
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/mi_parent02/screenshots/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  if (!BuildFlags.parentIntelligencePilot) {
    testWidgets('disabled screen refuses direct construction', (t) async {
      await t.pumpWidget(const MaterialApp(home: ParentIntelligenceScreen()));
      expect(find.text('Developer preview is unavailable.'), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    });
    return;
  }
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await (FontLoader('DMSans')
          ..addFont(rootBundle.load('assets/fonts/DMSans-Variable.ttf')))
        .load();
    await (FontLoader('DMSerifDisplay')
          ..addFont(rootBundle.load('assets/fonts/DMSerifDisplay-Regular.ttf')))
        .load();
    await (FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
        .load();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'learner_profiles': jsonEncode([
        {'id': 'a', 'name': 'Ada synthetic'},
        {'id': 'b', 'name': 'Ben synthetic'}
      ]),
      'active_learner_id': 'a'
    });
    final prefs = LocalPreferencesService.instance;
    await prefs.init();
    prefs.clearSessionAccess();
    await prefs.setParentToolsEnabled(true);
    await prefs.setParentPin('1234');
    prefs.unlockParentTools('1234');
    await OnboardingProfileService.instance.init();
    await OnboardingProfileService.instance.setUserType('parent');
    await LearnerProfilesService.instance.init();
  });
  testWidgets('explicit selection, evidence counts and useful empty state',
      (t) async {
    await open(t);
    expect(find.textContaining('No profile is selected automatically'),
        findsOneWidget);
    await choose(t, 'Ben synthetic');
    await t.pumpAndSettle();
    await reveal(
        t, find.textContaining('No usable lesson practice records yet'));
    expect(find.textContaining('No usable lesson practice records yet'),
        findsOneWidget);
    await choose(t, 'Ada synthetic');
    await t.pumpAndSettle();
    await reveal(t, find.text('Completed practice sessions: 2'));
    expect(find.text('Completed practice sessions: 2'), findsOneWidget);
    expect(
        find.text('Questions attempted (recorded answers): 5'), findsOneWidget);
    expect(find.text('Correct recorded answers: 3'), findsOneWidget);
    await reveal(t, find.text('Algebra'));
    expect(find.text('Algebra'), findsOneWidget);
    await reveal(t, find.textContaining('2026-01-02: 3 recorded answers'));
    expect(
        find.textContaining('2026-01-02: 3 recorded answers'), findsOneWidget);
    expect(find.textContaining('curriculum coverage'), findsOneWidget);
  });
  testWidgets(
      'profile switch removes old UI before pending response; stale ignored',
      (t) async {
    final s = DeferredSource();
    await open(t, source: s);
    await choose(t, 'Ada synthetic');
    s.requests['a']!.complete(const ParentProgressSnapshot(
        learnerId: 'a', answered: 99, correct: 98));
    await t.pumpAndSettle();
    await reveal(t, find.text('Questions attempted (recorded answers): 99'));
    await choose(t, 'Ben synthetic');
    await t.pump();
    expect(find.textContaining('99'), findsNothing);
    expect(find.textContaining('Loading this learner'), findsOneWidget);
    s.requests['b']!.complete(const ParentProgressSnapshot(learnerId: 'b'));
    await t.pumpAndSettle();
    await reveal(
        t, find.textContaining('No usable lesson practice records yet'));
    expect(find.textContaining('99'), findsNothing);
  });
  testWidgets(
      'external learner switch clears selection, and role loss closes data',
      (t) async {
    await open(t);
    await choose(t, 'Ada synthetic');
    await t.pumpAndSettle();
    LearnerProfilesService.instance.activeLearnerId.value = 'b';
    await t.pump();
    expect(find.byKey(const Key('selectedParentLearner')), findsNothing);
    await OnboardingProfileService.instance.setUserType('student');
    await t.pumpAndSettle();
    expect(find.textContaining('A Parent or Teacher role is required'),
        findsOneWidget);
  });
  testWidgets('PIN cannot be bypassed by direct route/screen', (t) async {
    LocalPreferencesService.instance.clearSessionAccess();
    await open(t);
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    expect(find.textContaining('Parent Intelligence', findRichText: true),
        findsNothing);
  });
  testWidgets('late first-profile response cannot appear under the new name',
      (t) async {
    final source = DeferredSource();
    await open(t, source: source);
    await choose(t, 'Ada synthetic');
    await choose(t, 'Ben synthetic');
    source.requests['a']!
        .complete(const ParentProgressSnapshot(learnerId: 'a', answered: 99));
    await t.pump();
    expect(find.textContaining('99'), findsNothing);
    expect(find.text('Selected learner: Ben synthetic'), findsOneWidget);
    source.requests['b']!
        .complete(const ParentProgressSnapshot(learnerId: 'b', answered: 2));
    await t.pumpAndSettle();
    await reveal(t, find.text('Questions attempted (recorded answers): 2'));
    expect(find.textContaining('99'), findsNothing);
  });
  testWidgets(
      'account notifier clears the explicit selection even if PIN grant persists',
      (t) async {
    await open(t);
    await choose(t, 'Ada synthetic');
    await t.pumpAndSettle();
    LocalAccountService.instance.notifier.value = const AccountState.signedIn(
        displayName: 'Synthetic adult', email: 'synthetic@example.invalid');
    await t.pump();
    expect(find.byKey(const Key('selectedParentLearner')), findsNothing);
    LocalAccountService.instance.notifier.value = const AccountState.guest();
  });
  testWidgets('removing selected profile clears immediately', (t) async {
    await open(t);
    await choose(t, 'Ada synthetic');
    await t.pumpAndSettle();
    LearnerProfilesService.instance.profiles.value = [
      const LearnerProfile(id: 'b', name: 'Ben synthetic')
    ];
    await t.pump();
    expect(find.byKey(const Key('selectedParentLearner')), findsNothing);
  });
  testWidgets(
      'coaching/activity drafts labelled; stop permitted; Back and Close work',
      (t) async {
    await open(t);
    await area(t, 'Coach My Child');
    await reveal(t, find.text(parentGuidance.first.title));
    expect(find.text('Draft · Educator review pending'), findsWidgets);
    await t.tap(find.text(parentGuidance.first.title));
    await t.pumpAndSettle();
    await reveal(t, find.text(parentGuidance.first.boundary));
    await area(t, 'Maths at Home');
    await reveal(t, find.text(parentHomeActivities.first.title));
    await t.tap(find.text(parentHomeActivities.first.title));
    await t.pumpAndSettle();
    await reveal(t, find.textContaining('Mathematics checks for review:'));
    expect(find.textContaining('Verify 1/2 = 2/4'), findsOneWidget);
    await t.tap(find.byTooltip('Close Parent Intelligence'));
    await t.pumpAndSettle();
    expect(find.text('Open developer workspace'), findsOneWidget);
    await t.tap(find.text('Open developer workspace'));
    await t.pumpAndSettle();
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('Open developer workspace'), findsOneWidget);
  });
  for (final viewport in [
    const Size(412, 915),
    const Size(915, 412),
    const Size(800, 1333),
    const Size(1333, 800)
  ]) {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
            'responsive ${viewport.width}x${viewport.height} dark=$dark scale=$scale',
            (t) async {
          t.view.devicePixelRatio = 1;
          t.view.physicalSize = viewport;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          await open(t,
              mode: dark ? ThemeMode.dark : ThemeMode.light, scale: scale);
          await choose(t, 'Ada synthetic');
          await t.pumpAndSettle();
          await reveal(t, find.text('Correct recorded answers: 3'));
          expect(t.takeException(), isNull);
          await area(t, 'Coach My Child');
          await reveal(t, find.text(parentGuidance.last.title));
          await t.tap(find.text(parentGuidance.last.title));
          await t.pumpAndSettle();
          await reveal(t, find.text(parentGuidance.last.boundary));
          expect(t.takeException(), isNull);
          await area(t, 'Maths at Home');
          await reveal(t, find.text(parentHomeActivities.last.title));
          await t.tap(find.text(parentHomeActivities.last.title));
          await t.pumpAndSettle();
          await reveal(
              t, find.textContaining('Mathematics checks for review:'));
          expect(t.takeException(), isNull);
          if ((!dark && scale == 1) || (dark && scale == 2)) {
            await capture(t,
                '${viewport.width.toInt()}x${viewport.height.toInt()}_${dark ? 'dark' : 'light'}_${scale.toInt()}x');
          }
          expect(find.byTooltip('Close Parent Intelligence'), findsOneWidget);
          await t.tap(find.byTooltip('Close Parent Intelligence'));
          await t.pumpAndSettle();
          expect(find.text('Open developer workspace'), findsOneWidget);
        });
      }
    }
  }
}
