import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
import 'package:unified_math_tutor/services/practice_pack_question_mapper.dart';
import 'package:unified_math_tutor/services/streak_service.dart';
import 'package:unified_math_tutor/shared/math_notation_formatter.dart';
import 'package:unified_math_tutor/widgets/mascot_card.dart';

/// Practice Accessibility Closure, L-1: on the Pixel 6a in landscape at
/// Android's 2.0x font size the session left a ~30 px answer band, the
/// question scrolled away while scrolling the options, and question 2
/// showed no option at all. These tests frame PracticeScreen the way the
/// real home shell does during a session (56 dp AppBar, 16 dp content
/// padding, status/navigation-bar insets — the bottom nav is hidden in a
/// session), so the body is the real ~280 dp tall, not the bare 412.
///
/// At 1.0x, 1.6x and 2.0x, KS2–KS5: no text cut short, the question
/// visible with no scrolling and still in place after scrolling every
/// option, every option reachable and tappable, Check and Next pinned on
/// screen, and question 2 showing its first option without scrolling.
/// Portrait at 2.0x keeps the original stacked layout.
const _landscape = Size(915, 412);
const _portrait = Size(412, 915);

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalPreferencesService.instance.init();
    await StreakService.instance.init();
    await MascotFuelService.instance.init();
  });

  Future<ResolvedPracticeResume> realResumeFor(
      WidgetTester tester, String stage) async {
    final outcome = await tester.runAsync(
      () => PracticeAvailabilityResolver.resolveQuickStart(stage),
    );
    final records = (outcome as PracticeLoadReady).records.take(5).toList();
    return ResolvedPracticeResume(
      checkpointId: 'l1_$stage',
      startedAtUtc: DateTime.utc(2026, 1, 1),
      resumeCount: 0,
      stage: stage,
      topicId: null,
      questions: records.map(questionFromPackJson).toList(),
      graphsByQuestionId: const <String, GraphQuestion>{},
      currentStep: 0,
      selectedIndices: const [],
    );
  }

  Future<void> pumpShellFramed(WidgetTester tester, Size size, double scale,
      ResolvedPracticeResume resume) async {
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    // Status bar on top, gesture-navigation bar at the bottom.
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 20);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: readingSizeAppBuilder,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        appBar: AppBar(title: const Text('Practice')),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: PracticeScreen(
                key: ValueKey('${resume.stage}-$size-$scale'),
                resumeFrom: resume),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  void expectNoTruncatedText(WidgetTester tester, String where) {
    for (final p in tester.renderObjectList<RenderParagraph>(find.descendant(
        of: find.byType(PracticeScreen), matching: find.byType(RichText)))) {
      expect(p.didExceedMaxLines, isFalse,
          reason: '"${p.text.toPlainText()}" is cut short ($where)');
    }
  }

  /// [f] is fully on screen (inside the view, below the AppBar).
  void expectOnScreen(WidgetTester tester, Finder f, Size size, String what) {
    final r = tester.getRect(f);
    expect(r.top, greaterThanOrEqualTo(24 + 56 - 0.5), reason: '$what top');
    expect(r.bottom, lessThanOrEqualTo(size.height - 20 + 0.5),
        reason: '$what bottom');
    expect(f.hitTestable(), findsOneWidget, reason: '$what tappable');
  }

  for (final scale in const [1.0, 1.6, 2.0]) {
    for (final stage in const ['KS2', 'KS3', 'KS4', 'KS5']) {
      testWidgets('$stage landscape session at Android ${scale}x',
          (tester) async {
        final resume = await realResumeFor(tester, stage);
        await pumpShellFramed(tester, _landscape, scale, resume);
        expect(tester.takeException(), isNull);
        // System text scaling is respected, never reduced.
        expect(
            MediaQuery.textScalerOf(tester.element(find.byType(PracticeScreen)))
                .scale(10),
            closeTo(10 * scale, 1e-9));
        expect(find.byType(MascotCard), findsNothing);
        expectNoTruncatedText(tester, 'unanswered');

        final q = resume.questions.first;
        final question = find.text(MathNotationFormatter.format(q.question));
        final questionPane = find.byKey(const Key('practiceQuestionPane'));
        final optionsPane = find.byKey(const Key('practiceOptionsPane'));
        expect(questionPane, findsOneWidget);
        expect(optionsPane, findsOneWidget);
        // Panes sit side by side, not nested.
        expect(find.descendant(of: optionsPane, matching: questionPane),
            findsNothing);
        expect(find.descendant(of: questionPane, matching: optionsPane),
            findsNothing);

        // The question starts on screen with no scrolling.
        final qTop = tester.getRect(question).top;
        expect(qTop, lessThan(tester.getRect(questionPane).bottom));
        expect(qTop, greaterThanOrEqualTo(tester.getRect(questionPane).top));

        // A real answer band, not ~30 px: at least one whole option fits.
        final paneRect = tester.getRect(optionsPane);
        expect(paneRect.height, greaterThanOrEqualTo(120),
            reason: 'answer band is ${paneRect.height} px');
        final first = find.byKey(const Key('practiceOption0'));
        expect(tester.getRect(first).top, greaterThanOrEqualTo(paneRect.top));
        expect(tester.getRect(first).bottom,
            lessThanOrEqualTo(paneRect.bottom + 0.5),
            reason: 'first option fully visible without scrolling');

        // Check is pinned on screen before any scrolling.
        final check = find.text(l10n.practiceCheckAnswer);
        expectOnScreen(tester, check, _landscape, 'Check Answer');

        // Every option is reachable; scrolling the options never moves the
        // question.
        for (var i = 0; i < q.options.length; i++) {
          final option = find.byKey(Key('practiceOption$i'));
          await tester.ensureVisible(option);
          await tester.pumpAndSettle();
          expect(option.hitTestable(), findsOneWidget, reason: 'option $i');
          expect(tester.getRect(question).top, closeTo(qTop, 0.01),
              reason: 'question stays put while option $i is scrolled to');
        }

        final last = find.byKey(Key('practiceOption${q.options.length - 1}'));
        await tester.tap(last);
        await tester.pumpAndSettle();
        expectOnScreen(tester, check, _landscape, 'Check Answer');
        await tester.tap(check);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expectNoTruncatedText(tester, 'after checking');

        final next = find.text(l10n.practiceNextQuestion);
        expectOnScreen(tester, next, _landscape, 'Next Question');
        await tester.tap(next);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Question 2: question and first option visible, no scrolling.
        final q2 = resume.questions[1];
        final q2Text = find.text(MathNotationFormatter.format(q2.question));
        expect(q2Text, findsOneWidget);
        expect(tester.getRect(q2Text).top,
            lessThan(tester.getRect(questionPane).bottom));
        final q2First = find.byKey(const Key('practiceOption0'));
        expect(q2First.hitTestable(), findsOneWidget,
            reason: 'question 2 shows an option without scrolling');
        expect(tester.getRect(q2First).bottom,
            lessThanOrEqualTo(tester.getRect(optionsPane).bottom + 0.5));
        expectNoTruncatedText(tester, 'question 2');
      });
    }
  }

  testWidgets(
      'correct answer at 2.0x landscape: the inline badge wraps '
      'rather than cutting the message, and never covers Next', (tester) async {
    final resume = await realResumeFor(tester, 'KS2');
    await pumpShellFramed(tester, _landscape, 2.0, resume);
    final correct =
        find.byKey(Key('practiceOption${resume.questions.first.correctIndex}'));
    await tester.ensureVisible(correct);
    await tester.pumpAndSettle();
    await tester.tap(correct);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.practiceCheckAnswer));
    await tester.pumpAndSettle();

    final badge = find.byKey(const Key('compactCorrectBadge'));
    expect(badge, findsOneWidget);
    expectNoTruncatedText(tester, 'correct badge');
    final next = find.text(l10n.practiceNextQuestion);
    expect(tester.getRect(badge).overlaps(tester.getRect(next)), isFalse);
    expectOnScreen(tester, next, _landscape, 'Next Question');
  });

  for (final stage in const ['KS2', 'KS5']) {
    testWidgets('$stage portrait at 2.0x keeps the stacked layout',
        (tester) async {
      final resume = await realResumeFor(tester, stage);
      await pumpShellFramed(tester, _portrait, 2.0, resume);
      expect(tester.takeException(), isNull);
      expect(find.byType(MascotCard), findsOneWidget);
      expect(find.byKey(const Key('practiceQuestionPane')), findsNothing);
      expect(find.byKey(const Key('practiceOptionsPane')), findsNothing);
      expectNoTruncatedText(tester, 'portrait');

      final q = resume.questions.first;
      for (var i = 0; i < q.options.length; i++) {
        final option = find.byKey(Key('practiceOption$i'));
        await tester.ensureVisible(option);
        await tester.pumpAndSettle();
        expect(option.hitTestable(), findsOneWidget, reason: 'option $i');
      }
      await tester.tap(find.byKey(const Key('practiceOption0')));
      await tester.pumpAndSettle();
      final check = find.text(l10n.practiceCheckAnswer);
      expectOnScreen(tester, check, _portrait, 'Check Answer');
    });
  }
}
