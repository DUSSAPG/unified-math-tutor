import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Synthetic test-only lesson and pack for the LC-3.1 signed whole-number
/// answer contract (no `main()`, never run on its own).
///
/// This is deliberately not Algebra content: LC-3.1 ships no Algebra
/// questions. The prompts are plain "type this number" fixtures, so the
/// input contract can be tested end to end without authoring assessment
/// items.
const signedLessonId = 'fixture_signed_input';
const signedPackId = 'fixture_signed_pack';
const minus = '−';

Map<String, dynamic> signedLessonStructure() => {
      'schemaVersion': 1,
      'lessonId': signedLessonId,
      'contentVersion': 1,
      'reviewStatus': 'pending_educational_review',
      'curriculumMapping': 'england_national_curriculum',
      'topicId': 'fixture_topic',
      'stage': 'KS3',
      'curriculumObjectiveIds': ['fixture.curriculum'],
      'curriculumObjectiveIdAuthority': 'app_internal',
      'curriculumCoverage': {'fixture.curriculum': 'partial'},
      'provenance': {
        'authorship': 'original',
        'sources': <String>[],
        'note': 'Test fixture.',
      },
      'textLocales': ['en-GB'],
      'objectives': [
        {'id': 'fixture.signed', 'curriculumObjectiveId': 'fixture.curriculum'},
        {
          'id': 'fixture.supporting',
          'curriculumObjectiveId': 'fixture.curriculum',
          'role': 'supporting',
        },
      ],
      'prerequisites': <Object>[],
      'sections': [
        {
          'id': 'only',
          'objectiveIds': ['fixture.signed'],
        },
      ],
      'workedExamples': <Object>[],
      'studioLinks': <Object>[],
    };

Map<String, dynamic> signedLessonText() => {
      'lessonId': signedLessonId,
      'contentVersion': 1,
      'locale': 'en-GB',
      'title': 'Signed input fixture',
      'summary': 'Test fixture.',
      'objectives': {
        'fixture.signed': 'Fixture objective.',
        'fixture.supporting': 'Fixture supporting idea.',
      },
      'prerequisites': <String, String>{},
      'sections': {
        'only': {
          'heading': 'Fixture',
          'paragraphs': ['Fixture.'],
          'keyPoint': 'Fixture.',
        },
      },
      'workedExamples': <String, Object>{},
      'studioLinks': <String, String>{},
    };

Map<String, dynamic> _item(
  String short,
  String format,
  int value, {
  String objective = 'fixture.signed',
  Map<String, dynamic> check = const {},
  String representation = 'bare_symbolic',
}) =>
    {
      'id': '$signedPackId.$short',
      'objectiveId': objective,
      'contentVersion': 1,
      'reviewStatus': 'pending_educational_review',
      'provenance': {'authorship': 'original', 'sources': <String>[]},
      'evidenceGroup': 'fixture.$short',
      'format': format,
      'reasoning': ['read_number'],
      'difficulty': 1,
      'check': {'kind': 'fixture_type_number', ...check},
      'answer': {'value': value},
      'representation': representation,
    };

/// Items in session order: a negative answer, zero, and a positive answer
/// under the unchanged positive-only `integer` format.
Map<String, dynamic> signedPackStructure() => {
      'schemaVersion': 1,
      'packId': signedPackId,
      'lessonId': signedLessonId,
      'contentVersion': 1,
      'reviewStatus': 'pending_educational_review',
      'provenance': {
        'authorship': 'original',
        'sources': <String>[],
        'note': 'Test fixture.',
      },
      'items': [
        _item('negative', 'signed_integer', -4,
            check: {'variable': 'n'}, representation: 'balance_model'),
        _item('zero', 'signed_integer', 0, representation: 'function_machine'),
        _item('positive', 'integer', 12),
      ],
      'sessions': [
        [
          '$signedPackId.negative',
          '$signedPackId.zero',
          '$signedPackId.positive',
        ],
      ],
    };

Map<String, dynamic> _itemText(String prompt, String answer) => {
      'prompt': prompt,
      'steps': ['Fixture explanation.'],
      'answerText': answer,
      'inputLabel': 'Your answer',
    };

Map<String, dynamic> signedPackText() => {
      'packId': signedPackId,
      'contentVersion': 1,
      'locale': 'en-GB',
      'items': {
        '$signedPackId.negative':
            _itemText('Fixture: type negative four.', '${minus}4'),
        '$signedPackId.zero': _itemText('Fixture: type zero.', '0'),
        '$signedPackId.positive': _itemText('Fixture: type twelve.', '12'),
      },
      'objectiveLabels': {
        'fixture.signed': 'Fixture',
        'fixture.supporting': 'Fixture supporting',
      },
      'objectiveEvidenceScopes': {
        'fixture.signed': 'Fixture scope.',
        'fixture.supporting': 'Fixture scope.',
      },
    };

/// An in-memory asset bundle serving only the fixture: index, lesson,
/// pack, availability configuration (development) and an empty approval
/// register. Nothing touches the platform, so it is safe inside a widget
/// test's fake-async zone.
class SignedFixtureBundle extends AssetBundle {
  SignedFixtureBundle()
      : _assets = {
          'assets/lessons/index.json': jsonEncode({
            'schemaVersion': 1,
            'lessons': [
              {
                'lessonId': signedLessonId,
                'topicId': 'fixture_topic',
                'stage': 'KS3',
                // GCSE-F1A: every index row declares its capabilities. The
                // pack has no evidencePolicy block, so it binds as policy 2.
                'capabilities': {
                  'inputContractVersion': 2,
                  'answerFormats': ['signed_integer', 'integer'],
                  'evidencePolicyVersion': 2,
                },
                'structureAsset': 'fixture/lesson.json',
                'textAssets': {'en-GB': 'fixture/lesson.en-GB.json'},
                'assessment': {
                  'packId': signedPackId,
                  'structureAsset': 'fixture/pack.json',
                  'textAssets': {'en-GB': 'fixture/pack.en-GB.json'},
                },
              },
            ],
          }),
          'fixture/lesson.json': jsonEncode(signedLessonStructure()),
          'fixture/lesson.en-GB.json': jsonEncode(signedLessonText()),
          'fixture/pack.json': jsonEncode(signedPackStructure()),
          'fixture/pack.en-GB.json': jsonEncode(signedPackText()),
          'assets/config/lesson_availability.json': jsonEncode({
            'schema': 'lesson-availability/v1',
            'environments': {
              for (final env in ['development', 'uat'])
                env: {
                  'enabledLessons': [signedLessonId],
                  'allowPendingReview': true,
                },
              'production': {
                'enabledLessons': <String>[],
                'allowPendingReview': false,
              },
            },
          }),
          'assets/lessons/approvals.json': jsonEncode({
            'schema': 'lesson-educational-approvals/v1',
            'records': <Object>[],
          }),
        };

  final Map<String, String> _assets;

  @override
  Future<ByteData> load(String key) async {
    final s = _assets[key];
    if (s == null) throw FlutterError('Fixture bundle has no "$key".');
    final bytes = Uint8List.fromList(utf8.encode(s));
    return ByteData.view(bytes.buffer);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final s = _assets[key];
    if (s == null) throw FlutterError('Fixture bundle has no "$key".');
    return s;
  }
}
