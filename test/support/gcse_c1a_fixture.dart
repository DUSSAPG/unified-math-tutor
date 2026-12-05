import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';

/// GCSE-C1A test harness (no `main()`, never run on its own).
///
/// The C1A foundation contract is a design document, not a lesson asset:
/// nothing in `assets/` names the proposed lesson. To exercise the shell
/// it proposes (Learn → Worked examples → Finish, no questions) these tests
/// generate a lesson in that shape whose every learner-facing string is a
/// visible placeholder. No explanation, worked example, question, answer or
/// curriculum mapping is authored here: the one curriculum ID is a fixture
/// marker, never a real mapping.
const contractPath =
    'docs/learning_architecture/gcse_c1a/gcse_c1a_lesson_foundation.proposed.v1.json';
const indexAsset = 'assets/lessons/index.json';
const configAsset = 'assets/config/lesson_availability.json';
const fixtureStructureAsset = 'test-fixture/gcse_c1a/structure.json';
const fixtureTextAsset = 'test-fixture/gcse_c1a/text.en-GB.json';
const fixtureCurriculumId = 'c1a_fixture.not_a_curriculum_mapping';
const placeholder = 'C1A fixture placeholder, not teaching content';

Map<String, dynamic> readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Map<String, dynamic> contract() => readJson(contractPath);

String proposedLessonId() =>
    (contract()['lesson'] as Map<String, dynamic>)['proposedLessonId']
        as String;

Map<String, dynamic> proposedDeclaration() =>
    ((contract()['capabilities'] as Map<String, dynamic>)['indexDeclaration']
            as Map<String, dynamic>)
        .cast<String, dynamic>();

/// A lesson structure in the proposed shape: the contract's objectives,
/// section slots and worked-example slots, in order, with no practice.
Map<String, dynamic> fixtureStructure() {
  final c = contract();
  final lesson = c['lesson'] as Map<String, dynamic>;
  final objectives = (c['objectives'] as List).cast<Map<String, dynamic>>();
  return {
    'schemaVersion': 1,
    'lessonId': lesson['proposedLessonId'],
    'contentVersion': 1,
    'reviewStatus': lesson['reviewStatus'],
    'curriculumMapping': 'england_national_curriculum',
    'topicId': lesson['topicId'],
    'stage': lesson['stage'],
    'curriculumObjectiveIds': [fixtureCurriculumId],
    'curriculumObjectiveIdAuthority': 'app_internal',
    'curriculumCoverage': {fixtureCurriculumId: 'partial'},
    'provenance': {
      'authorship': 'test_fixture',
      'sources': <String>[],
      'note': placeholder,
    },
    'objectives': [
      for (final o in objectives)
        {
          'id': o['lessonObjectiveId'],
          'curriculumObjectiveId': fixtureCurriculumId,
        },
    ],
    'prerequisites': [
      {'id': 'c1a_fixture.prerequisite'},
    ],
    'sections': [
      for (final s in (c['sections'] as List).cast<Map<String, dynamic>>())
        {'id': s['slotId'], 'objectiveIds': s['objectiveIds']},
    ],
    'workedExamples': [
      for (final e
          in (c['workedExamples'] as List).cast<Map<String, dynamic>>())
        {
          'id': e['slotId'],
          'objectiveIds': e['objectiveIds'],
          'check': {'kind': 'c1a_fixture_placeholder'},
        },
    ],
    'studioLinks': <Object>[],
  };
}

/// Placeholder text for [fixtureStructure].
Map<String, dynamic> fixtureText() {
  final s = fixtureStructure();
  String p(String what) => '$placeholder ($what)';
  return {
    'lessonId': s['lessonId'],
    'locale': 'en-GB',
    'contentVersion': 1,
    'title': p('title'),
    'summary': p('summary'),
    'objectives': {
      for (final o in (s['objectives'] as List).cast<Map<String, dynamic>>())
        o['id'] as String: p('objective ${o['id']}'),
    },
    'prerequisites': {'c1a_fixture.prerequisite': p('prerequisite')},
    'sections': {
      for (final x in (s['sections'] as List).cast<Map<String, dynamic>>())
        x['id'] as String: {
          'heading': p('heading ${x['id']}'),
          'paragraphs': [p('paragraph ${x['id']}')],
          'keyPoint': p('key point ${x['id']}'),
        },
    },
    'studioLinks': <String, Object>{},
    'workedExamples': {
      for (final x
          in (s['workedExamples'] as List).cast<Map<String, dynamic>>())
        x['id'] as String: {
          'title': p('title ${x['id']}'),
          'problem': p('problem ${x['id']}'),
          'steps': [
            {
              'explanation': p('step ${x['id']}'),
              'working': p('working ${x['id']}'),
            },
          ],
          'answer': p('answer ${x['id']}'),
        },
    },
  };
}

/// The committed index plus one row for the fixture, declaring
/// [declaration] (the contract's declaration by default).
String indexWithFixture({Object? declaration, bool omitDeclaration = false}) {
  final index = readJson(indexAsset);
  final structure = fixtureStructure();
  (index['lessons'] as List).add({
    'lessonId': structure['lessonId'],
    'topicId': structure['topicId'],
    'stage': structure['stage'],
    if (!omitDeclaration) 'capabilities': declaration ?? proposedDeclaration(),
    'structureAsset': fixtureStructureAsset,
    'textAssets': {'en-GB': fixtureTextAsset},
  });
  return jsonEncode(index);
}

/// The committed availability configuration with the fixture listed for
/// [environment] (review testing allowed outside production).
String configEnabling(LessonBuildEnvironment environment) {
  final config = readJson(configAsset);
  final entry = (config['environments']
      as Map<String, dynamic>)[environment.name] as Map<String, dynamic>;
  entry['enabledLessons'] = [
    ...entry['enabledLessons'] as List,
    proposedLessonId(),
  ];
  return jsonEncode(config);
}

/// Serves [overrides] first, then files from the repository on disk.
class DiskBundle extends AssetBundle {
  DiskBundle(this.overrides);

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

/// A catalog and availability service over the repository plus the
/// fixture assets and [overrides] (index and configuration).
(LessonCatalogService, LessonAvailabilityService) fixtureServices({
  required LessonBuildEnvironment environment,
  Map<String, String> overrides = const {},
}) {
  final bundle = DiskBundle({
    fixtureStructureAsset: jsonEncode(fixtureStructure()),
    fixtureTextAsset: jsonEncode(fixtureText()),
    ...overrides,
  });
  final catalog = LessonCatalogService(bundle: bundle);
  return (
    catalog,
    LessonAvailabilityService(
      bundle: bundle,
      environment: environment,
      catalog: catalog,
    ),
  );
}
