import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_shared_models/question_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:unified_math_tutor/models/graph_question.dart';
import 'package:unified_math_tutor/screens/practice/practice_screen.dart';
import 'package:unified_math_tutor/services/continue_learning_destination_resolver.dart';
import 'package:unified_math_tutor/services/curriculum_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/mascot_fuel_service.dart';
import 'package:unified_math_tutor/services/practice_context_service.dart';
import 'package:unified_math_tutor/services/practice_pack_question_mapper.dart';
import 'package:unified_math_tutor/services/streak_service.dart';

/// Topic Drill Heading Correction (F-5b follow-up to the Pixel 6a
/// acceptance): the session heading resolves, in order, the question's
/// canonical topicId tag, then the session's selected topic, then an
/// explicitly catalog-mapped skill label, and only then the localised
/// "Mixed Review". Question selection, marking and the stored topic used
/// by progress/analytics are untouched.
const _enGb = Locale('en', 'GB');
const _deCh = Locale('de', 'CH');

final _pill = find.byKey(const Key('practiceTopicPill'));

QuestionItem _q(String id, String skill) => QuestionItem(
      id: id,
      question: 'What is 6 + $id?',
      options: const ['10', '11', '12', '13'],
      correctIndex: 1,
      explanation: 'Add the ones.',
      topic: skill,
      difficulty: 'easy',
    );

ResolvedPracticeResume _resume(
  List<QuestionItem> questions, {
  String? sessionTopicId,
  Map<String, String> topicIds = const {},
}) =>
    ResolvedPracticeResume(
      checkpointId: 'heading',
      startedAtUtc: DateTime.utc(2026, 1, 1),
      resumeCount: 0,
      stage: 'KS2',
      topicId: sessionTopicId,
      questions: questions,
      graphsByQuestionId: const <String, GraphQuestion>{},
      currentStep: 0,
      selectedIndices: const [],
      topicIdsByQuestionId: topicIds,
    );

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

Future<void> _answerAndNext(WidgetTester tester, AppLocalizations l10n) async {
  await tester.tap(find.byKey(const Key('practiceOption1')));
  await tester.pump();
  await tester.tap(find.text(l10n.practiceCheckAnswer));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.practiceNextQuestion));
  await _settleAssets(tester);
}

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

  group('topicIdFromPackJson', () {
    test('returns only a non-blank string tag', () {
      expect(topicIdFromPackJson({'topicId': 'fractions'}), 'fractions');
      expect(topicIdFromPackJson({'topicId': ' fractions '}), 'fractions');
      expect(topicIdFromPackJson(<String, dynamic>{}), isNull);
      expect(topicIdFromPackJson({'topicId': null}), isNull);
      expect(topicIdFromPackJson({'topicId': ''}), isNull);
      expect(topicIdFromPackJson({'topicId': '   '}), isNull);
      expect(topicIdFromPackJson({'topicId': 42}), isNull);
      expect(
          topicIdFromPackJson({
            'topicId': ['fractions']
          }),
          isNull);
    });

    test('the mapped QuestionItem keeps its stored skill topic', () {
      final record = {
        'id': 'k2-1',
        'question': 'What is 1/2 of 8?',
        'options': ['2', '4', '6', '8'],
        'correct_index': 1,
        'skill': 'fractions_of_amount',
        'topicId': 'fractions',
      };
      expect(questionFromPackJson(record).topic, 'fractions_of_amount');
      expect(topicIdFromPackJson(record), 'fractions');
    });
  });

  group('resolution order', () {
    testWidgets('the current question topicId resolves the heading',
        (tester) async {
      await _pumpResume(
          tester,
          _resume([_q('1', 'Solve linear equations')],
              topicIds: {'1': 'algebra'}));
      expect(_heading(tester), 'Algebra');
      expect(find.text('Solve linear equations'), findsNothing);
    });

    testWidgets('the question topicId wins over the session topic',
        (tester) async {
      await _pumpResume(
          tester,
          _resume([_q('1', 'fractions_of_amount')],
              sessionTopicId: 'fractions', topicIds: {'1': 'decimals'}));
      expect(_heading(tester), 'Decimals');
    });

    testWidgets('an untagged question falls back to the selected topic',
        (tester) async {
      await _pumpResume(
          tester,
          _resume([_q('1', 'fractions_of_amount')],
              sessionTopicId: 'fractions'));
      expect(_heading(tester), 'Fractions');
      expect(find.text(en.practiceMixedReview), findsNothing);
      expect(find.textContaining('fractions_of_amount'), findsNothing);
    });

    testWidgets('an explicitly catalog-mapped skill label is still used',
        (tester) async {
      await _pumpResume(
          tester, _resume([_q('1', 'Fractions multiply/divide')]));
      expect(_heading(tester), 'Fractions');
    });

    testWidgets(
        'a genuinely mixed session with no usable id shows Mixed Review '
        'and never the raw skill', (tester) async {
      await _pumpResume(
          tester,
          _resume([
            _q('1', 'fractions_of_amount'),
            _q('2', 'Solve linear equations'),
          ]));
      expect(_heading(tester), en.practiceMixedReview);
      expect(find.textContaining('fractions_of_amount'), findsNothing);
      await _answerAndNext(tester, en);
      expect(_heading(tester), en.practiceMixedReview);
      expect(find.text('Solve linear equations'), findsNothing);
    });

    testWidgets('unknown or blank ids fall through, never shown as text',
        (tester) async {
      await _pumpResume(
          tester,
          _resume([_q('1', 'fractions_of_amount'), _q('2', 'kitten_maths')],
              sessionTopicId: '   ',
              topicIds: {'1': 'not_a_topic', '2': 'Fractions'}));
      expect(_heading(tester), en.practiceMixedReview);
      expect(find.textContaining('not_a_topic'), findsNothing);
      await _answerAndNext(tester, en);
      // A tag is an id, not a label: "Fractions" is not the catalog id.
      expect(_heading(tester), en.practiceMixedReview);
      expect(find.textContaining('kitten_maths'), findsNothing);
    });

    testWidgets('an unknown question tag still falls back to the session',
        (tester) async {
      await _pumpResume(
          tester,
          _resume([_q('1', 'fractions_of_amount')],
              sessionTopicId: 'fractions', topicIds: {'1': 'not_a_topic'}));
      expect(_heading(tester), 'Fractions');
    });
  });

  group('locales', () {
    testWidgets('English UK and Swiss German catalog titles', (tester) async {
      final resume = _resume(
          [_q('1', 'fractions_of_amount'), _q('2', 'kitten_maths')],
          topicIds: {'1': 'fractions'});
      await _pumpResume(tester, resume);
      expect(_heading(tester), 'Fractions');

      await _pumpResume(tester, resume, locale: _deCh);
      expect(_heading(tester), 'Brueche');
      expect(find.text('Fractions'), findsNothing);
      await _answerAndNext(tester, de);
      expect(_heading(tester), de.practiceMixedReview);
      expect(find.text(en.practiceMixedReview), findsNothing,
          reason: 'no hard-coded English on the Swiss screen');
    });
  });

  group('transitions and lookups', () {
    testWidgets(
        'the heading follows each question; selecting and Check do not '
        'repeat the lookup; stored topics stay the raw skill', (tester) async {
      final questions = [
        _q('1', 'Solve linear equations'),
        _q('2', 'fractions_of_amount'),
        _q('3', 'kitten_maths'),
      ];
      final before = debugPracticeTopicHeadingLookups;
      await _pumpResume(tester,
          _resume(questions, topicIds: {'1': 'algebra', '2': 'fractions'}));
      expect(_heading(tester), 'Algebra');
      expect(debugPracticeTopicHeadingLookups, before + 1);
      expect(PracticeContextService.instance.current?.topic,
          'Solve linear equations');

      await tester.tap(find.byKey(const Key('practiceOption1')));
      await tester.pump();
      await tester.tap(find.text(en.practiceCheckAnswer));
      await tester.pumpAndSettle();
      expect(debugPracticeTopicHeadingLookups, before + 1,
          reason: 'rebuilds for the same question reuse the lookup');

      await tester.tap(find.text(en.practiceNextQuestion));
      await _settleAssets(tester);
      expect(_heading(tester), 'Fractions');
      expect(debugPracticeTopicHeadingLookups, before + 2);
      expect(PracticeContextService.instance.current?.topic,
          'fractions_of_amount');

      await _answerAndNext(tester, en);
      expect(_heading(tester), en.practiceMixedReview);
      expect(debugPracticeTopicHeadingLookups, before + 3);
      expect(PracticeContextService.instance.current?.topic, 'kitten_maths');

      expect([for (final q in questions) q.topic],
          ['Solve linear equations', 'fractions_of_amount', 'kitten_maths']);
    });
  });

  // One real Topic Drill availability load per file: rootBundle caches each
  // asset-load future, and a load still in flight when a widget test's
  // fake-async zone ends never completes for later tests in the process.
  // The other real-content cases live in
  // practice_topic_drill_heading_real_content_test.dart.
  group('real content', () {
    testWidgets(
        'Fractions Topic Drill KS2 (the Pixel F-5b repro) shows the '
        'Fractions title, not Mixed Review', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const PracticeScreen(
          selectedTopicId: 'fractions', selectedTopic: 'Fractions')));
      final start = find.widgetWithText(FilledButton, en.practiceStartButton);
      await _pumpUntil(
          tester,
          () =>
              start.evaluate().isNotEmpty &&
              tester.widget<FilledButton>(start).onPressed != null);
      await tester.ensureVisible(start);
      await tester.tap(start);
      await _pumpUntil(tester, () => _pill.evaluate().isNotEmpty);

      expect(_heading(tester), 'Fractions');
      expect(find.text(en.practiceMixedReview), findsNothing);
      expect(find.textContaining('fractions_of_amount'), findsNothing);
      // Progress/analytics context keeps the stored skill, unchanged.
      expect(PracticeContextService.instance.current?.topic,
          'fractions_of_amount');
    });
  });
}
