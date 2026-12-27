// ignore_for_file: invalid_use_of_visible_for_testing_member
// MI-PRODUCT-23 host UI evidence: renders the practice summary with each
// ALI recommendation state, using the app's real fonts, and writes PNGs to
// the directory named by MI23_CAPTURE_DIR. Not part of the default suite
// (tool/ is not under test/); without MI23_CAPTURE_DIR it does nothing.
//
//   MI23_CAPTURE_DIR=<dir> flutter test --no-pub \
//     tool/qa/mi_product23_ali_capture_test.dart
import 'dart:io';
import 'dart:ui' as ui;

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
import 'package:unified_math_tutor/services/continue_learning_service.dart';
import 'package:unified_math_tutor/services/jsonl_pack_loader.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/mascot_fuel_service.dart';
import 'package:unified_math_tutor/services/pack_registry_service.dart';
import 'package:unified_math_tutor/services/practice_pack_question_mapper.dart';
import 'package:unified_math_tutor/services/session_history_service.dart';
import 'package:unified_math_tutor/services/streak_service.dart';
import 'package:unified_math_tutor/services/topic_catalog_service.dart';
import 'package:unified_math_tutor/shared/math_notation_formatter.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

final _outDir = Platform.environment['MI23_CAPTURE_DIR'];
final l10n = lookupAppLocalizations(const Locale('en'));
late List<QuestionItem> fractions;

Future<void> settle(WidgetTester t) async {
  await t.pump();
  for (var i = 0; i < 10; i++) {
    await t
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump();
  }
  await t.pumpAndSettle(const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate, const Duration(seconds: 5));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  if (_outDir == null) {
    test('MI23_CAPTURE_DIR not set: capture skipped', () {});
    return;
  }

  setUpAll(() async {
    await (FontLoader('DMSans')
          ..addFont(rootBundle.load('assets/fonts/DMSans-Variable.ttf')))
        .load();
    await (FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
        .load();
    await TopicCatalogService.instance.load();
    final records = await JsonlPackLoader.instance
        .load(await PackRegistryService.instance.forStage('KS3'));
    fractions = [
      for (final r in records)
        if (r['topicId'] == 'fractions') questionFromPackJson(r)
    ];
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalPreferencesService.instance.init();
    await StreakService.instance.init();
    await MascotFuelService.instance.init();
  });

  /// Seeds scoped history, answers one question, captures the summary.
  Future<void> capture(
    WidgetTester t, {
    required String name,
    required List<(String topicId, bool correct)> seed,
    required bool answerCorrectly,
    bool dark = false,
    double scale = 1.0,
  }) async {
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    t.view.physicalSize = const Size(412, 1100);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);

    final scope = ContinueLearningService.instance.currentLearnerScopeId;
    if (seed.isNotEmpty) {
      await t.runAsync(() => SessionHistoryService.instance.add(
            PracticeSessionResult(
              stage: 'KS3',
              sessionId: 'seed-$name',
              learnerScopeId: scope,
              completedAt: DateTime.utc(2026, 12, 1),
              questions: [
                for (final (topicId, correct) in seed)
                  SessionQuestionResult(
                    question: 'seed',
                    options: const ['a', 'b'],
                    correctIndex: 0,
                    selectedIndex: correct ? 0 : 1,
                    topicId: topicId,
                  ),
              ],
            ),
          ));
    }
    final q = fractions.first;
    final boundary = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: boundary,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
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
          body: SafeArea(
            child: PracticeScreen(
              key: ValueKey(name),
              resumeFrom: ResolvedPracticeResume(
                checkpointId: 'cap-$name',
                learnerScopeId: scope,
                startedAtUtc: DateTime.utc(2026, 12, 2),
                resumeCount: 0,
                stage: 'KS3',
                topicId: 'fractions',
                questions: [q],
                graphsByQuestionId: const <String, GraphQuestion>{},
                topicIdsByQuestionId: {q.id: 'fractions'},
                currentStep: 0,
                selectedIndices: const [],
              ),
            ),
          ),
        ),
      ),
    ));
    await settle(t);
    expect(find.text(MathNotationFormatter.format(q.question)), findsWidgets);
    final pick = answerCorrectly
        ? q.correctIndex
        : (q.correctIndex + 1) % q.options.length;
    for (final f in [
      find.byKey(Key('practiceOption$pick')),
      find.text(l10n.practiceCheckAnswer),
      find.text(l10n.practiceFinishSession),
    ]) {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await settle(t);
    }
    final card = find.byKey(const Key('aliRecommendationCard'));
    expect(card, findsOneWidget);
    await t.ensureVisible(card);
    await t.pumpAndSettle();
    await t.runAsync(() async {
      final render = boundary.currentContext!.findRenderObject()!
          as RenderRepaintBoundary;
      final image = await render.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$_outDir/$name.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    });
    expect(t.takeException(), isNull);
  }

  final weak = [for (var i = 0; i < 4; i++) ('fractions', false)];
  testWidgets('practise, light 1x', (t) => capture(t,
      name: '01_practise_light_1x', seed: weak, answerCorrectly: true));
  testWidgets('practise, dark 2x', (t) => capture(t,
      name: '02_practise_dark_2x',
      seed: weak,
      answerCorrectly: false,
      dark: true,
      scale: 2.0));
  testWidgets('repeated mistakes, light 1x', (t) async {
    final scope = ContinueLearningService.instance.currentLearnerScopeId;
    await t.runAsync(() => SessionHistoryService.instance.add(
          PracticeSessionResult(
            stage: 'KS3',
            sessionId: 'earlier',
            learnerScopeId: scope,
            completedAt: DateTime.utc(2026, 11, 30),
            questions: const [
              SessionQuestionResult(
                  question: 'seed',
                  options: ['a', 'b'],
                  correctIndex: 0,
                  selectedIndex: 1,
                  topicId: 'fractions'),
            ],
          ),
        ));
    await capture(t,
        name: '03_repeated_light_1x',
        seed: [for (var i = 0; i < 3; i++) ('fractions', false)],
        answerCorrectly: false);
  });
  testWidgets('try a new topic, dark 1x', (t) => capture(t,
      name: '04_try_new_dark_1x',
      seed: [for (var i = 0; i < 4; i++) ('fractions', true)],
      answerCorrectly: true,
      dark: true));
  testWidgets('not enough evidence, light 1x', (t) => capture(t,
      name: '05_need_more_light_1x', seed: const [], answerCorrectly: false));
}
