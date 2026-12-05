import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';

/// LC-1: lesson contract, stable identifiers, curriculum/topic mapping and
/// the structure/text split. Pure file reads; no widget tree.
const _lessonId = 'lc1_ks3_ratio_foundations';

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Map<String, dynamic> _structure() => _json('assets/lessons/$_lessonId.json');
Map<String, dynamic> _text() => _json('assets/lessons/$_lessonId.en-GB.json');

Map<String, dynamic> _deepCopy(Map<String, dynamic> m) =>
    jsonDecode(jsonEncode(m)) as Map<String, dynamic>;

void main() {
  late Lesson lesson;
  setUpAll(() => lesson = Lesson.bind(_structure(), _text()));

  group('index', () {
    test('lists the lesson once with an en-GB text asset that exists', () {
      // LC-3.1 adds the KS3 Algebra lesson after it (tested in
      // lesson_lc31_algebra_content_test.dart).
      final index = _json('assets/lessons/index.json');
      expect(index['schemaVersion'], 1);
      final lessons = (index['lessons'] as List).cast<Map<String, dynamic>>();
      // LC-3.1 adds Algebra and LC-4.1 the teaching-only Coordinates lesson.
      expect(lessons.map((l) => l['lessonId']), [
        _lessonId,
        'lc3_ks3_linear_equations',
        'lc4_ks3_coordinates_translation',
      ]);
      final entry = lessons.firstWhere((l) => l['lessonId'] == _lessonId);
      expect(File(entry['structureAsset'] as String).existsSync(), isTrue);
      final texts = (entry['textAssets'] as Map).cast<String, String>();
      expect(texts.keys, ['en-GB']);
      expect(File(texts['en-GB']!).existsSync(), isTrue);
      expect(entry['topicId'], lesson.topicId);
      expect(entry['stage'], lesson.stage);
      // LC-2: the original assessment pack, structure and text.
      final assessment = (entry['assessment'] as Map).cast<String, dynamic>();
      expect(assessment['packId'], 'lc2_ks3_ratio_assessment');
      expect(File(assessment['structureAsset'] as String).existsSync(), isTrue);
      final aTexts = (assessment['textAssets'] as Map).cast<String, String>();
      expect(aTexts.keys, ['en-GB']);
      expect(File(aTexts['en-GB']!).existsSync(), isTrue);
    });

    test('pubspec declares the lessons asset folder', () {
      expect(File('pubspec.yaml').readAsStringSync(),
          contains('    - assets/lessons/'));
    });
  });

  group('contract', () {
    test('stable ids, versions and review status', () {
      expect(lesson.lessonId, _lessonId);
      expect(lesson.schemaVersion, Lesson.supportedSchemaVersion);
      // 4: LC-2R.B R-6 teaching text (sharing and equivalent methods).
      // 5: LC-2R.C C-3 (part:whole to part:part, units, worked examples).
      // 6: LC-2R.D C-3c (worked examples for a total from one share and
      // from a difference).
      expect(lesson.contentVersion, 6);
      expect(lesson.reviewStatus, LessonReviewStatus.pendingEducationalReview,
          reason: 'newly authored content stays pending until reviewed');
      expect(lesson.locale, 'en-GB');
      expect(lesson.objectives.map((o) => o.id), [
        'ks3_ratio.notation',
        'ks3_ratio.simplify',
        'ks3_ratio.equivalent',
        'ks3_ratio.share',
      ]);
      expect(lesson.sections.map((s) => s.id),
          ['notation', 'simplify', 'equivalent', 'share']);
      expect(lesson.workedExamples.map((e) => e.id), [
        'we1_simplify',
        'we2_equivalent',
        'we3_share',
        'we4_part_whole_to_part_part',
        'we5_units',
        'we6_total_from_one_share',
        'we7_total_from_difference',
      ]);
      expect(lesson.practice!.setId, '$_lessonId.practice_v1');
      for (var i = 0; i < lesson.practice!.items.length; i++) {
        expect(lesson.practice!.items[i].contentRef,
            '$_lessonId.practice.q${(i + 1).toString().padLeft(2, '0')}');
      }
    });

    test('maps to England KS3 Ratio & Proportion only, no Swiss claim', () {
      expect(lesson.curriculumMapping, 'england_national_curriculum');
      expect(lesson.topicId, 'ratio_proportion');
      expect(lesson.stage, 'KS3');
      expect(lesson.curriculumObjectiveIds, [
        'eng_nc.ks3.ratio.notation_and_simplest_form',
        'eng_nc.ks3.ratio.divide_in_a_ratio',
      ]);
      for (final o in lesson.objectives) {
        expect(
            lesson.curriculumObjectiveIds, contains(o.curriculumObjectiveId));
      }
      final raw = File('assets/lessons/$_lessonId.json').readAsStringSync();
      expect(raw.toLowerCase(), isNot(contains('lehrplan')));
      expect(raw, isNot(contains('-CH')));
      expect(_structure()['textLocales'], ['en-GB']);
    });

    test('curriculum ids are app-internal and coverage is declared partial',
        () {
      // C-5: eng_nc.* ids are this app's own, not DfE-published ids.
      expect(lesson.curriculumObjectiveIdAuthority, 'app_internal');
      // C-2: the lesson teaches part of each statement, never all of it.
      expect(lesson.curriculumCoverage, {
        'eng_nc.ks3.ratio.notation_and_simplest_form':
            LessonCurriculumCoverage.partial,
        'eng_nc.ks3.ratio.divide_in_a_ratio': LessonCurriculumCoverage.partial,
      });
      expect(lesson.curriculumCoverage.values,
          isNot(contains(LessonCurriculumCoverage.full)));
    });

    test('the sharing objective names both ratio kinds it assesses (LC-2)', () {
      final share =
          lesson.objectives.singleWhere((o) => o.id == 'ks3_ratio.share');
      // LC-2 adds original part:whole sharing questions, so the objective
      // now names both kinds (LC-1R had narrowed it to part:part).
      expect(share.text, contains('part:part'));
      expect(share.text, contains('part:whole'));
      expect(lesson.summary, contains('part:part or part:whole ratio'));
      expect(lesson.practice!.evidenceScopeText,
          contains('finding the first part'));
      expect(lesson.practice!.evidenceScopeText, contains('two-part ratio'));
      // Without the LC-2 pack bound, only the bank (sharing) has practice;
      // lesson_assessment_content_test covers the bound lesson.
      expect([
        for (final o in lesson.objectives)
          if (lesson.objectiveHasPractice(o.id)) o.id
      ], [
        'ks3_ratio.share'
      ]);
    });

    test('topic/stage is a real, drillable curriculum manifest cell', () {
      final manifest = _json('assets/config/curriculum_manifest.json');
      final record = (manifest['topicStageRecords'] as List)
          .cast<Map<String, dynamic>>()
          .singleWhere(
              (r) => r['topicId'] == 'ratio_proportion' && r['stage'] == 'KS3');
      expect(record['curriculumMapping'], lesson.curriculumMapping);
      expect(
          (record['activityAvailability'] as Map)['topicDrill'], 'available');
    });

    test('practice and Studio link reference real objectives and routes', () {
      expect(lesson.practice!.objectiveId, 'ks3_ratio.share');
      final link = lesson.studioLink('ratio_foundations')!;
      expect(link.route, '/topics/hub/ratio-foundations');
      expect(link.objectiveIds, ['ks3_ratio.equivalent']);
      expect(
          lesson.sections
              .singleWhere((s) => s.id == 'equivalent')
              .studioLinkIds,
          ['ratio_foundations']);
      // The linked activity's own objective really is ratio scaling and
      // equivalence (lib/services/ratio_foundations_progress_service.dart).
      final rf = File('lib/services/ratio_foundations_progress_service.dart')
          .readAsStringSync();
      expect(rf, contains("objectiveId = 'ratio_scaling_and_equivalence'"));
      expect(File('lib/app/router.dart').readAsStringSync(),
          contains("path: 'ratio-foundations'"));
    });

    test('provenance is original with no external sources', () {
      expect(lesson.provenance.authorship, 'original');
      expect(lesson.provenance.sources, isEmpty);
      final all = File('assets/lessons/$_lessonId.json').readAsStringSync() +
          File('assets/lessons/$_lessonId.en-GB.json').readAsStringSync();
      for (final banned in [
        'z-lib',
        'z-library',
        'Meltzer',
        'CGP',
        'No Problem'
      ]) {
        expect(all, isNot(contains(banned)));
      }
    });

    test('structure holds no learner-facing prose; text holds no structure',
        () {
      final structure = _structure();
      expect(structure.containsKey('title'), isFalse);
      for (final s in (structure['sections'] as List).cast<Map>()) {
        expect(
            {'id', 'objectiveIds', 'studioLinkIds'}.containsAll(s.keys), isTrue,
            reason: 'section ${s['id']} must not carry prose');
      }
      final text = _text();
      expect(text.containsKey('practice'), isFalse);
      expect(text.containsKey('curriculumMapping'), isFalse);
    });
  });

  group('bind fails loudly on incomplete or inconsistent content', () {
    void expectBindError(
        void Function(Map<String, dynamic> s, Map<String, dynamic> t) mutate) {
      final s = _deepCopy(_structure());
      final t = _deepCopy(_text());
      mutate(s, t);
      expect(() => Lesson.bind(s, t), throwsFormatException);
    }

    test(
        'missing objective text',
        () => expectBindError(
            (s, t) => (t['objectives'] as Map).remove('ks3_ratio.share')));
    test(
        'missing practice explanation',
        () => expectBindError((s, t) => (t['practiceExplanations'] as Map)
            .remove('$_lessonId.practice.q03')));
    test(
        'missing worked example text',
        () => expectBindError(
            (s, t) => (t['workedExamples'] as Map).remove('we2_equivalent')));
    test(
        'unknown objective reference',
        () => expectBindError((s, t) =>
            ((s['sections'] as List).first as Map)['objectiveIds'] = ['nope']));
    test(
        'session repeating an item',
        () => expectBindError((s, t) {
              final p = s['practice'] as Map;
              final first = (p['sessions'] as List).first as List;
              first[1] = first[0];
            }));
    test(
        'session referencing an unknown item',
        () => expectBindError((s, t) =>
            (((s['practice'] as Map)['sessions'] as List).first as List)[0] =
                'x'));
    test(
        'duplicate contentRef',
        () => expectBindError((s, t) {
              final items = (s['practice'] as Map)['items'] as List;
              (items[1] as Map)['contentRef'] = (items[0] as Map)['contentRef'];
            }));
    test('text for a different lesson',
        () => expectBindError((s, t) => t['lessonId'] = 'other'));
    test('text for another content version',
        () => expectBindError((s, t) => t['contentVersion'] = 2));
    test('unsupported schema',
        () => expectBindError((s, t) => s['schemaVersion'] = 2));
    test('unknown review status',
        () => expectBindError((s, t) => s['reviewStatus'] = 'reviewed?'));
    test('missing practice evidence scope text',
        () => expectBindError((s, t) => t.remove('practiceEvidenceScope')));
    test(
        'curriculum ids claimed as externally issued',
        () => expectBindError(
            (s, t) => s['curriculumObjectiveIdAuthority'] = 'dfe'));
    test('curriculum coverage missing',
        () => expectBindError((s, t) => s.remove('curriculumCoverage')));
    test(
        'curriculum coverage not matching the curriculum ids',
        () => expectBindError((s, t) => (s['curriculumCoverage'] as Map)
            .remove('eng_nc.ks3.ratio.divide_in_a_ratio')));
    test(
        'unknown curriculum coverage value',
        () => expectBindError((s, t) => (s['curriculumCoverage']
            as Map)['eng_nc.ks3.ratio.divide_in_a_ratio'] = 'complete'));
    test(
        'objective mapped to an unlisted curriculum id',
        () => expectBindError((s, t) => ((s['objectives'] as List).first
            as Map)['curriculumObjectiveId'] = 'eng_nc.ks3.ratio.other'));
  });

  group('text locale resolution', () {
    const entry = LessonIndexEntry(
      lessonId: _lessonId,
      topicId: 'ratio_proportion',
      stage: 'KS3',
      structureAsset: 'x',
      textAssets: {'en-GB': 'y'},
    );
    test('exact, same-language and fallback', () {
      expect(
          LessonCatalogService.resolveTextLocale(
              entry, const Locale('en', 'GB')),
          'en-GB');
      expect(LessonCatalogService.resolveTextLocale(entry, const Locale('en')),
          'en-GB');
      expect(
          LessonCatalogService.resolveTextLocale(
              entry, const Locale('en', 'US')),
          'en-GB');
      expect(
          LessonCatalogService.resolveTextLocale(
              entry, const Locale('de', 'CH')),
          'en-GB');
      expect(
          LessonCatalogService.resolveTextLocale(
              entry, const Locale('fr', 'CH')),
          'en-GB');
    });
    test('a future locale file is picked without copying the structure', () {
      const withDe = LessonIndexEntry(
        lessonId: _lessonId,
        topicId: 'ratio_proportion',
        stage: 'KS3',
        structureAsset: 'x',
        textAssets: {'en-GB': 'y', 'de-CH': 'z'},
      );
      expect(
          LessonCatalogService.resolveTextLocale(
              withDe, const Locale('de', 'CH')),
          'de-CH');
      expect(LessonCatalogService.resolveTextLocale(withDe, const Locale('de')),
          'de-CH');
    });
  });
}
