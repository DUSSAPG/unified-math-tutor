import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_maths_help.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_maths_help_catalog.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_progress.dart';
import 'package:unified_math_tutor/models/exact_fraction.dart';
import 'package:unified_math_tutor/services/topic_catalog_service.dart';
import 'dart:ui' show Locale;

Map<String, Object?> mutable(ParentMathsHelp g) =>
    Map<String, Object?>.from(jsonDecode(jsonEncode(g.toJson())) as Map);
ParentMathsHelp guide(String topic) =>
    parentMathsHelp.singleWhere((g) => g.topicId == topic);
Map<String, Object?> record(
        {String owner = 'a', int version = 1, String result = 'incorrect'}) =>
    {
      'schemaVersion': 1,
      'learnerScopeId': 'learner:$owner',
      'lessonId': 'algebra',
      'contentVersion': version,
      'type': 'question_answered',
      'timestamp': '2026-01-01T00:00:00Z',
      'sessionInstanceId': 's1',
      'contentRef': 'q1',
      'result': result,
    };
ParentProgressSnapshot project(List<Map<String, Object?>> records,
        {String? checkpoint}) =>
    projectParentProgress(
      learnerId: 'a',
      records: records.map(jsonEncode).toList(),
      checkpoint: checkpoint,
      lessonTopics: const {'algebra': 'algebra'},
      lessonStages: const {'algebra': 'KS3'},
      lessonVersions: const {'algebra': 1},
    );
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
      'five unique versioned drafts, deterministic round trip and no approvals',
      () {
    expect(parentMathsHelp, hasLength(5));
    expect(parentMathsHelp.map((g) => g.id).toSet(), hasLength(5));
    for (final g in parentMathsHelp) {
      final json = g.toJson();
      expect(json['schemaVersion'], ParentMathsHelp.schema);
      expect(json['educatorReview'], 'pending');
      expect(json['stageReview'], 'pending');
      expect(json['distribution'], 'development_only');
      expect(json['objectiveIds'], isEmpty);
      expect(g.coaching.toSet().length, greaterThanOrEqualTo(3));
      expect(g.misconceptions, hasLength(2));
      expect(g.example.steps.length, greaterThanOrEqualTo(3));
      expect(jsonEncode(ParentMathsHelp.fromJson(mutable(g)).toJson()),
          jsonEncode(json));
      expect(json['provenance'], {
        'origin': 'original_authored',
        'reference': 'MI-PARENT-05',
        'privateBookTextIncluded': false
      });
    }
    expect(
        () => validateParentHelpCatalog(
            [...parentMathsHelp, parentMathsHelp.first]),
        throwsFormatException);
    expect(
        () => validateParentHelpCatalog(
            [parentMathsHelp.first, ...parentMathsHelp.take(4)]),
        throwsFormatException);
  });
  test('all canonical topic IDs exist; stage labels are explicitly proposed',
      () async {
    final catalog = TopicCatalogService();
    for (final g in parentMathsHelp) {
      expect((await catalog.byId(g.topicId, const Locale('en', 'GB'))).id,
          g.topicId);
      expect(ParentMathsHelp.proposedStages[g.topicId], g.stageId);
      expect(g.toJson()['stageReview'], 'pending');
    }
  });
  for (final mutation in [
    'schema',
    'unknown',
    'missing',
    'approval',
    'stageApproval',
    'distribution',
    'stage',
    'identity',
    'provenance',
    'prompts',
    'objectives',
    'verification',
    'family',
    'injectedSteps'
  ]) {
    test('schema refuses $mutation', () {
      final json = mutable(parentMathsHelp.first);
      switch (mutation) {
        case 'schema':
          json['schemaVersion'] = 'mi-parent-help/v2';
        case 'unknown':
          json['hiddenPrivatePassage'] = 'not allowed';
        case 'missing':
          json.remove('explanation');
        case 'approval':
          json['educatorReview'] = 'approved';
        case 'stageApproval':
          json['stageReview'] = 'approved';
        case 'distribution':
          json['distribution'] = 'production';
        case 'stage':
          json['stageId'] = 'KS5';
        case 'identity':
          json['id'] = 'changed';
        case 'provenance':
          (json['provenance'] as Map)['privateBookTextIncluded'] = true;
        case 'prompts':
          json['coaching'] = ['one', 'two'];
        case 'objectives':
          json['objectiveIds'] = ['unapproved'];
        case 'verification':
          (json['verification'] as Map)['scope'] = 'whole_topic';
        case 'family':
          json['topicId'] = 'percentages';
          json['id'] = 'MI.PARENT05.PERCENTAGES.V1';
        case 'injectedSteps':
          (json['example'] as Map)['steps'] = ['3 × 3 = 8'];
      }
      expect(() => ParentMathsHelp.fromJson(json), throwsFormatException);
    });
  }
  for (final g in parentMathsHelp) {
    test('${g.topicId} rejects every corrupted mathematical claim', () {
      for (final key in g.example.claims.keys) {
        final json = mutable(g);
        final claims = (json['example'] as Map)['claims'] as Map;
        claims[key] = (claims[key] as int) + 1;
        expect(() => ParentMathsHelp.fromJson(json), throwsFormatException,
            reason: key);
      }
    });
  }
  test(
      'geometry cannot be promoted from arithmetic evidence to verified mathematics',
      () {
    final geometry = guide('geometry_measures');
    expect(geometry.requiresMathematicalReview, isTrue);
    expect((geometry.toJson()['verification'] as Map)['status'],
        'independent_arithmetic_only_review_pending');
    final json = mutable(geometry);
    (json['verification'] as Map)['status'] = 'exact_checks_passed';
    expect(() => ParentMathsHelp.fromJson(json), throwsFormatException);
    expect(parentMathsHelp.where((g) => !g.requiresMathematicalReview),
        hasLength(4));
  });
  test(
      'real current-version catalog link is isolated and does not write saved records',
      () async {
    final current = record()..['lessonId'] = 'lc3_ks3_linear_equations';
    SharedPreferences.setMockInitialValues({
      'lesson_evidence_v1_learner:a': [jsonEncode(current)]
    });
    final prefs = await SharedPreferences.getInstance();
    final before = {for (final k in prefs.getKeys()) k: prefs.get(k)};
    final a = await LocalParentProgressSource().load('a');
    final b = await LocalParentProgressSource().load('b');
    expect(a.topicStages, {
      'algebra': ['KS3']
    });
    expect(b.topicStages, isEmpty);
    expect({for (final k in prefs.getKeys()) k: prefs.get(k)}, before);
  });
  test('immutable after validation, including caller and serialisation aliases',
      () {
    final raw = mutable(parentMathsHelp.first);
    final g = ParentMathsHelp.fromJson(raw);
    (raw['coaching'] as List)[0] = 'changed';
    expect(g.coaching.first, isNot('changed'));
    expect(() => ((g.toJson()['coaching'] as List)[0] = 'changed'),
        throwsUnsupportedError);
    expect(() => g.example.claims['answer'] = 999, throwsUnsupportedError);
  });
  test(
      'fraction independently enumerated; misconception contrasts use equal wholes',
      () {
    final count = [
      for (var i = 0; i < 12; i++)
        if (i % 4 < 3) i
    ].length;
    expect(count, 9);
    expect(guide('fractions').example.claims['answer'], count);
    expect(ExactFraction(count, 12), ExactFraction(3, 4));
    expect(ExactFraction(1, 8).compareTo(ExactFraction(1, 4)), lessThan(0));
    expect(guide('fractions').misconceptions.last,
        contains('Each eighth is smaller than each quarter'));
  });
  test('percentage independently counted, including home activity facts', () {
    final count = [
      for (var i = 0; i < 80; i++)
        if (i % 4 == 0) i
    ].length;
    expect(guide('percentages').example.claims['answer'], count);
    expect(ExactFraction(count, 80), ExactFraction(25, 100));
    expect(ExactFraction(2 * count, 80), ExactFraction(50, 100));
  });
  test('ratio independently enumerated, not just the authored division', () {
    final candidates = [
      for (var a = 0; a <= 30; a++)
        if (a * 3 == (30 - a) * 2) a
    ];
    expect(candidates, [12]);
    expect(guide('ratio_proportion').example.claims['firstShare'],
        candidates.single);
    expect(guide('ratio_proportion').example.claims['secondShare'],
        30 - candidates.single);
    expect(ExactFraction(candidates.single, 30), ExactFraction(2, 5));
  });
  test('algebra independently enumerated with misconception witness', () {
    final candidates = [
      for (var x = -20; x <= 20; x++)
        if (3 * x + 4 == 19) x
    ];
    expect(candidates, [5]);
    expect(guide('algebra').example.claims['answer'], candidates.single);
    final left = 3 * 2 + 4, right = 7 * 2;
    expect(left, isNot(right));
    expect(guide('algebra').misconceptions.last,
        contains('= $left, while 7 × 2 = $right'));
  });
  test('rectangle and equal-perimeter activity independently enumerated', () {
    int cells(int l, int w) => [
          for (var y = 0; y < w; y++)
            for (var x = 0; x < l; x++) (x, y)
        ].length;
    final a = cells(6, 4), b = cells(7, 3);
    expect(guide('geometry_measures').example.claims['area'], a);
    expect(guide('geometry_measures').example.claims['perimeter'],
        [6, 4, 6, 4].reduce((a, b) => a + b));
    expect(6 + 4 + 6 + 4, 7 + 3 + 7 + 3);
    expect(a, isNot(b));
    expect(guide('geometry_measures').misconceptions.last,
        contains('areas are $a and $b cm²'));
  });
  test(
      'bounded integer parameters reject zero, floating, huge and invalid fractions',
      () {
    for (final invalid in [0, -1, 1.5, 1001]) {
      final json = mutable(parentMathsHelp.first);
      ((json['example'] as Map)['values'] as Map)['denominator'] = invalid;
      expect(() => ParentMathsHelp.fromJson(json), throwsFormatException);
    }
  });
  test('only validated current-version scoped records form topic-stage links',
      () {
    // An incorrect submitted answer establishes activity, not weakness or mastery.
    final a = project([record()]);
    expect(a.topicStages, {
      'algebra': ['KS3']
    });
    expect(a.correct, 0);
    expect(a.answered, 1);
    expect(project([record(owner: 'b')]).topicStages, isEmpty);
    expect(project([record(version: 2)]).topicStages, isEmpty);
    expect(project([record(), record(result: 'correct')]).topicStages, isEmpty,
        reason: 'conflicting result');
    final unknown = record()..['lessonId'] = 'unknown';
    expect(project([unknown]).topicStages, isEmpty);
    expect(project([]).topicStages, isEmpty,
        reason: 'no unanswered-question inference');
  });
}
