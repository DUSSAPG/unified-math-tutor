import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_widgets.dart';
import 'package:unified_math_tutor/screens/topics/topic_learning_hub_screen.dart';
import 'package:unified_math_tutor/services/curriculum_service.dart';
import 'package:unified_math_tutor/services/learner_profiles_service.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/local_account_service.dart';
import 'package:unified_math_tutor/services/local_preferences_service.dart';
import 'package:unified_math_tutor/services/mascot_fuel_service.dart';
import 'package:unified_math_tutor/services/mental_maths_progress_service.dart';
import 'package:unified_math_tutor/services/onboarding_profile_service.dart';
import 'package:unified_math_tutor/services/ratio_foundations_progress_service.dart';
import 'package:unified_math_tutor/services/recall_cards_progress_service.dart';
import 'package:unified_math_tutor/services/streak_service.dart';

import 'support/lesson_test_utils.dart' as lesson;
import 'support/topic_hub_practice_crash_test_utils.dart';

/// GCSE-F1A (CG-1) on the real appRouter, in a DEVELOPMENT build where the
/// pending Ratio lesson is otherwise open for review testing: when the
/// lesson's content needs an answer format this build does not support
/// (here a synthetic "fraction" item), or its capability declaration is
/// missing, the Hub shows no lesson card and every lesson route, reached by
/// a cold deep link, shows "not available" without loading the lesson or
/// creating learner records. No GCSE content: the override is a test-only
/// copy of the committed Ratio assets with one format changed.
const _index = 'assets/lessons/index.json';
const _pack = 'assets/lessons/lc2_ks3_ratio_assessment.json';

class _DiskBundle extends AssetBundle {
  _DiskBundle(this.overrides);

  final Map<String, String> overrides;

  String _read(String key) {
    final v = overrides[key];
    if (v != null) return v;
    final f = File(key);
    if (!f.existsSync()) throw FlutterError('Unable to load asset: $key');
    return f.readAsStringSync();
  }

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(utf8.encode(_read(key))));

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      _read(key);
}

Map<String, dynamic> _readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

/// Content needing an unsupported format, honestly declared.
Map<String, String> _unsupportedFormat() {
  final pack = _readJson(_pack);
  ((pack['items'] as List).first as Map<String, dynamic>)['format'] =
      'fraction';
  final index = _readJson(_index);
  final caps = (index['lessons'] as List)
      .cast<Map<String, dynamic>>()
      .singleWhere((r) => r['lessonId'] == lesson.lessonId)['capabilities']
      as Map<String, dynamic>;
  caps['answerFormats'] = [...caps['answerFormats'] as List, 'fraction'];
  return {_pack: jsonEncode(pack), _index: jsonEncode(index)};
}

/// The committed content with no capability declaration.
Map<String, String> _missingDeclaration() {
  final index = _readJson(_index);
  (index['lessons'] as List)
      .cast<Map<String, dynamic>>()
      .singleWhere((r) => r['lessonId'] == lesson.lessonId)
      .remove('capabilities');
  return {_index: jsonEncode(index)};
}

LessonAvailabilityService _devService(Map<String, String> overrides) {
  final bundle = _DiskBundle(overrides);
  return LessonAvailabilityService(
    bundle: bundle,
    environment: LessonBuildEnvironment.development,
    catalog: LessonCatalogService(bundle: bundle),
  );
}

void main() {
  final original = LessonAvailabilityService.instance;
  final unsupported = _devService(_unsupportedFormat());
  final undeclared = _devService(_missingDeclaration());
  final paths = {
    'lesson': lessonPath(lesson.lessonId),
    'worked examples': lessonExamplesPath(lesson.lessonId),
    'practice': lessonPracticePath(lesson.lessonId),
  };
  const existingRecord = '{"type":"existing_record_kept"}';
  const evidenceKey = 'lesson_evidence_v1_capability_routes_test';

  setUpAll(() async {
    await preloadCrashRegressionCatalogs();
    await lesson.preloadLesson();
    expect((await unsupported.decisionFor(lesson.lessonId)).reason,
        LessonAvailabilityReason.capabilityUnsupported);
    expect((await undeclared.decisionFor(lesson.lessonId)).reason,
        LessonAvailabilityReason.capabilityDeclarationMissing);
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalPreferencesService.instance.init();
    await StreakService.instance.init();
    await MascotFuelService.instance.init();
    await MentalMathsProgressService.instance.init();
    await OnboardingProfileService.instance.init();
    await LearnerProfilesService.instance.init();
    await LocalAccountService.instance.init();
    await RecallCardsProgressService.instance.init();
    await CurriculumService.instance.select('ks3');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(evidenceKey, [existingRecord]);
  });
  tearDown(() {
    LessonAvailabilityService.instance = original;
    lesson.resetLessonServices();
    RatioFoundationsProgressService.instance.resetForTests();
  });

  Future<Map<String, Object?>> prefsSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    return {for (final k in prefs.getKeys()) k: prefs.get(k)};
  }

  Future<void> coldStart(WidgetTester tester, String path) async {
    appRouter.go(path);
    await tester.pumpWidget(appWithRealRouter());
    await tester.pump();
  }

  // First in the file (see lesson_availability_routes_test.dart).
  testWidgets('unsupported format: the KS3 Ratio Hub has no lesson card',
      (tester) async {
    LessonAvailabilityService.instance = unsupported;
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await pumpRealRoute(tester, '/topics');
    await tapNoSettle(tester, 'Ratio & Proportion');
    await pumpUntilLoaded(tester);
    expect(find.byType(TopicLearningHubScreen), findsOneWidget);
    expect(activityCard('topicDrill'), findsOneWidget);
    expect(activityCard('quickStart'), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
        find.byKey(
            const ValueKey('topicHubLessonCard-lc1_ks3_ratio_foundations')),
        findsNothing);
    expect(find.text('LESSON'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final (label, service) in [
    ('unsupported format', unsupported),
    ('missing declaration', undeclared),
  ]) {
    for (final MapEntry(key: name, value: path) in paths.entries) {
      testWidgets('$label: cold deep link to the $name route is denied',
          (tester) async {
        LessonAvailabilityService.instance = service;
        lesson.setViewport(tester, lesson.pixel6aPortrait);
        final before = await prefsSnapshot();
        await coldStart(tester, path);
        await lesson.pumpUntilFound(
            tester, find.byKey(const Key('lessonUnavailableNotice')));
        // The same understandable, accessible notice as any denial.
        expect(find.text('This lesson is not available right now.'),
            findsOneWidget);
        expect(
            find.text('Ratio: notation, simplifying and sharing'), findsNothing);
        expect(find.byKey(const Key('lessonReviewPendingNote')), findsNothing);
        expect(LessonProgressService.instance.recordsFor(lesson.lessonId),
            isEmpty);
        expect(tester.takeException(), isNull);
        expect(await prefsSnapshot(), before,
            reason: 'no learner evidence is created');
        expect(
            (await SharedPreferences.getInstance()).getStringList(evidenceKey),
            [existingRecord]);
      });
    }
  }
}
