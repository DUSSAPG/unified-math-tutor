import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

/// Practice Accessibility Closure, F-3: the Pixel 6a acceptance run found
/// every practice selection control reported selected=false to TalkBack —
/// stage chips, mode cards, question-count chips and the answer options.
/// Each one must now be a single named button node in a single-choice
/// group whose selected state follows the learner's choice immediately,
/// reachable by touch, by the accessibility tap action and by keyboard.
/// Answer options must never reveal correctness before Check.
Widget _wrap(Widget child) => MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

SemanticsData _data(WidgetTester tester, Finder f) =>
    tester.getSemantics(f).getSemanticsData();

bool _selected(WidgetTester tester, Finder f) =>
    _data(tester, f).flagsCollection.isSelected == Tristate.isTrue;

/// Exactly one control of [keys] reports selected, and it is [expected].
void _expectOnlySelected(WidgetTester tester, List<Key> keys, Key expected) {
  for (final k in keys) {
    final f = find.byKey(k);
    expect(
      tester.getSemantics(f),
      isSemantics(
        isButton: true,
        isInMutuallyExclusiveGroup: true,
        hasSelectedState: true,
        isSelected: k == expected,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        isFocusable: true,
      ),
      reason: '$k should be ${k == expected ? '' : 'un'}selected',
    );
  }
}

/// The focus node of the InkWell inside the control [key].
FocusNode _focusOf(WidgetTester tester, Key key) => Focus.of(tester.element(
    find.descendant(of: find.byKey(key), matching: find.byType(Ink)).first));

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalPreferencesService.instance.init();
    await StreakService.instance.init();
    await MascotFuelService.instance.init();
  });

  group('practice setup', () {
    final stageKeys = [
      for (final s in const ['KS2', 'KS3', 'KS4', 'KS5'])
        Key('practiceStageChip-$s'),
    ];
    final countKeys = [
      for (final c in const [10, 20, 30]) Key('practiceCountChip-$c'),
    ];

    Future<void> pumpSetup(WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_wrap(const PracticeScreen()));
      await tester.pumpAndSettle();
    }

    testWidgets(
        'stage chips: named single-choice buttons; touch selection '
        'updates the selected state immediately', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSetup(tester);

      for (final s in const ['KS2', 'KS3', 'KS4', 'KS5']) {
        expect(_data(tester, find.byKey(Key('practiceStageChip-$s'))).label, s);
      }
      await tester.tap(find.byKey(stageKeys[1]));
      await tester.pump();
      _expectOnlySelected(tester, stageKeys, stageKeys[1]);
      await tester.tap(find.byKey(stageKeys[3]));
      await tester.pump();
      _expectOnlySelected(tester, stageKeys, stageKeys[3]);
      handle.dispose();
    });

    testWidgets(
        'stage chips: the accessibility tap action (what TalkBack '
        'double-tap sends) selects', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSetup(tester);

      tester.semantics.tap(find.semantics.byLabel('KS4'));
      await tester.pump();
      _expectOnlySelected(tester, stageKeys, stageKeys[2]);
      handle.dispose();
    });

    testWidgets(
        'question-count chips: "<n> QUESTIONS" names, one node each, '
        'selected state follows the choice', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSetup(tester);

      for (final c in const [10, 20, 30]) {
        expect(_data(tester, find.byKey(Key('practiceCountChip-$c'))).label,
            '$c ${l10n.practiceQuestionsLabel}');
        // No second, bare-digit node for the same chip.
        expect(find.semantics.byLabel('$c'), findsNothing);
      }
      _expectOnlySelected(tester, countKeys, countKeys[0]);
      await tester.tap(find.byKey(countKeys[2]));
      await tester.pump();
      _expectOnlySelected(tester, countKeys, countKeys[2]);
      handle.dispose();
    });

    testWidgets('keyboard: a focused chip is activated by Enter and by Space',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSetup(tester);

      _focusOf(tester, countKeys[1]).requestFocus();
      await tester.pump();
      await tester.pump();
      expect(_data(tester, find.byKey(countKeys[1])).flagsCollection.isFocused,
          Tristate.isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      _expectOnlySelected(tester, countKeys, countKeys[1]);

      _focusOf(tester, stageKeys[2]).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      _expectOnlySelected(tester, stageKeys, stageKeys[2]);
      handle.dispose();
    });

    testWidgets(
        'mode cards: title and subtitle in one node, selected state '
        'moves with the choice', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSetup(tester);

      SemanticsFinder card(String title) => find.semantics.byPredicate(
          (n) => n.getSemanticsData().label.startsWith(title),
          describeMatch: (_) => 'mode card "$title"');
      bool cardSelected(String title) =>
          card(title)
              .evaluate()
              .single
              .getSemanticsData()
              .flagsCollection
              .isSelected ==
          Tristate.isTrue;

      final quick = l10n.practiceModeQuickStart;
      final timed = l10n.practiceModeTimedChallenge;
      expect(card(quick), findsOne);
      expect(card(quick).evaluate().single.getSemanticsData().label,
          contains(l10n.practiceModeQuickStartSub));
      expect(card(timed), findsOne);
      // Plain setup opens with no mode chosen: nothing may claim selection.
      expect(cardSelected(quick), isFalse);
      expect(cardSelected(timed), isFalse);

      await tester.tap(find.text(quick));
      await tester.pump();
      expect(cardSelected(quick), isTrue);
      expect(cardSelected(timed), isFalse);

      await tester.tap(find.text(timed));
      await tester.pump();
      expect(cardSelected(quick), isFalse);
      expect(cardSelected(timed), isTrue);
      final d = card(timed).evaluate().single.getSemanticsData();
      expect(d.flagsCollection.isButton, isTrue);
      expect(d.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(d.hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });

    testWidgets('exam chips (Exam Simulator at KS4): selection is exposed',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSetup(tester);

      await tester.tap(find.byKey(stageKeys[2]));
      await tester.pump();
      await tester.tap(find.text(l10n.practiceModeExamSimulator));
      await tester.pumpAndSettle();

      const foundation = Key('practiceExamChip-gcseFoundation');
      const higher = Key('practiceExamChip-gcseHigher');
      expect(_selected(tester, find.byKey(foundation)), isFalse);
      await tester.tap(find.byKey(foundation));
      await tester.pump();
      _expectOnlySelected(tester, const [foundation, higher], foundation);
      expect(_data(tester, find.byKey(foundation)).label,
          l10n.availabilityGcseFoundationOption);
      handle.dispose();
    });
  });

  group('practice session answer options', () {
    Future<ResolvedPracticeResume> realResume(WidgetTester tester) async {
      final outcome = await tester.runAsync(
        () => PracticeAvailabilityResolver.resolveQuickStart('KS3'),
      );
      final records = (outcome as PracticeLoadReady).records.take(3).toList();
      return ResolvedPracticeResume(
        checkpointId: 'f3_semantics',
        startedAtUtc: DateTime.utc(2026, 1, 1),
        resumeCount: 0,
        stage: 'KS3',
        topicId: null,
        questions: records.map(questionFromPackJson).toList(),
        graphsByQuestionId: const <String, GraphQuestion>{},
        currentStep: 0,
        selectedIndices: const [],
      );
    }

    testWidgets(
        'each option is one named button; the learner\'s choice is '
        'selected; correctness is never exposed before Check', (tester) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final resume = await realResume(tester);
      final q = resume.questions.first;
      await tester.pumpWidget(_wrap(PracticeScreen(resumeFrom: resume)));
      await tester.pumpAndSettle();

      final keys = [
        for (var i = 0; i < q.options.length; i++) Key('practiceOption$i'),
      ];
      const letters = ['A', 'B', 'C', 'D'];
      final before = <String>[];
      for (var i = 0; i < keys.length; i++) {
        final d = _data(tester, find.byKey(keys[i]));
        expect(d.label, contains(letters[i]));
        expect(d.label, contains(MathNotationFormatter.format(q.options[i])));
        expect(d.flagsCollection.isSelected, Tristate.isFalse,
            reason: 'nothing is chosen yet');
        before.add('${d.label}|${d.value}|${d.hint}');
      }

      final correct = q.correctIndex;
      final wrong = (correct + 1) % keys.length;

      await tester.tap(find.byKey(keys[correct]));
      await tester.pump();
      _expectOnlySelected(tester, keys, keys[correct]);
      final correctChosen = _data(tester, find.byKey(keys[correct]));

      // TalkBack double-tap path on another option moves the selection.
      tester.semantics.tap(find.semantics.byPredicate((n) =>
          n.getSemanticsData().label ==
          _data(tester, find.byKey(keys[wrong])).label));
      await tester.pump();
      _expectOnlySelected(tester, keys, keys[wrong]);
      final wrongChosen = _data(tester, find.byKey(keys[wrong]));

      // A selected correct option and a selected wrong option are
      // indistinguishable before Check: same flags, same actions, and the
      // label/value/hint are exactly what they were before any choice.
      expect(wrongChosen.flagsCollection, correctChosen.flagsCollection);
      expect(wrongChosen.actions, correctChosen.actions);
      for (var i = 0; i < keys.length; i++) {
        final d = _data(tester, find.byKey(keys[i]));
        expect('${d.label}|${d.value}|${d.hint}', before[i],
            reason: 'option $i text must not change before Check');
      }

      // Keyboard: focus the correct option and press Enter.
      _focusOf(tester, keys[correct]).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      _expectOnlySelected(tester, keys, keys[correct]);

      // After Check the options are locked (disabled), the choice stays
      // selected, and marking proceeds as before.
      await tester.tap(find.text(l10n.practiceCheckAnswer));
      await tester.pumpAndSettle();
      for (var i = 0; i < keys.length; i++) {
        final d = _data(tester, find.byKey(keys[i]));
        expect(d.flagsCollection.isEnabled, Tristate.isFalse);
        expect(d.flagsCollection.isSelected,
            i == correct ? Tristate.isTrue : Tristate.isFalse);
        expect(d.hasAction(SemanticsAction.tap), isFalse);
      }
      expect(find.text(l10n.practiceNextQuestion), findsOneWidget);

      // Next question: a fresh, unselected set.
      await tester.tap(find.text(l10n.practiceNextQuestion));
      await tester.pumpAndSettle();
      expect(_data(tester, find.byKey(keys[0])).flagsCollection.isSelected,
          Tristate.isFalse);
      expect(_data(tester, find.byKey(keys[0])).flagsCollection.isEnabled,
          Tristate.isTrue);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  });
}
