import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_parent_hub.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_screen.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_widgets.dart';
import 'package:unified_math_tutor/screens/lessons/lesson_worked_examples_screen.dart';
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

/// GCSE-F1G: a lesson opened by its own address (a direct link, or a go()
/// fallback) has its own topic's Hub beneath it, taken from the lesson
/// index, so Back returns there instead of to "General Practice". Lessons
/// opened from a Hub are unchanged, and lesson availability still decides
/// whether the lesson itself is shown.
const _lessons = {
  'lc1_ks3_ratio_foundations': 'ratio_proportion',
  'lc3_ks3_linear_equations': 'algebra',
  'lc4_ks3_coordinates_translation': 'geometry_measures',
};
const _coordinates = 'lc4_ks3_coordinates_translation';

/// An asset bundle serving only the lesson index, for the fail-safe cases.
class _IndexBundle extends CachingAssetBundle {
  _IndexBundle(this.index);

  final String? index;

  @override
  Future<ByteData> load(String key) async {
    final body = index;
    if (key != LessonCatalogService.indexAsset || body == null) {
      throw FlutterError('Unable to load asset: $key');
    }
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(body)));
  }
}

String _index(String topicId) => jsonEncode({
      'schemaVersion': 1,
      'lessons': [
        {
          'lessonId': 'some_lesson',
          'topicId': topicId,
          'stage': 'KS3',
          'structureAsset': 'assets/lessons/some_lesson.json',
          'textAssets': {'en-GB': 'assets/lessons/some_lesson.en-GB.json'},
        },
      ],
    });

void main() {
  final development = LessonAvailabilityService.instance;
  final production =
      LessonAvailabilityService(environment: LessonBuildEnvironment.production);

  setUpAll(() async {
    await preloadCrashRegressionCatalogs();
    await lesson.preloadLesson();
    // Real asset loads outside any fake-async zone (see lesson_test_utils).
    await LessonCatalogService.instance.index();
    for (final id in _lessons.keys) {
      await LessonCatalogService.instance.load(id, const Locale('en', 'GB'));
      await development.decisionFor(id);
      await production.decisionFor(id);
    }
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
  });
  tearDown(() {
    LessonAvailabilityService.instance = development;
    lesson.resetLessonServices();
    RatioFoundationsProgressService.instance.resetForTests();
  });

  Future<Map<String, Object?>> prefsSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    return {for (final k in prefs.getKeys()) k: prefs.get(k)};
  }

  /// Starts the app at [path], as a direct link or a restart does.
  Future<void> coldStart(WidgetTester tester, String path) async {
    appRouter.go(path);
    await tester.pumpWidget(appWithRealRouter());
    await tester.pump();
  }

  Finder hub() => find.byType(TopicLearningHubScreen);

  /// The topic of the Hub on screen, once it is the top page.
  Future<String> hubTopicOnScreen(WidgetTester tester) async {
    await lesson.pumpUntilGone(tester, find.byType(LessonScreen));
    await lesson.pumpUntilFound(tester, hub());
    return tester.widget<TopicLearningHubScreen>(hub()).topicId;
  }

  Future<void> tapBack(WidgetTester tester) =>
      lesson.tapAndSettle(tester, find.byTooltip('Back').last);

  for (final MapEntry(key: id, value: topic) in _lessons.entries) {
    testWidgets('$id: direct link, Back returns to the $topic Hub',
        (tester) async {
      lesson.setViewport(tester, lesson.pixel6aPortrait);
      final before = await prefsSnapshot();
      await coldStart(tester, lessonPath(id));
      await lesson.pumpUntilFound(
          tester, find.byKey(const ValueKey('lessonReviewPendingNote')));
      expect(find.byType(LessonScreen), findsOneWidget);
      expect(find.byType(TopicHubRoutePage, skipOffstage: false), findsOneWidget);

      await tapBack(tester);
      expect(await hubTopicOnScreen(tester), topic);
      await lesson.pumpUntilFound(
          tester, find.byKey(ValueKey('topicHubLessonCard-$id')));

      // Only the lesson screen's own "viewed" record (LC-1); the Hub
      // lookup and Back write nothing, and nothing is evidence.
      expect(
          LessonProgressService.instance
              .recordsFor(id)
              .map((r) => r['type'])
              .toList(),
          ['lesson_viewed']);
      final after = await prefsSnapshot();
      final changed = {
        for (final k in {...before.keys, ...after.keys})
          if (before[k] != after[k]) k,
      };
      // The progress store, and the device scope token it is keyed by.
      for (final k in changed) {
        expect(
            k.startsWith('lesson_evidence_v1_') ||
                k == 'continue_learning_local_account_scope_token',
            isTrue,
            reason: 'unexpected learner data written: $k');
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('system Back from a direct link also returns to the topic Hub',
      (tester) async {
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await coldStart(tester, lessonPath(_coordinates));
    await lesson.pumpUntilFound(
        tester, find.byKey(const ValueKey('lessonReviewPendingNote')));
    // What the Android Back button dispatches to (RootBackButtonDispatcher
    // → the router delegate).
    expect(await appRouter.routerDelegate.popRoute(), isTrue);
    // Start the pop transition, then run it to its end.
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(await hubTopicOnScreen(tester), 'geometry_measures');
    expect(tester.takeException(), isNull);
  });

  testWidgets('direct link to worked examples: Back → lesson → topic Hub',
      (tester) async {
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await coldStart(tester, lessonExamplesPath(_coordinates));
    await lesson.pumpUntilFound(
        tester, find.byType(LessonWorkedExamplesScreen));
    await tapBack(tester);
    await lesson.pumpUntilGone(
        tester, find.byType(LessonWorkedExamplesScreen));
    await lesson.pumpUntilFound(
        tester, find.byKey(const ValueKey('lessonReviewPendingNote')));
    await tapBack(tester);
    expect(await hubTopicOnScreen(tester), 'geometry_measures');
    expect(tester.takeException(), isNull);
  });

  testWidgets('restart: a second cold start gives the same topic Hub',
      (tester) async {
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    for (var run = 0; run < 2; run++) {
      // A fresh widget tree, as after the app process restarts.
      await tester.pumpWidget(const SizedBox());
      await coldStart(tester, lessonPath(_coordinates));
      await lesson.pumpUntilFound(
          tester, find.byKey(const ValueKey('lessonReviewPendingNote')));
      await tapBack(tester);
      expect(await hubTopicOnScreen(tester), 'geometry_measures',
          reason: 'run $run');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('unsupported lesson: still rejected, Back is safe',
      (tester) async {
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    final before = await prefsSnapshot();
    await coldStart(tester, lessonPath('not_a_real_lesson'));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonUnavailableNotice')));
    await tapBack(tester);
    expect(await hubTopicOnScreen(tester), lessonParentFallbackTopicId);
    expect(await prefsSnapshot(), before);
    expect(tester.takeException(), isNull);
  });

  testWidgets('production: a disabled lesson is still denied, Back is safe',
      (tester) async {
    LessonAvailabilityService.instance = production;
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    final before = await prefsSnapshot();
    await coldStart(tester, lessonPath(_coordinates));
    await lesson.pumpUntilFound(
        tester, find.byKey(const Key('lessonUnavailableNotice')));
    expect(find.text('Coordinates and translations'), findsNothing);
    await tapBack(tester);
    expect(await hubTopicOnScreen(tester), 'geometry_measures');
    // The Hub still offers no card for the disabled lesson.
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const ValueKey('topicHubLessonCard-$_coordinates')),
        findsNothing);
    expect(LessonProgressService.instance.recordsFor(_coordinates), isEmpty);
    expect(await prefsSnapshot(), before);
    expect(tester.takeException(), isNull);
  });

  testWidgets('normal navigation is unchanged: Hub → lesson → Back → Hub',
      (tester) async {
    lesson.setViewport(tester, lesson.pixel6aPortrait);
    await pumpRealRoute(tester, '/topics');
    await tapNoSettle(tester, 'Geometry & Measures');
    await pumpUntilLoaded(tester);
    final card = find.byKey(const ValueKey('topicHubLessonCard-$_coordinates'));
    await lesson.pumpUntilFound(tester, card);
    await lesson.tapAndSettle(tester, card);
    await lesson.pumpUntilFound(
        tester, find.byKey(const ValueKey('lessonReviewPendingNote')));
    // The lesson was pushed on the Hub the learner came from, whose topic
    // is the caller's; no lesson lookup is involved.
    TopicHubRoutePage page() => tester.widget<TopicHubRoutePage>(
        find.byType(TopicHubRoutePage, skipOffstage: false));
    expect(page().topicId, 'geometry_measures');
    expect(page().lessonId, isNull);
    await tapBack(tester);
    expect(await hubTopicOnScreen(tester), 'geometry_measures');
    expect(page().topicId, 'geometry_measures');
    expect(tester.takeException(), isNull);
  });

  group('lessonParentTopicId fails safely', () {
    Future<String> topicWith(String? index, String lessonId) =>
        lessonParentTopicId(lessonId,
            catalog: LessonCatalogService(bundle: _IndexBundle(index)));

    test('the real index gives each lesson its topic', () async {
      for (final MapEntry(key: id, value: topic) in _lessons.entries) {
        expect(await lessonParentTopicId(id), topic);
      }
    });

    test('a valid row gives its topic', () async {
      expect(await topicWith(_index('algebra'), 'some_lesson'), 'algebra');
    });

    test('a lesson not in the index falls back', () async {
      expect(await topicWith(_index('algebra'), 'other_lesson'),
          lessonParentFallbackTopicId);
    });

    test('an unknown topic id falls back', () async {
      expect(await topicWith(_index('not_a_topic'), 'some_lesson'),
          lessonParentFallbackTopicId);
    });

    test('a malformed index falls back', () async {
      expect(await topicWith('{not json', 'some_lesson'),
          lessonParentFallbackTopicId);
      expect(await topicWith('{"schemaVersion": 99, "lessons": []}',
              'some_lesson'),
          lessonParentFallbackTopicId);
    });

    test('a missing index falls back', () async {
      expect(
          await topicWith(null, 'some_lesson'), lessonParentFallbackTopicId);
    });
  });
}
