import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/screens/home/home_shell.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/mascot_fuel_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'package:unified_math_tutor/services/streak_service.dart';

/// MI-PRODUCT-03 O-1: a fresh isolated install showed "5 Day Streak".
///
/// Root cause: Home's zero-day fallback rendered the localisation key
/// `homeStreakDays`, whose template value is the placeholder copy
/// "5 Day Streak" (with matching "5 …" translations). StreakService itself
/// correctly reported 0. Home now always renders the real count through
/// `homeStreakCount`.
///
/// These tests pin the streak contract without touching how stored history
/// is read: fresh profile, one day, consecutive days, a missed day, restart,
/// and learner switching (the streak is device-wide; it is not per learner).
const _countKey = 'learning_streak_days';
const _lastKey = 'learning_streak_last_completion';

DateTime _day(int d) => DateTime(2026, 12, d, 18, 30);

Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

Widget _homeApp() => MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: HomeTabContent()),
    );

void main() {
  final streak = StreakService.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    streak.clock = () => _day(1);
    await streak.init();
    streak.celebrationSerial.value = 0;
    streak.lastMilestone.value = null;
  });

  tearDown(() => streak.clock = DateTime.now);

  group('StreakService', () {
    test('fresh profile: no earned streak and nothing written', () async {
      expect(streak.days.value, 0);
      final p = await _prefs();
      expect(p.containsKey(_countKey), isFalse);
      expect(p.containsKey(_lastKey), isFalse);
    });

    test('one completed practice day is a 1-day streak; a second session '
        'the same day does not add to it', () async {
      await streak.recordSessionCompletion();
      expect(streak.days.value, 1);
      streak.clock = () => _day(1).add(const Duration(hours: 3));
      expect(await streak.recordSessionCompletion(), isFalse);
      expect(streak.days.value, 1);
      expect((await _prefs()).getInt(_countKey), 1);
    });

    test('consecutive days count up, and day 7 is a milestone', () async {
      var milestone = false;
      for (var d = 1; d <= 7; d++) {
        streak.clock = () => _day(d);
        milestone = await streak.recordSessionCompletion();
      }
      expect(streak.days.value, 7);
      expect(milestone, isTrue);
      expect(streak.lastMilestone.value, 7);
    });

    test('a missed day restarts the streak at the next completion; the '
        'stored history is not rewritten in between', () async {
      for (final d in [1, 2, 3]) {
        streak.clock = () => _day(d);
        await streak.recordSessionCompletion();
      }
      expect(streak.days.value, 3);

      // Day 4 missed. Re-opening the app on day 5 only reads the history.
      streak.clock = () => _day(5);
      await streak.init();
      expect(streak.days.value, 3);
      expect((await _prefs()).getInt(_countKey), 3);

      await streak.recordSessionCompletion();
      expect(streak.days.value, 1);
    });

    test('restart: the streak survives a fresh init (persistence)', () async {
      for (final d in [1, 2]) {
        streak.clock = () => _day(d);
        await streak.recordSessionCompletion();
      }
      streak.days.value = 0; // simulate a cold process
      await streak.init();
      expect(streak.days.value, 2);

      streak.clock = () => _day(3);
      await streak.recordSessionCompletion();
      expect(streak.days.value, 3);
    });

    test('existing learner history is read unchanged', () async {
      final stored = <String, Object>{
        _countKey: 12,
        _lastKey: DateTime(2026, 12, 14).toIso8601String(),
      };
      SharedPreferences.setMockInitialValues(stored);
      await streak.init();
      expect(streak.days.value, 12);
      final p = await _prefs();
      expect(p.getInt(_countKey), 12);
      expect(p.getString(_lastKey), stored[_lastKey]);
    });

    test('switching learner does not alter or reset the device streak',
        () async {
      for (final d in [1, 2]) {
        streak.clock = () => _day(d);
        await streak.recordSessionCompletion();
      }
      await OnboardingProfileService.instance.init();
      await LearnerProfilesService.instance.init();
      final a = await LearnerProfilesService.instance.addLearner('Ari');
      final b = await LearnerProfilesService.instance.addLearner('Bo');
      await LearnerProfilesService.instance.setActiveLearner(b);
      expect(streak.days.value, 2);
      await LearnerProfilesService.instance.setActiveLearner(a);
      expect(streak.days.value, 2);
      expect((await _prefs()).getInt(_countKey), 2);
    });
  });

  group('Home streak label', () {
    setUp(() async {
      await LocalPreferencesService.instance.init();
      await MascotFuelService.instance.init();
    });

    testWidgets('fresh install: shows 0, never the "5 Day Streak" '
        'placeholder', (tester) async {
      await tester.pumpWidget(_homeApp());
      await tester.pumpAndSettle();
      expect(find.textContaining('5 Day Streak'), findsNothing);
      expect(find.textContaining('5 day streak'), findsNothing);
      expect(find.text('0 day streak'), findsWidgets);
    });

    testWidgets('after real practice days the label shows the earned count',
        (tester) async {
      for (final d in [1, 2, 3]) {
        streak.clock = () => _day(d);
        await streak.recordSessionCompletion();
      }
      await tester.pumpWidget(_homeApp());
      await tester.pumpAndSettle();
      expect(find.text('3 day streak'), findsWidgets);
      expect(find.text('0 day streak'), findsNothing);
    });
  });
}
