import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_shared_models/question_item.dart';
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

/// Practice Accessibility Closure finalisation — the four approved
/// refinements to the practice session view:
///  1. Exit is one accessible, keyboard-operable button (F-5a);
///  2. the topic heading never shows a raw internal skill id (F-5b);
///  3. portrait starts every new question at the top (N-1);
///  4. after Check, the learner's chosen option exposes correct/incorrect
///     with existing localised feedback, announced once (N-2).
const _portrait = Size(412, 915);
const _landscape = Size(915, 412);

QuestionItem _q(String id, String topic, {int correct = 1}) => QuestionItem(
      id: id,
      question: 'What is 6 + $id?',
      options: const ['10', '11', '12', '13'],
      correctIndex: correct,
      explanation: 'Add the ones.',
      topic: topic,
      difficulty: 'easy',
    );

ResolvedPracticeResume _resume(List<QuestionItem> questions) =>
    ResolvedPracticeResume(
      checkpointId: 'finalisation',
      startedAtUtc: DateTime.utc(2026, 1, 1),
      resumeCount: 0,
      stage: 'KS2',
      topicId: null,
      questions: questions,
      graphsByQuestionId: const <String, GraphQuestion>{},
      currentStep: 0,
      selectedIndices: const [],
    );

Future<void> _pump(
  WidgetTester tester,
  ResolvedPracticeResume resume, {
  Size size = _portrait,
  double scale = 1.0,
  Locale? locale,
}) async {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    builder: readingSizeAppBuilder,
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: PracticeScreen(
            key: ValueKey('$size-$scale-$locale'), resumeFrom: resume),
      ),
    ),
  ));
  // The topic heading resolves the real catalog asset asynchronously.
  await tester
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  await tester.pumpAndSettle();
}

SemanticsData _data(WidgetTester tester, Finder f) =>
    tester.getSemantics(f).getSemanticsData();

FocusNode _focusUnder(WidgetTester tester, Finder f) => Focus.of(
    tester.element(find.descendant(of: f, matching: find.byType(Icon)).first));

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalPreferencesService.instance.init();
    await StreakService.instance.init();
    await MascotFuelService.instance.init();
  });

  group('Exit (F-5a)', () {
    final exit = find.byKey(const Key('practiceExitControl'));

    testWidgets('one named button node, focusable, no duplicate',
        (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _resume([_q('1', 'Fractions')]));

      expect(
        tester.getSemantics(exit),
        isSemantics(
          label: l10n.practiceExit,
          isButton: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
      expect(find.semantics.byLabel(l10n.practiceExit), findsOne,
          reason: 'the label must not be a second, separate node');
      handle.dispose();
    });

    testWidgets(
        'touch, accessibility tap, Enter and Space all open the '
        'same confirmation; Cancel keeps the session', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _resume([_q('1', 'Fractions')]));

      Future<void> expectConfirmationThenCancel() async {
        await tester.pumpAndSettle();
        expect(find.text(l10n.practiceExitSessionTitle), findsOneWidget);
        await tester.tap(find.text(l10n.commonCancel));
        await tester.pumpAndSettle();
        expect(find.text(l10n.practiceExitSessionTitle), findsNothing);
        expect(find.byKey(const Key('practiceOption0')), findsOneWidget,
            reason: 'still in the session after Cancel');
      }

      await tester.tap(exit);
      await expectConfirmationThenCancel();

      tester.semantics.tap(find.semantics.byLabel(l10n.practiceExit));
      await expectConfirmationThenCancel();

      for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
        _focusUnder(tester, exit).requestFocus();
        await tester.pump();
        await tester.pump();
        expect(_data(tester, exit).flagsCollection.isFocused, Tristate.isTrue);
        await tester.sendKeyEvent(key);
        await expectConfirmationThenCancel();
      }
      handle.dispose();
    });
  });

  group('topic heading (F-5b)', () {
    final pill = find.byKey(const Key('practiceTopicPill'));

    testWidgets(
        'a raw internal skill id is never shown; the localised '
        'Mixed Review label is used instead', (tester) async {
      final questions = [_q('1', 'linear_equations_basic')];
      await _pump(tester, _resume(questions));

      expect(find.descendant(of: pill, matching: find.byType(Text)),
          findsOneWidget);
      expect(
          find.descendant(
              of: pill, matching: find.text(l10n.practiceMixedReview)),
          findsOneWidget);
      expect(find.text('linear_equations_basic'), findsNothing);
      expect(find.textContaining('linear_equations'), findsNothing);
      // The stored topic is untouched (progress/analytics keep stable ids).
      expect(questions.single.topic, 'linear_equations_basic');
    });

    testWidgets('a known topic shows its catalog display title',
        (tester) async {
      await _pump(tester, _resume([_q('1', 'Fractions multiply/divide')]));
      expect(find.descendant(of: pill, matching: find.text('Fractions')),
          findsOneWidget);
    });

    testWidgets(
        'Swiss German: catalog title for a known topic, the de-CH '
        'Mixed Review string for an unknown one — no English fallback text',
        (tester) async {
      final de = lookupAppLocalizations(const Locale('de', 'CH'));
      await _pump(
        tester,
        _resume([_q('1', 'Fractions'), _q('2', 'linear_equations_basic')]),
        locale: const Locale('de', 'CH'),
      );
      final title = tester
          .widget<Text>(find.descendant(of: pill, matching: find.byType(Text)))
          .data;
      expect(title, isNot('Fractions'));
      expect(title, isNotEmpty);

      await tester.tap(find.byKey(const Key('practiceOption1')));
      await tester.pump();
      await tester.tap(find.text(de.practiceCheckAnswer));
      await tester.pumpAndSettle();
      await tester.tap(find.text(de.practiceNextQuestion));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
      expect(
          find.descendant(
              of: pill, matching: find.text(de.practiceMixedReview)),
          findsOneWidget);
      expect(find.text('linear_equations_basic'), findsNothing);
      expect(find.text(l10n.practiceMixedReview), findsNothing,
          reason: 'no hard-coded English on the Swiss screen');
    });
  });

  group('portrait scroll reset (N-1)', () {
    Future<ResolvedPracticeResume> realResume(WidgetTester tester) async {
      final outcome = await tester.runAsync(
          () => PracticeAvailabilityResolver.resolveQuickStart('KS4'));
      final records = (outcome as PracticeLoadReady).records.take(4).toList();
      return _resume(records.map(questionFromPackJson).toList());
    }

    ScrollPosition position(WidgetTester tester) => tester
        .state<ScrollableState>(find
            .ancestor(
                of: find.byKey(const Key('practiceOption0')),
                matching: find.byType(Scrollable))
            .first)
        .position;

    /// The question's first line is inside the scroll viewport (a long
    /// question at 2.0x may extend below it, so this checks its top edge).
    void expectQuestionTopVisible(
        WidgetTester tester, QuestionItem q, String what) {
      final text = find.text(MathNotationFormatter.format(q.question));
      final viewport = tester.getRect(
          find.ancestor(of: text, matching: find.byType(Scrollable)).first);
      final top = tester.getRect(text).top;
      expect(top, greaterThanOrEqualTo(viewport.top), reason: what);
      expect(top + 20, lessThan(viewport.bottom), reason: what);
    }

    testWidgets(
        'each new question starts at the top; choosing and checking '
        'an answer keep the position', (tester) async {
      final resume = await realResume(tester);
      await _pump(tester, resume, scale: 2.0);

      for (var n = 0; n < resume.questions.length - 1; n++) {
        final q = resume.questions[n];
        expect(position(tester).pixels, 0,
            reason: 'question ${n + 1} starts at the top');
        expectQuestionTopVisible(tester, q, 'question ${n + 1}');

        final last = find.byKey(Key('practiceOption${q.options.length - 1}'));
        await tester.ensureVisible(last);
        await tester.pumpAndSettle();
        final scrolled = position(tester).pixels;
        expect(scrolled, greaterThan(0),
            reason: 'at 2.0x the options need scrolling (test precondition)');

        await tester.tap(last);
        await tester.pumpAndSettle();
        expect(position(tester).pixels, scrolled,
            reason: 'selecting an answer must not reset the scroll');

        await tester.tap(find.text(l10n.practiceCheckAnswer));
        await tester.pumpAndSettle();
        expect(position(tester).pixels, greaterThanOrEqualTo(scrolled - 0.5),
            reason: 'checking (explanation revealed) must not reset it');

        await tester.tap(find.text(l10n.practiceNextQuestion));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      final finalQ = resume.questions.last;
      expect(position(tester).pixels, 0);
      expectQuestionTopVisible(tester, finalQ, 'last question');
    });
  });

  group('correctness feedback after Check (N-2)', () {
    for (final (orientation, size) in const [
      ('portrait', _portrait),
      ('landscape', _landscape),
    ]) {
      Iterable<SemanticsNode> liveRegions(WidgetTester tester) => find.semantics
          .byPredicate((n) => n.getSemanticsData().flagsCollection.isLiveRegion)
          .evaluate();

      testWidgets('$orientation: correct submission', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(
            tester, _resume([_q('1', 'Fractions'), _q('2', 'Fractions')]),
            size: size);
        final chosen = find.byKey(const Key('practiceOption1'));

        await tester.tap(chosen);
        await tester.pump();
        expect(_data(tester, chosen).value, isEmpty,
            reason: 'no correctness before Check');
        expect(liveRegions(tester), isEmpty);

        await tester.tap(find.text(l10n.practiceCheckAnswer));
        await tester.pumpAndSettle();
        final d = _data(tester, chosen);
        expect(d.value, l10n.mascotSuccess);
        expect(d.flagsCollection.isLiveRegion, isTrue);
        expect(d.flagsCollection.isSelected, Tristate.isTrue);
        expect(liveRegions(tester), hasLength(1),
            reason: 'announced once, by one node');
        for (final i in const [0, 2, 3]) {
          expect(_data(tester, find.byKey(Key('practiceOption$i'))).value,
              isEmpty);
        }
        if (orientation == 'landscape') {
          // The inline badge stays visible but is not read a second time.
          expect(find.byKey(const Key('compactCorrectBadge')), findsOneWidget);
          expect(find.semantics.byPredicate((n) {
            final s = n.getSemanticsData();
            return s.label.contains(l10n.mascotSuccess) ||
                s.value.contains(l10n.mascotSuccess);
          }), findsOne);
        }

        await tester.tap(find.text(l10n.practiceNextQuestion));
        await tester.pumpAndSettle();
        expect(_data(tester, find.byKey(const Key('practiceOption1'))).value,
            isEmpty,
            reason: 'feedback cleared on the next question');
        expect(liveRegions(tester), isEmpty);
        handle.dispose();
      });

      testWidgets('$orientation: incorrect submission', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(
            tester, _resume([_q('1', 'Fractions'), _q('2', 'Fractions')]),
            size: size);
        final wrong = find.byKey(const Key('practiceOption3'));

        await tester.tap(wrong);
        await tester.pump();
        expect(_data(tester, wrong).value, isEmpty);

        await tester.tap(find.text(l10n.practiceCheckAnswer));
        await tester.pumpAndSettle();
        final d = _data(tester, wrong);
        expect(d.value, l10n.mascotEncouragement);
        expect(d.value, isNot(l10n.mascotSuccess));
        expect(d.flagsCollection.isLiveRegion, isTrue);
        expect(liveRegions(tester), hasLength(1));
        expect(find.byKey(const Key('compactCorrectBadge')), findsNothing);
        // Visual feedback unchanged: the wrong choice and the revealed
        // correct option keep their icons.
        expect(find.byIcon(Icons.cancel), findsOneWidget);
        expect(find.byIcon(Icons.check_circle), findsOneWidget);
        handle.dispose();
      });
    }
  });
}
