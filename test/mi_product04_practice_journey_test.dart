import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/app/reading_size_text_scaler.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/graph_question.dart';
import 'package:unified_math_tutor/screens/practice/practice_screen.dart';
import 'package:unified_math_tutor/services/continue_learning_destination_resolver.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/mascot_fuel_service.dart';
import 'package:unified_math_tutor/services/practice_availability_resolver.dart';
import 'package:unified_math_tutor/services/practice_context_service.dart';
import 'package:unified_math_tutor/services/practice_pack_question_mapper.dart';
import 'package:unified_math_tutor/services/session_history_service.dart';
import 'package:unified_math_tutor/services/streak_service.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

/// MI-PRODUCT-04 Phase 4: the main practice journey in the integrated build,
/// Topic -> Question -> Validate -> Feedback -> Next -> Progress, on the
/// Pixel 6a and Lenovo 2000x1200 viewports, light and dark, at 1x and 200%
/// Android text, through the app's real MaterialApp builder. The topic step
/// uses the real Topic Drill resolver (KS3 fractions); progress is the
/// session summary plus the recorded session history and streak.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalPreferencesService.instance.init();
    await StreakService.instance.init();
    await MascotFuelService.instance.init();
    PracticeContextService.instance.clear();
  });

  final l10n = lookupAppLocalizations(const Locale('en'));
  const questionsPerSession = 3;

  Future<ResolvedPracticeResume> topicSession(WidgetTester tester) async {
    final outcome = await tester.runAsync(
        () => PracticeAvailabilityResolver.resolveTopicDrill('KS3', 'fractions'));
    expect(outcome, isA<PracticeLoadReady>(), reason: 'topic has questions');
    final records = (outcome! as PracticeLoadReady)
        .records
        .take(questionsPerSession)
        .toList();
    return ResolvedPracticeResume(
      checkpointId: 'mi_product04_journey',
      startedAtUtc: DateTime.utc(2026, 12, 15),
      resumeCount: 0,
      stage: 'KS3',
      topicId: 'fractions',
      questions: records.map(questionFromPackJson).toList(),
      graphsByQuestionId: const <String, GraphQuestion>{},
      currentStep: 0,
      selectedIndices: const [],
    );
  }

  Future<void> tapVisible(WidgetTester tester, Finder f, String what) async {
    expect(f, findsOneWidget, reason: what);
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    expect(f.hitTestable(), findsOneWidget, reason: '$what must be tappable');
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  for (final dark in const [false, true]) {
    for (final scale in const [1.0, 2.0]) {
      for (final (name, size) in const [
        ('Pixel 6a portrait', Size(412, 915)),
        ('Pixel 6a landscape', Size(915, 412)),
        ('Lenovo landscape', Size(1333, 800)),
        ('Lenovo portrait', Size(800, 1333)),
      ]) {
        testWidgets(
            'topic to progress: $name ${scale}x${dark ? ' dark' : ''}',
            (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          final resume = await topicSession(tester);
          await tester.pumpWidget(MaterialApp(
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
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          for (var q = 0; q < questionsPerSession; q++) {
            expect(find.text(l10n.practiceQuestionOf(q + 1)), findsWidgets,
                reason: 'question ${q + 1} shown');
            // Question -> Validate.
            await tapVisible(
                tester, find.byKey(const Key('practiceOption0')), 'option');
            await tapVisible(
                tester, find.text(l10n.practiceCheckAnswer), 'Check Answer');
            // Feedback.
            expect(find.text(l10n.practiceExplanation), findsOneWidget,
                reason: 'feedback with explanation after checking');
            expect(tester.takeException(), isNull);
            // Next (or Finish on the last question).
            final last = q == questionsPerSession - 1;
            await tapVisible(
                tester,
                find.text(last
                    ? l10n.practiceFinishSession
                    : l10n.practiceNextQuestion),
                last ? 'Finish Session' : 'Next Question');
          }

          // Progress.
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 50)));
          await tester.pumpAndSettle();
          expect(find.text(l10n.practiceSummaryTitle), findsOneWidget);
          final history = await tester
              .runAsync(() => SessionHistoryService.instance.load());
          expect(history, hasLength(1));
          expect(history!.single.stage, 'KS3');
          expect(history.single.questions, hasLength(questionsPerSession));
          expect(StreakService.instance.days.value, 1,
              reason: 'one completed session is a 1-day streak');
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
