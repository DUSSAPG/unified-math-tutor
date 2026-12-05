import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
import 'package:unified_math_tutor/models/pitch_coordinates/pitch_coordinates_session.dart';
import 'package:unified_math_tutor/screens/labs/applied_maths_studio_hub_screen.dart'
    show pitchCoordinatesPath;
import 'package:unified_math_tutor/services/lesson_availability_service.dart';

import 'support/lesson_fixture.dart';

/// LC-4.1 Coordinates Learning Foundation: the teaching-only KS3
/// Coordinates lesson. Curriculum record, objective roles, the five worked
/// examples (arithmetic re-derived here, independently of the asset's own
/// check data), the practice-only Pitch Coordinates link, and the generic
/// teaching-only model rules (optional practice, supporting objectives).
const _lessonId = 'lc4_ks3_coordinates_translation';
const _structurePath = 'assets/lessons/$_lessonId.json';
const _textPath = 'assets/lessons/$_lessonId.en-GB.json';
// GCSE-F1F (D-1): the app's own registered route, not a copied string.
// LC-4.1 had '/math-studio/applied-maths-studio/pitch-coordinates', which
// no route matches.
const _pitchRoute = pitchCoordinatesPath;
const _minus = '−';

Map<String, dynamic> _copy(Map<String, dynamic> m) =>
    jsonDecode(jsonEncode(m)) as Map<String, dynamic>;

/// A 2-D integer position, independent of any app type.
typedef _P = (int, int);

_P _pair(Object? raw) {
  final l = (raw as List).cast<int>();
  expect(l, hasLength(2));
  return (l[0], l[1]);
}

/// Signed displacement for a direction word and a step count.
_P _step(Map<String, dynamic> m) {
  final n = m['steps'] as int;
  expect(n, greaterThan(0));
  return switch (m['direction']) {
    'left' => (-n, 0),
    'right' => (n, 0),
    'up' => (0, n),
    'down' => (0, -n),
    _ => throw StateError('bad direction ${m['direction']}'),
  };
}

_P _add(_P a, _P b) => (a.$1 + b.$1, a.$2 + b.$2);

/// Quadrant by sign, or null on an axis.
String? _quadrant(_P p) {
  if (p.$1 == 0 || p.$2 == 0) return null;
  return 'x_${p.$1 > 0 ? 'positive' : 'negative'}'
      '_y_${p.$2 > 0 ? 'positive' : 'negative'}';
}

/// How "(x, y)" is printed in the lesson text (true minus sign).
String _show(_P p) => '(${_fmt(p.$1)}, ${_fmt(p.$2)})';
String _fmt(int v) => v < 0 ? '$_minus${-v}' : '$v';

void main() {
  late Map<String, dynamic> structure;
  late Map<String, dynamic> text;
  late Lesson lesson;

  setUpAll(() {
    structure = readJson(_structurePath);
    text = readJson(_textPath);
    lesson = Lesson.bind(structure, text);
  });

  Map<String, dynamic> check(String id) => lesson.workedExamples
      .singleWhere((e) => e.id == id)
      .check
      .cast<String, dynamic>();

  WorkedExample example(String id) =>
      lesson.workedExamples.singleWhere((e) => e.id == id);

  group('identity and curriculum record', () {
    test('binds as a pending, original, teaching-only KS3 lesson', () {
      expect(lesson.lessonId, _lessonId);
      expect(lesson.topicId, 'geometry_measures');
      expect(lesson.stage, 'KS3');
      expect(lesson.reviewStatus, LessonReviewStatus.pendingEducationalReview);
      expect(lesson.provenance.authorship, 'original');
      expect(lesson.provenance.sources, isEmpty);
      expect(lesson.title, 'Coordinates and translations');
      expect(lesson.practice, isNull);
      expect(lesson.assessment, isNull);
      expect(lesson.hasQuestions, isFalse);
      expect(lesson.practiceSessions, isEmpty);
    });

    test('classified as KS3 consolidation, never as first introduction', () {
      final c = structure['curriculumClassification'] as Map<String, dynamic>;
      expect(c['stage'], 'KS3');
      expect(c['kind'], 'consolidation');
      final note = c['note'] as String;
      expect(note, contains('first taught in Years 4 to 6'));
      expect(note, contains('does not claim to introduce'));
      // Nothing in the lesson's own text says it introduces these ideas.
      final all = File(_textPath).readAsStringSync().toLowerCase();
      for (final claim in ['introduc', 'for the first time', 'new idea']) {
        expect(all.contains(claim), isFalse, reason: claim);
      }
    });

    test('no vector notation is used or claimed as required', () {
      final all = File(_textPath).readAsStringSync().toLowerCase();
      expect(all.contains('vector'), isFalse);
      final notes =
          (structure['curriculumScopeNotes'] as List).cast<String>().join(' ');
      expect(notes, contains('not claimed as required'));
    });

    test('app-internal objective ids with partial coverage', () {
      expect(lesson.curriculumObjectiveIdAuthority, 'app_internal');
      expect(lesson.curriculumObjectiveIds, [
        'eng_nc.ks2.y4.coordinates_first_quadrant',
        'eng_nc.ks3.algebra.coordinates_four_quadrants',
        'eng_nc.ks3.geometry.translations_of_figures',
      ]);
      expect(lesson.curriculumCoverage.values.toSet(),
          {LessonCurriculumCoverage.partial});
    });

    test('verified DfE references: statement, page and official URL', () {
      final refs = (structure['curriculumReferences'] as List)
          .cast<Map<String, dynamic>>();
      final byId = {for (final r in refs) r['id'] as String: r};
      expect(byId, hasLength(refs.length), reason: 'unique ids');
      const ks2 = 'https://assets.publishing.service.gov.uk/media/'
          '5a7da548ed915d2ac884cb07/PRIMARY_national_curriculum_-_'
          'Mathematics_220714.pdf';
      const ks3 = 'https://assets.publishing.service.gov.uk/media/'
          '5a7c1408e5274a1f5cc75a68/SECONDARY_national_curriculum_-_'
          'Mathematics.pdf';
      const expected = {
        'eng_nc.ks2.y4.coordinates_first_quadrant': (
          ks2,
          '29',
          'describe positions on a 2-D grid as coordinates in the first quadrant'
        ),
        'eng_nc.ks2.y4.describe_movements_as_translations': (
          ks2,
          '29',
          'describe movements between positions as translations of a given unit to the left/right and up/down'
        ),
        'eng_nc.ks2.y4.plot_points_complete_polygon': (
          ks2,
          '29',
          'plot specified points and draw sides to complete a given polygon'
        ),
        'eng_nc.ks2.y5.reflection_translation_position': (
          ks2,
          '37–38',
          'identify, describe and represent the position of a shape following a reflection or translation, using the appropriate language, and know that the shape has not changed'
        ),
        'eng_nc.ks2.y6.full_coordinate_grid': (
          ks2,
          '45',
          'describe positions on the full coordinate grid (all four quadrants)'
        ),
        'eng_nc.ks2.y6.translate_shapes_coordinate_plane': (
          ks2,
          '45',
          'draw and translate simple shapes on the coordinate plane, and reflect them in the axes'
        ),
        'eng_nc.ks3.algebra.coordinates_four_quadrants': (
          ks3,
          '6',
          'work with coordinates in all four quadrants'
        ),
        'eng_nc.ks3.geometry.translations_of_figures': (
          ks3,
          '8',
          'identify properties of, and describe the results of, translations, rotations and reflections applied to given figures'
        ),
      };
      expect(byId.keys.toSet(), expected.keys.toSet());
      for (final MapEntry(key: id, value: (url, page, statement))
          in expected.entries) {
        final r = byId[id]!;
        expect(r['idAuthority'], 'app_internal', reason: id);
        expect(r['url'], url, reason: id);
        expect(r['page'], page, reason: id);
        expect(r['statement'], statement, reason: id);
        expect(r['source'], startsWith('Department for Education'), reason: id);
      }
      // Every curriculum objective of the lesson has a verified reference.
      for (final id in lesson.curriculumObjectiveIds) {
        expect(byId.containsKey(id), isTrue, reason: id);
      }
      // Mapped objectives agree with the lesson objectives.
      for (final o in lesson.objectives) {
        final r = byId[o.curriculumObjectiveId]!;
        expect((r['mappedObjectiveIds'] as List), contains(o.id), reason: o.id);
      }
    });

    test('prerequisites point at real curriculum topics', () {
      final manifest = readJson('assets/config/curriculum_manifest.json');
      final topics = {
        for (final c in (manifest['topicStageRecords'] as List)
            .cast<Map<String, dynamic>>())
          c['topicId'] as String,
      };
      expect(lesson.prerequisites.map((p) => p.id), [
        'number.negative_numbers',
        'number.number_line',
        'geometry.polygons_basic',
      ]);
      for (final p in lesson.prerequisites) {
        expect(topics, contains(p.topicId), reason: p.id);
      }
    });

    test('the manifest cell is not claimed as covered', () {
      // The lesson is teaching only; the curriculum manifest is unchanged
      // and Geometry & Measures @ KS3 still records no drillable content.
      final manifest = readJson('assets/config/curriculum_manifest.json');
      final cell = (manifest['topicStageRecords'] as List)
          .cast<Map<String, dynamic>>()
          .singleWhere((c) =>
              c['topicId'] == 'geometry_measures' && c['stage'] == 'KS3');
      expect(jsonEncode(cell).contains(_lessonId), isFalse);
    });
  });

  group('objectives, sections and assessment status', () {
    test('four objectives; grid basics is supporting only', () {
      expect(lesson.objectives.map((o) => (o.id, o.role)), [
        ('ks3_coord.grid_basics', LessonObjectiveRole.supporting),
        ('ks3_coord.four_quadrants', LessonObjectiveRole.assessed),
        ('ks3_coord.translate', LessonObjectiveRole.assessed),
        ('ks3_coord.describe_move', LessonObjectiveRole.assessed),
      ]);
    });

    test('all objectives are not assessed: no practice, no questions', () {
      for (final o in lesson.objectives) {
        expect(lesson.objectiveHasPractice(o.id), isFalse, reason: o.id);
      }
      final status = structure['assessmentStatus'] as Map<String, dynamic>;
      expect(status['hasQuestions'], isFalse);
      expect(status['objectivesAssessed'], isEmpty);
      expect(status['outstandingDecisions'], ['D-4', 'D-8']);
      expect(structure.containsKey('practice'), isFalse);
      expect(text.containsKey('practiceExplanations'), isFalse);
      expect(text.containsKey('practiceEvidenceScope'), isFalse);
    });

    test('the eight sections in teaching order', () {
      expect(lesson.sections.map((s) => s.id), [
        'axes_origin',
        'ordered_pairs',
        'signed_coordinates',
        'four_quadrants',
        'read_plot',
        'translate_point',
        'translate_shape',
        'describe_reverse',
      ]);
      // Grid basics is taught only in the opening supporting sections.
      expect(
          lesson.sections
              .where((s) => s.objectiveIds.contains('ks3_coord.grid_basics'))
              .map((s) => s.id),
          ['axes_origin', 'ordered_pairs']);
    });

    test('no assessment-format answer types are introduced', () {
      final formats = LessonAnswerFormat.values.map((f) => f.wireValue);
      for (final f in ['coordinate_pair', 'move_pair', 'plot_point']) {
        expect(formats, isNot(contains(f)));
      }
    });
  });

  group('worked examples (arithmetic re-derived independently)', () {
    test('five original examples covering the required skills', () {
      expect(lesson.workedExamples.map((e) => e.id), [
        'we1_read_signed_pair',
        'we2_identify_quadrant',
        'we3_plot_point',
        'we4_translate_point',
        'we5_shape_and_reverse',
      ]);
    });

    test('WE1 reading a signed pair: 6 left, 3 up is (−6, 3)', () {
      final c = check('we1_read_signed_pair');
      final p = _add(_step(c['horizontal'] as Map<String, dynamic>),
          _step(c['vertical'] as Map<String, dynamic>));
      expect(p, (-6, 3));
      expect(_pair(c['result']), p);
      final mis = c['misconceptions'] as Map<String, dynamic>;
      expect(_pair(mis['swapped']), (p.$2, p.$1));
      expect(_pair(mis['signDropped']), (p.$1.abs(), p.$2.abs()));
      for (final m in mis.values) {
        expect(_pair(m), isNot(p));
      }
      final e = example('we1_read_signed_pair');
      expect(e.answer, contains(_show(p)));
      expect(e.answerSpoken, contains('negative 6, 3'));
    });

    test('WE2 identifying a quadrant, and a point on an axis', () {
      final c = check('we2_identify_quadrant');
      final q = _pair(c['point']);
      expect(q, (7, -2));
      expect(_quadrant(q), 'x_positive_y_negative');
      expect(c['quadrant'], _quadrant(q));
      final onAxis = _pair(c['onAxisPoint']);
      expect(_quadrant(onAxis), isNull);
      expect(onAxis.$1, 0);
      expect(c['onAxis'], 'y');
      final e = example('we2_identify_quadrant');
      expect(e.answer, contains('x is positive and y is negative'));
      expect(e.answer, contains('not in a quadrant'));
    });

    test('WE3 plotting (−3, −7): 3 left then 7 down', () {
      final c = check('we3_plot_point');
      final p = _pair(c['point']);
      final reached = _add(_step(c['horizontal'] as Map<String, dynamic>),
          _step(c['vertical'] as Map<String, dynamic>));
      expect(reached, p);
      expect(p, (-3, -7));
      expect(c['quadrant'], _quadrant(p));
      final swapped =
          _pair((c['misconceptions'] as Map<String, dynamic>)['swapped']);
      expect(swapped, (p.$2, p.$1));
      expect(swapped, isNot(p));
      expect(example('we3_plot_point').answer, contains(_show(p)));
    });

    test('WE4 translating a point: (−6, 2) by 5 right, 3 down', () {
      final c = check('we4_translate_point');
      final start = _pair(c['start']);
      final move = _pair(c['move']);
      final image = _add(start, move);
      expect(start, (-6, 2));
      expect(move, (5, -3));
      expect(image, (-1, -1));
      expect(_pair(c['result']), image);
      final mis = c['misconceptions'] as Map<String, dynamic>;
      expect(_pair(mis['oneAxisOnly']), (start.$1 + move.$1, start.$2));
      // Moves swapped: 3 right and 5 down instead of 5 right and 3 down.
      expect(_pair(mis['movesSwapped']),
          (start.$1 + move.$2.abs(), start.$2 - move.$1.abs()));
      final e = example('we4_translate_point');
      expect(e.steps[0].working, '${_fmt(start.$1)} + 5 = ${_fmt(image.$1)}');
      expect(e.steps[1].working, '2 $_minus 3 = ${_fmt(image.$2)}');
      expect(e.answer, contains(_show(image)));
    });

    test('WE5 translating a shape and the movement back', () {
      final c = check('we5_shape_and_reverse');
      final move = _pair(c['move']);
      final reverse = _pair(c['reverse']);
      expect(move, (-6, -2));
      expect(_add(move, reverse), (0, 0));
      final vertices = (c['vertices'] as Map).cast<String, Object?>();
      final image = (c['image'] as Map).cast<String, Object?>();
      expect(vertices.keys, ['A', 'B', 'C']);
      for (final v in vertices.keys) {
        final p = _pair(vertices[v]);
        final i = _pair(image[v]);
        expect(i, _add(p, move), reason: v);
        expect(_add(i, reverse), p, reason: v);
      }
      // Side lengths unchanged (the shape has only moved).
      int dist2(_P a, _P b) =>
          (a.$1 - b.$1) * (a.$1 - b.$1) + (a.$2 - b.$2) * (a.$2 - b.$2);
      for (final (a, b) in [('A', 'B'), ('A', 'C'), ('B', 'C')]) {
        expect(dist2(_pair(image[a]), _pair(image[b])),
            dist2(_pair(vertices[a]), _pair(vertices[b])),
            reason: '$a$b');
      }
      final e = example('we5_shape_and_reverse');
      for (final v in ['A', 'B', 'C']) {
        expect(e.answer, contains('$v′${_show(_pair(image[v]))}'));
      }
      expect(e.answer, contains('6 units right and 2 units up'));
    });

    test(
        'no worked example uses a value the Pitch Coordinates deck can '
        'produce', () {
      // D-10 (blueprint): lesson values stay disjoint from the activity.
      final positions = <_P>{};
      final translations = <(_P, _P)>{};
      for (final start in PitchStart.values) {
        for (final items in pitchSlotCandidates(start).values) {
          for (final i in items) {
            positions.add((i.start.x, i.start.y));
            positions.add((i.finish.x, i.finish.y));
            translations.add(((i.start.x, i.start.y), (i.move.x, i.move.y)));
          }
        }
      }
      final lessonPositions = <_P>[
        _pair(check('we1_read_signed_pair')['result']),
        _pair(check('we2_identify_quadrant')['point']),
        _pair(check('we3_plot_point')['point']),
        _pair(check('we4_translate_point')['start']),
      ];
      for (final p in lessonPositions) {
        expect(positions.contains(p), isFalse, reason: '$p');
      }
      final c4 = check('we4_translate_point');
      expect(translations.contains((_pair(c4['start']), _pair(c4['move']))),
          isFalse);
      final c5 = check('we5_shape_and_reverse');
      final move = _pair(c5['move']);
      for (final v in (c5['vertices'] as Map).values) {
        expect(translations.contains((_pair(v), move)), isFalse);
      }
      // The activity's moves never exceed 4 units on an axis; every lesson
      // translation has a component of 5 or more.
      expect(pitchMaxMove, 4);
      expect(
          [move, _pair(c4['move'])]
              .every((m) => m.$1.abs() > pitchMaxMove || m.$2.abs() > 4),
          isTrue);
    });

    test('every signed or primed working has a spoken form', () {
      for (final e in lesson.workedExamples) {
        for (final s in e.steps) {
          if (s.working.contains(_minus) || s.working.contains('′')) {
            expect(s.workingSpoken, isNotNull, reason: '${e.id}: ${s.working}');
            expect(s.workingSpoken!.contains(_minus), isFalse);
          }
        }
        if (e.problem.contains(_minus) || e.problem.contains('′')) {
          expect(e.problemSpoken, isNotNull, reason: e.id);
        }
        if (e.answer.contains(_minus) || e.answer.contains('′')) {
          expect(e.answerSpoken, isNotNull, reason: e.id);
        }
      }
    });

    test('signed values use the true minus sign, never a hyphen', () {
      final hyphenNumber = RegExp(r'(^|[\s(,])-\d');
      for (final e in lesson.workedExamples) {
        for (final s in [
          e.problem,
          e.answer,
          ...e.steps.map((s) => s.working),
          ...e.steps.map((s) => s.explanation),
        ]) {
          expect(hyphenNumber.hasMatch(s), isFalse, reason: '${e.id}: $s');
        }
      }
    });
  });

  group('practice-only Pitch Coordinates link', () {
    test('one link, to the existing route, marked practice only', () {
      expect(lesson.studioLinks, hasLength(1));
      final link = lesson.studioLinks.single;
      expect(link.id, 'pitch_coordinates');
      expect(link.route, _pitchRoute);
      expect(link.text, startsWith('Practice only:'));
      expect(link.text, contains('does not count as evidence'));
      expect(link.text, contains('nothing is saved'));
      final raw = (structure['studioLinks'] as List).single as Map;
      expect(raw['practiceOnly'], isTrue);
      // Only the last section offers it.
      expect(
          lesson.sections
              .where((s) => s.studioLinkIds.isNotEmpty)
              .map((s) => s.id),
          ['describe_reverse']);
    });

    test('the route exists exactly once in the router, unchanged', () {
      final router = File('lib/app/router.dart').readAsStringSync();
      expect(RegExp("path: 'pitch-coordinates'").allMatches(router).length, 1);
      expect(router, contains("path: 'applied-maths-studio'"));
    });

    test('the lesson text never claims the activity is evidence', () {
      final all = File(_textPath).readAsStringSync().toLowerCase();
      for (final claim in [
        'counts as evidence',
        'counts towards',
        'mastery',
        'mastered',
        'progress',
      ]) {
        expect(all.contains(claim), isFalse, reason: claim);
      }
      expect(all, contains('the activity calls a point a spot'));
    });
  });

  group('availability', () {
    test('development and UAT only; production stays disabled', () {
      final raw =
          File('assets/config/lesson_availability.json').readAsStringSync();
      for (final env in [
        LessonBuildEnvironment.development,
        LessonBuildEnvironment.uat,
      ]) {
        final c = LessonAvailabilityConfig.parse(raw, env);
        expect(c.enabledLessons, contains(_lessonId), reason: env.name);
      }
      final prod = LessonAvailabilityConfig.parse(
          raw, LessonBuildEnvironment.production);
      expect(prod.enabledLessons, isEmpty);
      expect(prod.allowPendingReview, isFalse);
      final approvals = readJson('assets/lessons/approvals.json');
      expect(approvals['records'], isEmpty);
    });

    test('index lists the lesson without an assessment pack', () {
      final index = readJson('assets/lessons/index.json');
      final entry = (index['lessons'] as List)
          .cast<Map<String, dynamic>>()
          .singleWhere((l) => l['lessonId'] == _lessonId);
      expect(entry['topicId'], 'geometry_measures');
      expect(entry['stage'], 'KS3');
      expect(entry.containsKey('assessment'), isFalse);
      expect(entry['structureAsset'], _structurePath);
      expect((entry['textAssets'] as Map)['en-GB'], _textPath);
    });
  });

  group('teaching-only model rules (generic)', () {
    test('an unknown objective role fails bind', () {
      final s = _copy(structure);
      ((s['objectives'] as List).first as Map)['role'] = 'optional';
      expect(() => Lesson.bind(s, text), throwsFormatException);
    });

    test('practice text without practice fails bind', () {
      final t = _copy(text)..['practiceEvidenceScope'] = 'Scope.';
      expect(() => Lesson.bind(structure, t), throwsFormatException);
    });

    test('an empty spoken form fails bind', () {
      final t = _copy(text);
      ((t['workedExamples'] as Map)['we1_read_signed_pair']
          as Map)['answerSpoken'] = ' ';
      expect(() => Lesson.bind(structure, t), throwsFormatException);
    });

    test('bank practice may not target a supporting objective', () {
      final s = readJson('assets/lessons/$ratioLessonId.json');
      final t = readJson('assets/lessons/$ratioLessonId.en-GB.json');
      final practiceObjective = (s['practice'] as Map)['objectiveId'];
      ((s['objectives'] as List)
              .cast<Map>()
              .singleWhere((o) => o['id'] == practiceObjective))['role'] =
          'supporting';
      expect(
          () => Lesson.bind(s, t),
          throwsA(isA<FormatException>().having(
              (e) => e.message, 'message', contains('supporting objective'))));
    });

    test('an assessment item may not target a supporting objective', () {
      final s = readJson('assets/lessons/$ratioLessonId.json');
      final t = readJson('assets/lessons/$ratioLessonId.en-GB.json');
      ((s['objectives'] as List)
              .cast<Map>()
              .singleWhere((o) => o['id'] == 'ks3_ratio.notation'))['role'] =
          'supporting';
      final ratio = Lesson.bind(s, t);
      expect(
          () => LessonAssessmentPack.bind(
                readJson('assets/lessons/$ratioPackId.json'),
                readJson('assets/lessons/$ratioPackId.en-GB.json'),
                ratio,
                registry: bindRatioRegistry(ratio),
              ),
          throwsA(isA<FormatException>().having(
              (e) => e.message, 'message', contains('supporting objective'))));
    });

    test(
        'the Ratio lesson is unchanged: all objectives assessed, practice '
        'kept', () {
      final ratio = bindRatioLessonOnly();
      expect(ratio.objectives.map((o) => o.role).toSet(),
          {LessonObjectiveRole.assessed});
      expect(ratio.practice, isNotNull);
      expect(ratio.hasQuestions, isTrue);
    });
  });
}
