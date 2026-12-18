import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/continue_learning_checkpoint.dart';
import 'package:unified_math_tutor/models/practice_session_restoration_payload.dart';
import 'package:unified_math_tutor/screens/practice/practice_screen.dart';
import 'package:unified_math_tutor/services/continue_learning_destination_resolver.dart';
import 'package:unified_math_tutor/services/continue_learning_service.dart';
import 'package:unified_math_tutor/services/curriculum_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/mascot_fuel_service.dart';
import 'package:unified_math_tutor/services/practice_availability_resolver.dart';
import 'package:unified_math_tutor/services/practice_context_service.dart';
import 'package:unified_math_tutor/services/streak_service.dart';

/// Topic Drill Heading Correction — real-content cases, kept apart from
/// practice_topic_drill_heading_test.dart so each file makes its first real
/// pack load outside a widget test's fake-async zone (rootBundle caches the
/// load future; one left in flight by an ended widget test never completes).
/// The resolver runs in a plain test first, so the later widget tests only
/// ever read already-completed cached loads.
const _enGb = Locale('en', 'GB');
const _deCh = Locale('de', 'CH');

final _pill = find.byKey(const Key('practiceTopicPill'));

Widget _app(Widget child, {Locale locale = _enGb}) => MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Lets the real catalog (and pack) assets load, then settles.
Future<void> _settleAssets(WidgetTester tester) async {
  await tester
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  await tester.pumpAndSettle();
}

Future<void> _pumpResume(
  WidgetTester tester,
  ResolvedPracticeResume resume, {
  Locale locale = _enGb,
}) async {
  _phone(tester);
  await tester.pumpWidget(_app(
    PracticeScreen(key: ValueKey('$locale'), resumeFrom: resume),
    locale: locale,
  ));
  await _settleAssets(tester);
}

/// Real-content flows: poll (not pumpAndSettle) while packs load.
Future<void> _pumpUntil(WidgetTester tester, bool Function() done) async {
  await tester.pump();
  for (var i = 0; i < 600 && !done(); i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
  }
}

String _heading(WidgetTester tester) => tester
    .widget<Text>(find.descendant(of: _pill, matching: find.byType(Text)))
    .data!;

void main() {
  final en = lookupAppLocalizations(_enGb);
  final de = lookupAppLocalizations(_deCh);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalPreferencesService.instance.init();
    await StreakService.instance.init();
    await MascotFuelService.instance.init();
    await CurriculumService.instance.select('ks2');
    PracticeContextService.instance.clear();
  });

  group('real content', () {
    ResolvedPracticeResume? realResume;
    test('a resolved real checkpoint carries each record topicId', () async {
      final outcome = await PracticeAvailabilityResolver.resolveTopicDrill(
          'KS2', 'fractions');
      final ids = [
        for (final r in (outcome as PracticeLoadReady).records.take(3))
          r['id'] as String,
      ];
      realResume =
          await ContinueLearningDestinationResolver.resolvePracticeSession(
        ContinueLearningCheckpoint(
          schemaVersion: ContinueLearningCheckpoint.currentSchemaVersion,
          checkpointId: 'real',
          learnerScopeId:
              ContinueLearningService.instance.currentLearnerScopeId,
          activityType: ContinueLearningActivityType.practiceSession,
          contentVersion: 'ks2',
          curriculumLevel: 'KS2',
          topicId: null,
          currentStep: 0,
          totalSteps: ids.length,
          startedAtUtc: DateTime.utc(2026, 1, 1),
          updatedAtUtc: DateTime.utc(2026, 1, 1),
          resumeCount: 0,
          restorationPayload: PracticeSessionRestorationPayload(
            questionIds: ids,
            selectedIndices: const [],
          ).toJson(),
        ),
      );
      expect(realResume, isNotNull);
      expect(realResume!.topicIdsByQuestionId,
          {for (final id in ids) id: 'fractions'});
      expect(realResume!.questions.map((q) => q.topic).toSet(),
          {'fractions_of_amount'});
      expect(realResume!.topicId, isNull);
    });

    testWidgets(
        'that resumed checkpoint shows the Swiss German title with no '
        'session topic', (tester) async {
      await _pumpResume(tester, realResume!, locale: _deCh);
      expect(_heading(tester), 'Brueche');
      expect(find.text(de.practiceMixedReview), findsNothing);
    });

    testWidgets(
        'Timed Challenge: countdown ticks do not repeat the catalog lookup',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const PracticeScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text(en.practiceModeTimedChallenge));
      await tester.pumpAndSettle();
      final start = find.widgetWithText(FilledButton, en.practiceStartButton);
      await tester.ensureVisible(start);
      await tester.tap(start);
      await _pumpUntil(tester, () => _pill.evaluate().isNotEmpty);
      // A topic-less KS2 session genuinely mixes topics: tagged rows show
      // their catalog title, and the untagged arithmetic rows
      // (addition_subtraction, multiplication_division) have no display
      // title, so they show Mixed Review — never the raw skill.
      final heading = _heading(tester);
      expect(['Fractions', 'Decimals', 'Percentages', en.practiceMixedReview],
          contains(heading));
      expect(heading, isNot(contains('_')));
      expect(heading, isNot(PracticeContextService.instance.current?.topic));

      final lookups = debugPracticeTopicHeadingLookups;
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(seconds: 1));
        expect(_pill, findsOneWidget, reason: 'the heading never flickers');
      }
      expect(find.text('7:27'), findsOneWidget, reason: 'the timer ticked');
      expect(debugPracticeTopicHeadingLookups, lookups);

      await tester.pumpWidget(const SizedBox());
    });
  });
}
