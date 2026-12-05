import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';

import 'support/lesson_test_utils.dart';
import 'support/signed_input_fixture.dart';

/// LC-3.2 preparation, E-1/E-2, on the real practice screen with the
/// synthetic signed fixture (no Algebra questions exist): the fixture's
/// first item declares the letter n; its second item asks for a value.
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
  final check = find.byKey(const Key('lessonPracticeCheckButton'));
  final next = find.byKey(const Key('lessonPracticeNextButton'));
  final feedback = find.byKey(const Key('lessonPracticeFeedback'));
  const wrongLetter = 'This question uses the letter n. Type the number on '
      'its own, or n = and the number, for example n = ${minus}3.';
  const noLetter = 'Type the number on its own, without a letter or an '
      'equals sign, for example ${minus}3.';

  Future<void> openPractice(WidgetTester tester,
      {Size size = pixel6aPortrait, double scale = 1.0}) async {
    await initLessonServices();
    setViewport(tester, size, textScale: scale);
    await tester.pumpWidget(
        lessonApp(lessonRouter('/topics/hub/lesson/$signedLessonId/practice')));
    await pumpUntilFound(tester, field);
  }

  List<Map<String, dynamic>> answers() => [
        for (final r
            in LessonProgressService.instance.recordsFor(signedLessonId))
          if (r['type'] == 'question_answered') r,
      ];

  Future<void> enterAndCheck(WidgetTester tester, String text) async {
    await tester.enterText(field, text);
    await tester.pump();
    await tester.ensureVisible(check);
    await tester.pump();
    await tapAndSettle(tester, check);
  }

  testWidgets('a wrong letter is corrected, announced and not recorded',
      (tester) async {
    await openPractice(tester);
    final handle = tester.ensureSemantics();
    await enterAndCheck(tester, 'x = -4');
    expect(find.text(wrongLetter), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('uses the letter n')), findsWidgets,
        reason: 'the correction is part of the field semantics');
    expect(feedback, findsNothing);
    expect(answers(), isEmpty);
    expect(
        LessonProgressService.instance
            .recordsFor(signedLessonId)
            .where((r) => r['type'] == 'practice_attempted'),
        isEmpty);
    handle.dispose();
    // Typing again clears the correction; the right letter in capitals is
    // marked and recorded.
    await tester.enterText(field, 'N = ${minus}4');
    await tester.pump();
    expect(tester.widget<TextField>(field).decoration!.errorText, isNull,
        reason: 'editing clears the correction');
    await tester.ensureVisible(check);
    await tester.pump();
    await tapAndSettle(tester, check);
    expect(feedback, findsOneWidget);
    final recorded = answers().single;
    expect(recorded['result'], 'correct');
    expect(recorded['answerFormat'], 'signed_integer');
    expect(recorded.containsKey('guidance'), isFalse);
  });

  testWidgets('a letter on a value question gets its own correction',
      (tester) async {
    await openPractice(tester);
    await enterAndCheck(tester, '${minus}4');
    await tester.ensureVisible(next);
    await tester.pump();
    await tapAndSettle(tester, next);
    await pumpUntilFound(tester, field);
    expect(find.text('Fixture: type zero.'), findsOneWidget);
    await enterAndCheck(tester, 'x = 0');
    expect(find.text(noLetter), findsOneWidget);
    expect(answers(), hasLength(1), reason: 'only the first answer');
    await enterAndCheck(tester, '0');
    expect(answers().last['result'], 'correct');
  });

  testWidgets('the signed keyboard and sign button are unchanged',
      (tester) async {
    await openPractice(tester);
    final textField = tester.widget<TextField>(field);
    expect(textField.keyboardType,
        const TextInputType.numberWithOptions(decimal: true, signed: true));
    expect(find.byKey(const Key('lessonPracticeSignToggle')), findsOneWidget);
  });

  testWidgets('the correction fits at 2.0x text in landscape', (tester) async {
    await openPractice(tester, size: pixel6aLandscape, scale: 2.0);
    await enterAndCheck(tester, 'y = 4');
    await tester.ensureVisible(find.text(wrongLetter));
    await tester.pump();
    expect(find.text(wrongLetter), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
