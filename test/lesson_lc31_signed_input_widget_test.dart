import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';

import 'support/lesson_test_utils.dart';
import 'support/signed_input_fixture.dart';

/// LC-3.1 signed whole-number input on the real lesson practice screen,
/// driven by a synthetic in-memory fixture (no Algebra questions exist in
/// LC-3.1): keyboard, helper and error copy, the accessible sign button,
/// marking, and what is (and is not) recorded. The fixture's third item
/// uses the unchanged positive-only `integer` format as a Ratio-style
/// regression.
void main() {
  final realCatalog = LessonCatalogService.instance;
  final realAvailability = LessonAvailabilityService.instance;
  late LessonCatalogService catalog;
  late LessonAvailabilityService availability;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final bundle = SignedFixtureBundle();
    catalog = LessonCatalogService(bundle: bundle);
    availability = LessonAvailabilityService(
      bundle: bundle,
      environment: LessonBuildEnvironment.development,
      catalog: catalog,
    );
    await catalog.load(signedLessonId, const Locale('en', 'GB'));
    await availability.decisionFor(signedLessonId);
  });
  setUp(() {
    LessonCatalogService.instance = catalog;
    LessonAvailabilityService.instance = availability;
  });
  tearDown(() {
    LessonCatalogService.instance = realCatalog;
    LessonAvailabilityService.instance = realAvailability;
    resetLessonServices();
  });

  final field = find.byKey(const Key('lessonPracticeTypedAnswer'));
  final toggle = find.byKey(const Key('lessonPracticeSignToggle'));
  final check = find.byKey(const Key('lessonPracticeCheckButton'));
  final next = find.byKey(const Key('lessonPracticeNextButton'));

  Future<void> openPractice(WidgetTester tester) async {
    await initLessonServices();
    setViewport(tester, pixel6aPortrait);
    await tester.pumpWidget(
        lessonApp(lessonRouter('/topics/hub/lesson/$signedLessonId/practice')));
    await pumpUntilFound(tester, field);
  }

  List<Map<String, dynamic>> answers() => [
        for (final r
            in LessonProgressService.instance.recordsFor(signedLessonId))
          if (r['type'] == 'question_answered') r,
      ];

  Future<void> tapCheck(WidgetTester tester) async {
    await tester.ensureVisible(check);
    await tester.pump();
    await tapAndSettle(tester, check);
  }

  Future<void> goNext(WidgetTester tester) async {
    await tester.ensureVisible(next);
    await tester.pump();
    await tapAndSettle(tester, next);
    await pumpUntilFound(tester, field);
  }

  TextField textField(WidgetTester tester) => tester.widget<TextField>(field);

  testWidgets('signed field: minus keyboard, signed copy, sign button',
      (tester) async {
    await openPractice(tester);
    expect(find.text('Fixture: type negative four.'), findsOneWidget);
    expect(textField(tester).keyboardType,
        const TextInputType.numberWithOptions(decimal: true, signed: true));
    expect(
        find.text('Type a whole number. It can be negative, for example '
            '${minus}3, or 0.'),
        findsOneWidget);
    expect(toggle, findsOneWidget);
    expect(tester.getSize(toggle).height, greaterThanOrEqualTo(48));
    expect(find.text('Make negative'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the sign button enters a negative answer, marked correct',
      (tester) async {
    await openPractice(tester);
    await tester.enterText(field, '4');
    await tester.pump();
    await tester.tap(toggle);
    await tester.pump();
    expect(textField(tester).controller!.text, '${minus}4');
    expect(find.text('Make positive'), findsOneWidget,
        reason: 'the label says what the next press does');
    final semantics = tester.getSemantics(toggle);
    expect(semantics.label, contains('Make positive'));
    await tapCheck(tester);
    expect(find.byKey(const Key('lessonPracticeFeedback')), findsOneWidget);
    final recorded = answers().single;
    expect(recorded['result'], 'correct');
    expect(recorded['answerFormat'], 'signed_integer');
    expect(recorded['inputContractVersion'], 2);
    expect(recorded['contentRef'], '$signedPackId.negative');
  });

  testWidgets('pressing the sign button twice removes the minus',
      (tester) async {
    await openPractice(tester);
    await tester.enterText(field, '7');
    await tester.pump();
    await tester.tap(toggle);
    await tester.pump();
    await tester.tap(toggle);
    await tester.pump();
    expect(textField(tester).controller!.text, '7');
    expect(find.text('Make negative'), findsOneWidget);
  });

  testWidgets('a typed hyphen-minus is read as minus', (tester) async {
    await openPractice(tester);
    await tester.enterText(field, '-4');
    await tester.pump();
    expect(find.text('Make positive'), findsOneWidget);
    await tapCheck(tester);
    expect(answers().single['result'], 'correct');
  });

  testWidgets('malformed input is explained and not recorded', (tester) async {
    await openPractice(tester);
    await tester.enterText(field, '--4');
    await tester.pump();
    await tapCheck(tester);
    expect(
        find.text("We can't read that as a number. Type digits, with a minus "
            'sign in front if the number is negative, for example ${minus}3.'),
        findsOneWidget);
    expect(find.byKey(const Key('lessonPracticeFeedback')), findsNothing);
    expect(answers(), isEmpty);
    // Correcting the input then marks normally.
    await tester.enterText(field, '${minus}4');
    await tester.pump();
    await tapCheck(tester);
    expect(answers().single['result'], 'correct');
  });

  testWidgets('a valid wrong number counts as an attempt', (tester) async {
    await openPractice(tester);
    await tester.enterText(field, '4');
    await tester.pump();
    await tapCheck(tester);
    expect(find.byKey(const Key('lessonPracticeFeedback')), findsOneWidget);
    final recorded = answers().single;
    expect(recorded['result'], 'incorrect');
    expect(recorded['detail'], 'opposite_sign');
    expect(
        LessonProgressService.instance
            .recordsFor(signedLessonId)
            .where((r) => r['type'] == 'practice_attempted'),
        hasLength(1));
  });

  testWidgets('zero is accepted and marked correct', (tester) async {
    await openPractice(tester);
    await tester.enterText(field, '${minus}4');
    await tester.pump();
    await tapCheck(tester);
    await goNext(tester);
    expect(find.text('Fixture: type zero.'), findsOneWidget);
    await tester.enterText(field, '0');
    await tester.pump();
    await tapCheck(tester);
    final last = answers().last;
    expect(last['contentRef'], '$signedPackId.zero');
    expect(last['result'], 'correct');
  });

  testWidgets('the positive-only integer field is unchanged', (tester) async {
    await openPractice(tester);
    for (final answer in ['${minus}4', '0']) {
      await tester.enterText(field, answer);
      await tester.pump();
      await tapCheck(tester);
      await goNext(tester);
    }
    expect(find.text('Fixture: type twelve.'), findsOneWidget);
    expect(textField(tester).keyboardType,
        const TextInputType.numberWithOptions(decimal: true));
    expect(toggle, findsNothing);
    expect(find.text('Type a whole number'), findsOneWidget);
    await tester.enterText(field, '-12');
    await tester.pump();
    await tapCheck(tester);
    final last = answers().last;
    expect(last['answerFormat'], 'integer');
    expect(last['result'], 'incorrect');
    expect(last['detail'], 'negative', reason: 'Ratio contract 2 detail');
  });

  testWidgets('signed field at 2.0x text in landscape has no overflow',
      (tester) async {
    await initLessonServices();
    setViewport(tester, pixel6aLandscape, textScale: 2.0);
    await tester.pumpWidget(
        lessonApp(lessonRouter('/topics/hub/lesson/$signedLessonId/practice')));
    await pumpUntilFound(tester, field);
    await tester.ensureVisible(toggle);
    await tester.pump();
    await tester.ensureVisible(check);
    await tester.pump();
    expect(tester.getSize(toggle).height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });
}
