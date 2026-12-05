import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_capabilities.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';

import 'support/gcse_c1a_fixture.dart';

/// GCSE-C1A: the teaching-only GCSE Counting lesson foundation.
///
/// Pins the proposed contract in
/// `docs/learning_architecture/gcse_c1a/` against the blueprint it came
/// from and against the app's real lesson policy: the lesson is not
/// shipped and is disabled everywhere, has no Practice, questions or
/// evidence policy, fails closed when its capability declaration asks for
/// anything this build cannot do, invents no curriculum mapping, and leaves
/// the Ratio, Algebra and Coordinates lessons exactly as they were.
const _blueprintSha256 =
    '2ec274fc124217763e9281152c1b5b6e643e73f816f606c942cc74323e9516dd';
const _labCommit = '92c697a575947572f5c11f732efb3da306ef81de';

/// The five shared-tier objectives, registry IDs and prerequisites, copied
/// from blueprint section 2 (lab commit [_labCommit]).
const _blueprintObjectives = [
  (
    'gcse_counting.systematic_listing',
    ['MI.ENG.GCSE.N5'],
    ['MI.ENG.KS2.Y6.ALG.05', 'MI.ENG.KS3.PRB.03'],
  ),
  ('gcse_counting.lists_and_tables', ['MI.ENG.GCSE.P6'], ['MI.ENG.KS3.PRB.03']),
  (
    'gcse_counting.tree_diagrams',
    ['MI.ENG.GCSE.P6', 'MI.ENG.GCSE.P8'],
    ['gcse_counting.systematic_listing'],
  ),
  (
    'gcse_counting.sample_spaces',
    ['MI.ENG.GCSE.P7'],
    ['MI.ENG.KS3.PRB.04', 'gcse_counting.lists_and_tables'],
  ),
  (
    'gcse_counting.counting_probability',
    ['MI.ENG.GCSE.P7', 'MI.ENG.GCSE.P8'],
    ['gcse_counting.sample_spaces', 'MI.ENG.GCSE.P4'],
  ),
];

/// Content hashes of the shipped lessons at 5f21fa2 (GCSE-F1K report).
const _historicalHashes = {
  'lc1_ks3_ratio_foundations':
      'e9c87a2bdbd9d10a484c03b33c89b87ee1e4ae8960bc5ee2eac5a4cd63fd16e8',
  'lc3_ks3_linear_equations':
      'c0fe3373ec6bab2b14b6cdc8c79f645540e9f6ccbdc563b1014fd154a1e49f6b',
  'lc4_ks3_coordinates_translation':
      'b34334030f090ee0363c48d547a139fe100db501b2a0f147aeca9e3b1982195e',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final c = contract();
  final id = proposedLessonId();
  final objectives = (c['objectives'] as List).cast<Map<String, dynamic>>();

  group('contract: provenance and scope', () {
    test('records the read-only blueprint export it was built from', () {
      final b = (c['provenance'] as Map)['blueprint'] as Map;
      expect(b['sha256'], _blueprintSha256);
      expect(b['commit'], _labCommit);
      expect(b['path'], 'docs/curriculum/GCSE_C0_COUNTING_LESSON_BLUEPRINT.md');
      expect(b['blueprintStatus'], contains('NOT EDUCATIONALLY APPROVED'));
      expect(b['educatorChecklist'], startsWith('BLANK'));
      expect(c['status'], 'proposed_not_educationally_approved');
      expect(c['shipped'], isFalse);
    });

    test('teaching-only shell: Learn → Worked examples → Finish', () {
      final lesson = c['lesson'] as Map;
      expect(lesson['classification'], 'teaching_only');
      expect(lesson['flow'], ['learn', 'worked_examples', 'finish']);
      expect(lesson['flow'], isNot(contains('practice')));
      expect(lesson['reviewStatus'], 'pending_educational_review');
      expect(lesson['topicId'], 'statistics_probability');
      expect(lesson['stage'], 'KS4');
    });

    test('exactly the five shared-tier blueprint objectives, in order', () {
      expect(objectives, hasLength(5));
      for (var i = 0; i < 5; i++) {
        final (oid, registry, prereqs) = _blueprintObjectives[i];
        final o = objectives[i];
        expect(o['order'], i + 1);
        expect(o['lessonObjectiveId'], oid);
        expect(o['registryIds'], registry, reason: oid);
        expect(o['prerequisites'], prereqs, reason: oid);
        expect(o['tier'], 'FOUNDATION_AND_HIGHER', reason: oid);
      }
    });

    test('every in-lesson prerequisite is taught earlier (acyclic order)', () {
      final taught = <String>{};
      for (final o in objectives) {
        for (final p in (o['prerequisites'] as List).cast<String>()) {
          if (p.startsWith('gcse_counting.')) {
            expect(taught, contains(p), reason: '${o['lessonObjectiveId']}');
          }
        }
        taught.add(o['lessonObjectiveId'] as String);
      }
    });

    test('Higher-only and beyond-GCSE objectives are excluded', () {
      final excluded = [
        for (final e in c['excludedObjectives'] as List)
          (e as Map)['lessonObjectiveId'],
      ];
      expect(excluded, {
        'gcse_counting.product_rule',
        'gcse_counting.conditional_probability',
        'gcse_counting.arrangements_selections',
      });
      final included = {for (final o in objectives) o['lessonObjectiveId']};
      expect(included.intersection(excluded.toSet()), isEmpty);
    });

    test('slots cover each objective once; no content is authored', () {
      for (final kind in ['sections', 'workedExamples']) {
        final slots = (c[kind] as List).cast<Map<String, dynamic>>();
        expect(slots, hasLength(5), reason: kind);
        for (var i = 0; i < 5; i++) {
          expect(slots[i]['objectiveIds'], [objectives[i]['lessonObjectiveId']],
              reason: '$kind ${slots[i]['slotId']}');
          expect(slots[i]['contentStatus'], 'not_authored');
          for (final key in const [
            'heading',
            'paragraphs',
            'keyPoint',
            'problem',
            'steps',
            'answer',
            'explanation',
          ]) {
            expect(slots[i].containsKey(key), isFalse,
                reason: '$kind ${slots[i]['slotId']} must not hold $key');
          }
        }
      }
    });

    test('no Practice, questions, answer formats or evidence policy', () {
      final a = c['assessment'] as Map;
      expect(a['practice'], isNull);
      expect(a['assessmentPack'], isNull);
      expect(a['questionCount'], 0);
      expect(a['answerFormats'], isEmpty);
      expect(a['evidencePolicy'], isNull);
      expect(proposedDeclaration(), {
        'inputContractVersion': 2,
        'answerFormats': <String>[],
        'evidencePolicyVersion': 1,
      });
      expect((c['renderingContracts'] as Map)['newAnswerFormats'], 'none');
    });

    test('disabled in every environment until educational approval', () {
      final av = c['availability'] as Map;
      for (final env in LessonBuildEnvironment.values) {
        expect((av[env.name] as Map)['enabled'], isFalse, reason: env.name);
      }
      expect(av['enablementPrerequisites'],
          contains(startsWith('educator decisions E-1, E-6 and E-8')));
    });
  });

  group('no curriculum mapping is invented', () {
    test('every objective mapping stays proposed and unapproved', () {
      for (final o in objectives) {
        expect(o['mappingStatus'], 'proposed_unapproved');
      }
      final m = c['curriculumMapping'] as Map;
      expect(m['status'], 'proposed_unapproved');
      expect(m['idAuthority'], isNot(Lesson.appInternalIdAuthority));
      expect(m['appBinderAcceptsAuthority'], isFalse);
    });

    test('no shipped lesson asset carries a GCSE counting ID or MI ID', () {
      for (final f
          in Directory('assets/lessons').listSync().whereType<File>()) {
        final text = f.readAsStringSync();
        expect(text, isNot(contains('gcse_counting')), reason: f.path);
        expect(text, isNot(contains('MI.ENG.')), reason: f.path);
        expect(text, isNot(contains(id)), reason: f.path);
      }
    });

    test('approvals stay empty', () {
      expect(readJson('assets/lessons/approvals.json')['records'], isEmpty);
    });
  });

  group('shipped state: the lesson is not shipped and not enabled', () {
    test('not in the lesson index, availability config or pubspec', () {
      final index = readJson(indexAsset);
      expect([for (final r in index['lessons'] as List) (r as Map)['lessonId']],
          isNot(contains(id)));
      final envs = readJson(configAsset)['environments'] as Map;
      for (final env in LessonBuildEnvironment.values) {
        expect((envs[env.name] as Map)['enabledLessons'], isNot(contains(id)),
            reason: env.name);
      }
      expect((envs['production'] as Map)['enabledLessons'], isEmpty);
      expect(
          File('pubspec.yaml').readAsStringSync(), isNot(contains('gcse_c1a')));
    });

    for (final env in LessonBuildEnvironment.values) {
      test('${env.name}: the real configuration denies it', () async {
        final (_, service) = fixtureServices(environment: env);
        expect((await service.decisionFor(id)).reason,
            LessonAvailabilityReason.notEnabled);
        expect(
            await service.availableLessonsFor(
                topicId: 'statistics_probability', stage: 'KS4'),
            isEmpty);
      });

      test('${env.name}: still denied if assets were added to the index',
          () async {
        final (_, service) = fixtureServices(
            environment: env, overrides: {indexAsset: indexWithFixture()});
        expect((await service.decisionFor(id)).reason,
            LessonAvailabilityReason.notEnabled);
      });
    }

    test('production: listing it without an approval record denies it',
        () async {
      final (_, service) = fixtureServices(
        environment: LessonBuildEnvironment.production,
        overrides: {
          indexAsset: indexWithFixture(),
          configAsset: configEnabling(LessonBuildEnvironment.production),
        },
      );
      expect((await service.decisionFor(id)).reason,
          LessonAvailabilityReason.approvalMissing);
    });
  });

  group('capabilities: supported as declared, fail closed otherwise', () {
    test('the proposed declaration is supported by this build', () {
      expect(
          checkLessonCapabilities(
              declaration: proposedDeclaration(), packStructure: null),
          isNull);
    });

    Map<String, dynamic> variant(String key, Object value) =>
        {...proposedDeclaration(), key: value};

    for (final (label, declaration, problem) in [
      (
        'a GCSE fraction answer format',
        variant('answerFormats', ['fraction']),
        LessonCapabilityProblem.unsupported,
      ),
      (
        'a GCSE unordered-list answer format',
        variant('answerFormats', ['unordered_list']),
        LessonCapabilityProblem.unsupported,
      ),
      (
        'evidence policy v4',
        variant('evidencePolicyVersion', 4),
        LessonCapabilityProblem.unsupported,
      ),
      (
        'a future input contract',
        variant('inputContractVersion',
            LessonBuildCapabilities.current.inputContractVersion + 1),
        LessonCapabilityProblem.unsupported,
      ),
      (
        'evidence policy 3 with no assessment pack',
        variant('evidencePolicyVersion', 3),
        LessonCapabilityProblem.mismatch,
      ),
      (
        'an unknown field',
        variant('minimumAppVersion', '1.0.0'),
        LessonCapabilityProblem.declarationInvalid,
      ),
    ]) {
      test('$label → ${problem.name}', () {
        expect(
            checkLessonCapabilities(
                declaration: declaration, packStructure: null),
            problem);
      });
    }

    test('policy 4, fraction and unordered_list are not in this build', () {
      final build = LessonBuildCapabilities.current;
      expect(build.evidencePolicyVersions, isNot(contains(4)));
      expect(build.answerFormats, isNot(contains('fraction')));
      expect(build.answerFormats, isNot(contains('unordered_list')));
    });

    test('an unsupported declaration is denied even when enabled', () async {
      final (_, service) = fixtureServices(
        environment: LessonBuildEnvironment.development,
        overrides: {
          indexAsset: indexWithFixture(
              declaration: variant('answerFormats', ['fraction'])),
          configAsset: configEnabling(LessonBuildEnvironment.development),
        },
      );
      expect((await service.decisionFor(id)).reason,
          LessonAvailabilityReason.capabilityUnsupported);
    });

    test('a missing declaration is denied even when enabled', () async {
      final (_, service) = fixtureServices(
        environment: LessonBuildEnvironment.development,
        overrides: {
          indexAsset: indexWithFixture(omitDeclaration: true),
          configAsset: configEnabling(LessonBuildEnvironment.development),
        },
      );
      expect((await service.decisionFor(id)).reason,
          LessonAvailabilityReason.capabilityDeclarationMissing);
    });

    test(
        'G-4 (recorded, not fixed): CG-1 accepts unused formats on a '
        'lesson without a pack', () {
      expect(
          checkLessonCapabilities(
              declaration: variant('answerFormats', ['integer']),
              packStructure: null),
          isNull,
          reason: 'if CG-1 is tightened, update this test and gap G-4');
    });
  });

  group('the proposed shell binds as a question-free lesson', () {
    test('fixture in the proposed shape has no questions', () {
      final lesson = Lesson.bind(fixtureStructure(), fixtureText());
      expect(lesson.hasQuestions, isFalse);
      expect(lesson.practice, isNull);
      expect(lesson.assessment, isNull);
      expect(lesson.practiceSessions, isEmpty);
      expect([for (final o in lesson.objectives) o.id],
          [for (final o in objectives) o['lessonObjectiveId']]);
      for (final o in lesson.objectives) {
        expect(lesson.objectiveHasPractice(o.id), isFalse);
      }
      expect(lesson.sections, hasLength(5));
      expect(lesson.workedExamples, hasLength(5));
    });

    test('its approval scope would be Learn and Worked examples only', () {
      final identity = LessonContentIdentity.fromAssets(
        lessonId: id,
        lessonStructure: fixtureStructure(),
        lessonText: fixtureText(),
        textLocales: {'en-GB'},
      );
      expect(identity.requiredScopes,
          {lessonScopeLearn, lessonScopeWorkedExamples});
      expect(identity.packId, isNull);
    });
  });

  group('historical lessons are unchanged and functional', () {
    final (catalog, development) =
        fixtureServices(environment: LessonBuildEnvironment.development);
    final (_, production) =
        fixtureServices(environment: LessonBuildEnvironment.production);

    for (final MapEntry(key: lessonId, value: hash)
        in _historicalHashes.entries) {
      test('$lessonId: same content hash, binds, open for review only',
          () async {
        expect((await development.identityFor(lessonId))!.contentHash, hash);
        expect((await development.decisionFor(lessonId)).reason,
            LessonAvailabilityReason.enabledForReviewTesting);
        expect((await production.decisionFor(lessonId)).reason,
            LessonAvailabilityReason.notEnabled);
        final lesson = await catalog.load(lessonId, const Locale('en', 'GB'));
        expect(lesson.lessonId, lessonId);
      });
    }

    test('lesson index and availability config bytes unchanged', () {
      // SHA-256 of the files at 5f21fa2, line endings normalised to LF so
      // the check holds on any checkout; C1A must not touch either.
      String sha(String p) => sha256
          .convert(
              utf8.encode(File(p).readAsStringSync().replaceAll('\r\n', '\n')))
          .toString();
      expect(jsonDecode(File(indexAsset).readAsStringSync()), isA<Map>());
      expect(sha(indexAsset), _indexSha256);
      expect(sha(configAsset), _configSha256);
    });
  });
}

const _indexSha256 =
    'ac8189c8e993b89dbb5cde600b432d6065b196979fac23e3bed5fc1e23fef616';
const _configSha256 =
    '07524631a1ef8d035cc9e712a11598e2ddfe0c1472568f9122a6dea4c438c282';
