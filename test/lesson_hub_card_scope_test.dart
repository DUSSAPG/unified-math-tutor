import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/services/curriculum_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';

import 'support/topic_learning_hub_test_utils.dart';

/// LC-1: the lesson card is driven by the lesson index, so exactly one
/// (topic, stage) cell has a lesson today. One real Hub load (KS4 Ratio)
/// confirms no lesson card appears where there is no lesson.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
      'only KS3 Ratio & Proportion, KS3 Algebra and KS3 Geometry & Measures '
      'have a lesson among all 77 cells', () async {
    final manifest = jsonDecode(
            File('assets/config/curriculum_manifest.json').readAsStringSync())
        as Map<String, dynamic>;
    final cells =
        (manifest['topicStageRecords'] as List).cast<Map<String, dynamic>>();
    expect(cells, hasLength(77));
    final withLesson = <String>[];
    for (final c in cells) {
      final lessons = await LessonCatalogService.instance.lessonsFor(
        topicId: c['topicId'] as String,
        stage: c['stage'] as String,
      );
      if (lessons.isNotEmpty) withLesson.add('${c['topicId']}@${c['stage']}');
    }
    // LC-3.1 adds KS3 Algebra and LC-4.1 the teaching-only Coordinates
    // lesson at geometry_measures @ KS3; every other cell still has none.
    expect(withLesson,
        ['ratio_proportion@KS3', 'algebra@KS3', 'geometry_measures@KS3']);
  });

  testWidgets('KS4 Ratio & Proportion Hub shows no lesson card',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await CurriculumService.instance.select('ks4');
    await tester.pumpWidget(wrapHubWithRouter('ratio_proportion'));
    await pumpUntilLoaded(tester);
    expect(activityCard('topicDrill'), findsOneWidget,
        reason: 'the Hub loaded real KS4 capabilities');
    expect(
        find.byKey(
            const ValueKey('topicHubLessonCard-lc1_ks3_ratio_foundations')),
        findsNothing);
    expect(find.text('LESSON'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
