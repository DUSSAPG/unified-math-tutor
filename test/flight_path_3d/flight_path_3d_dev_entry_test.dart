// MI-INT-02C: the developer-only entry to the Flight Path Lab 3D prototype.
//
// Run twice:
//   flutter test test/flight_path_3d/flight_path_3d_dev_entry_test.dart
//   flutter test --dart-define=FLIGHT_PATH_3D_PROTOTYPE=true \
//     test/flight_path_3d/flight_path_3d_dev_entry_test.dart
// The default run proves the entry and route are absent; the flagged run
// proves the entry opens the lab and the explicit exit returns.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/core/config/build_flags.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_path_lab_3d_screen.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_layout.dart';
import 'package:unified_math_tutor/features/flight_path_3d/flight_scene_renderer.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/screens/labs/interactive_labs_hub_screen.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';

/// Stands in for the flutter_scene renderer (flutter_tester has no GPU).
class _FakeRenderer implements FlightSceneRenderer {
  bool disposed = false;
  @override
  bool ready = false;

  @override
  Future<void> initialize(FlightPerfProbe probe) async {
    await probe.phase('fake', () async {});
    ready = true;
  }

  @override
  void apply(FlightSceneLayout layout) {}

  @override
  Widget viewport({required double aspect}) =>
      const SizedBox.expand(key: ValueKey('fake-scene'));

  @override
  void dispose() {
    disposed = true;
    ready = false;
  }
}

const _labsPath = '/math-studio/interactive-labs';
const _entryKey = Key('flightPath3dDevEntryCard');
const _exitKey = Key('flightPath3dExit');

const _l10nDelegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalPreferencesService.instance.init();
    await OnboardingProfileService.instance.init();
    await LearnerProfilesService.instance.init();
  });

  Future<void> pumpRouter(WidgetTester tester, RouterConfig<Object> config) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp.router(
      routerConfig: config,
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: _l10nDelegates,
    ));
    await tester.pumpAndSettle();
  }

  group('gate', () {
    test('needs the prototype flag and a non-release build', () {
      bool allowed(bool flag, bool release) =>
          BuildFlags.flightPath3dDevEntryAllowed(
              prototypeFlag: flag, releaseMode: release);
      expect(allowed(true, false), isTrue); // debug/profile + flag
      expect(allowed(true, true), isFalse); // release, even with the flag
      expect(allowed(false, false), isFalse); // ordinary debug/UAT build
      expect(allowed(false, true), isFalse); // production release
    });

    test('the compile-time constant follows the rule for this build', () {
      expect(
          BuildFlags.flightPath3dDevEntry,
          BuildFlags.flightPath3dDevEntryAllowed(
              prototypeFlag: BuildFlags.flightPath3dPrototype,
              releaseMode: kReleaseMode));
    });

    test('the route location is under Interactive Labs', () {
      expect(flightPathLab3dLocation, '$_labsPath/flight-path-lab-3d');
    });
  });

  group('app router and hub', () {
    test('3D route is registered exactly when the entry is enabled', () {
      final cfg = appRouter.configuration;
      expect(cfg.findMatch(Uri.parse('$_labsPath/flight-path-lab')).isError,
          isFalse,
          reason: 'the 2D lab route is always registered');
      expect(cfg.findMatch(Uri.parse(flightPathLab3dLocation)).isError,
          !BuildFlags.flightPath3dDevEntry);
    });

    testWidgets('hub shows the developer entry exactly when enabled',
        (tester) async {
      appRouter.go(_labsPath);
      await pumpRouter(tester, appRouter);
      expect(find.byType(InteractiveLabsHubScreen), findsOneWidget);
      expect(find.byKey(_entryKey),
          BuildFlags.flightPath3dDevEntry ? findsOneWidget : findsNothing);
      expect(find.textContaining('Flight Path Lab 3D'),
          BuildFlags.flightPath3dDevEntry ? findsOneWidget : findsNothing);
      // The ordinary 2D entry is always there (its route is checked above).
      expect(find.text('Flight Path Lab'), findsOneWidget);
    });
  });

  testWidgets(
      'flagged build: the entry opens the 3D lab and the explicit exit returns',
      (tester) async {
    final fake = _FakeRenderer();
    final router = GoRouter(initialLocation: _labsPath, routes: [
      GoRoute(
        path: _labsPath,
        builder: (_, __) => const InteractiveLabsHubScreen(),
        routes: [
          GoRoute(
            path: flightPathLab3dSegment,
            builder: (_, __) =>
                FlightPathLab3DScreen(rendererFactory: () => fake),
          ),
        ],
      ),
    ]);
    addTearDown(router.dispose);
    await pumpRouter(tester, router);

    final entry = find.byKey(_entryKey);
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.byType(FlightPathLab3DScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('fake-scene')), findsOneWidget);

    expect(find.byKey(_exitKey), findsOneWidget);
    expect(find.byTooltip('Back'), findsOneWidget);
    await tester.tap(find.byKey(_exitKey));
    await tester.pumpAndSettle();
    expect(find.byType(FlightPathLab3DScreen), findsNothing);
    expect(find.byType(InteractiveLabsHubScreen), findsOneWidget);
    expect(fake.disposed, isTrue);
  }, skip: !BuildFlags.flightPath3dDevEntry);

  testWidgets('exit with nothing to pop goes to the Interactive Labs hub',
      (tester) async {
    final fake = _FakeRenderer();
    final router = GoRouter(initialLocation: '/lab', routes: [
      GoRoute(
        path: '/lab',
        builder: (_, __) => FlightPathLab3DScreen(rendererFactory: () => fake),
      ),
      GoRoute(
        path: _labsPath,
        builder: (_, __) => const Scaffold(body: Text('labs hub')),
      ),
    ]);
    addTearDown(router.dispose);
    await pumpRouter(tester, router);
    expect(find.byType(FlightPathLab3DScreen), findsOneWidget);

    await tester.tap(find.byKey(_exitKey));
    await tester.pumpAndSettle();
    expect(find.text('labs hub'), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, _labsPath);
    expect(fake.disposed, isTrue);
  });
}
