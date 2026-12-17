import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_archive.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_contract.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_engine_contract.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_lesson_bank.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_package.dart';

import 'candidate_test_support.dart';

/// MI-CURR-04 Phases 2 and 6: the strict parser, positive and negative.
void main() {
  group('the pinned package parses completely', () {
    test('archive and payload hashes match the MI-CURR-03 record', () {
      expect(sha(candidateArchiveBytes()), candidateArchiveSha256);
      final files = candidateFiles();
      expect(files.keys.toList(), candidateArchiveEntries);
      expect(sha(files['lesson_bank.json']!), candidateBankSha256);
      expect(sha(files['contract.schema.json']!), candidateSchemaSha256);
      expect(files.keys.where((n) => n.contains('private')), isEmpty);
    });

    test('40 practice questions and 20 worked examples, 60 unique IDs', () {
      final bank = candidatePackage().bank;
      expect(bank.schemaVersion, 'mi_lesson_bank.candidate.v1');
      expect(bank.practice, hasLength(40));
      expect(bank.workedExamples, hasLength(20));
      expect(bank.lessons.map((l) => l.workedExamples.length), [9, 11]);
      final ids = bank.allItems.map((i) => i.id).toList();
      expect(ids.toSet(), hasLength(60));
      final idPattern = RegExp(
          r'^(algebra\.linear_equation|combinatorics\.subsets)\.seed\d+\.'
          r'(practice|worked_example)\.[a-z_]+\.attempt\d+$');
      expect(ids.every(idPattern.hasMatch), isTrue);
      for (final q in bank.practice) {
        expect(q.id, contains('.practice.'));
      }
      for (final w in bank.workedExamples) {
        expect(w.id, contains('.worked_example.'));
      }
    });

    test('IDs are stable: same order and values on every load', () {
      final a = loadCandidatePackage(candidateArchiveBytes());
      final b = loadCandidatePackage(candidateArchiveBytes());
      expect(a.bank.allItems.map((i) => i.id).toList(),
          b.bank.allItems.map((i) => i.id).toList());
      expect(a.bank.practice.first.id,
          'algebra.linear_equation.seed0.practice.inverse_integer.attempt0');
    });

    test('topic totals, claims and disclosed variants match validation', () {
      final pkg = candidatePackage();
      final byTopic = <String, int>{};
      for (final i in pkg.bank.allItems) {
        byTopic.update(i.topic, (n) => n + 1, ifAbsent: () => 1);
      }
      expect(byTopic,
          {'algebra.linear_equation': 29, 'combinatorics.subsets': 31});
      expect(pkg.intermediateClaimsVerified, 714);
      expect(pkg.duplicates.repeatedRecords, 28);
      expect(pkg.duplicates.groups, hasLength(16));
    });

    test('all 15 declared answer shapes occur and are each displayable', () {
      final items = candidatePackage().bank.allItems;
      expect({for (final i in items) i.answer.shape},
          CandidateAnswerShape.values.toSet());
      for (final i in items) {
        expect(i.answer.parts.map((p) => p.key).toSet(), i.answer.shape.keys);
        expect(i.answer.parts.every((p) => p.value.isNotEmpty), isTrue);
      }
      final listSmall = items.firstWhere((i) =>
          i.id == 'combinatorics.subsets.seed0.worked_example.list_small.attempt0');
      expect(listSmall.answer.parts.map((p) => p.value),
          ['6', '{1, 2}, {1, 3}, {1, 4}, {2, 3}, {2, 4}, {3, 4}']);
      final empty = items.firstWhere((i) =>
          i.id == 'combinatorics.subsets.seed42.practice.list_boundary.attempt0');
      expect(empty.answer.parts.last.value, '∅');
    });
  });

  group('verification and review status are preserved, never merged', () {
    test('every item is verified and every item is educator-pending', () {
      for (final i in candidatePackage().bank.allItems) {
        expect(i.mathVerification, MathVerificationStatus.verified);
        expect(i.educatorReview, EducatorReviewStatus.pending);
        expect(i.educatorApproved, isFalse, reason: i.id);
        expect(i.approvedForLearners, isFalse, reason: i.id);
      }
      final pkg = candidatePackage();
      expect(pkg.approvedForLearnerDistribution, isFalse);
      expect(pkg.educationalAcceptance, 'NO-GO');
      expect(pkg.publicRelease, 'NO-GO');
      for (final l in pkg.bank.lessons) {
        expect(l.educatorReview, EducatorReviewStatus.pending);
      }
    });

    test('there is no approved review value to parse into', () {
      expect(EducatorReviewStatus.values, [EducatorReviewStatus.pending]);
    });

    test('an educator approval in the bank is refused, not mapped', () {
      final q = bankJson();
      q['questions'][0]['educator_review'] = 'approved';
      expectRefused(
          () => parseCandidateLessonBank(encodeJson(q), candidateSchema()),
          'schema');
      final l = bankJson();
      l['lessons'][0]['educator_review'] = 'approved';
      expectRefused(
          () => parseCandidateLessonBank(encodeJson(l), candidateSchema()),
          'schema');
    });

    test('an unverified status is refused', () {
      final b = bankJson();
      b['questions'][0]['verified_item']['verification']['status'] =
          'unverified';
      expectRefused(
          () => parseCandidateLessonBank(encodeJson(b), candidateSchema()),
          'schema');
    });

    test('the engine contract refuses every v1 candidate', () {
      final engine = _AllShapesEngine();
      for (final i in candidatePackage().bank.allItems) {
        final refusals = candidateEngineRefusals(i, engine);
        expect(refusals, contains(CandidateEngineRefusal.educatorReviewPending));
        expect(refusals, contains(CandidateEngineRefusal.notApprovedForLearners));
        expect(refusals.contains(CandidateEngineRefusal.curriculumBindingMissing),
            !i.hasCurriculumBinding);
        expect(refusals,
            isNot(contains(CandidateEngineRefusal.answerShapeUnsupported)));
      }
    });
  });

  group('curriculum binding is exact and never inferred', () {
    test('40 practice questions carry the allowlisted objectives', () {
      final bank = candidatePackage().bank;
      expect(bank.practiceByObjective, {
        'MI.ENG.KS3.ALG.07': 20,
        'MI.ENG.KS3.PRB.03': 4,
        'MI.ENG.ALEVEL.D1': 16,
      });
      for (final q in bank.practice) {
        final b = q.binding!;
        expect(b.relation, 'proposed_partial_context');
        expect(b.formalCoverage, isFalse);
        expect((q.topic, b.level), candidateObjectiveAllowlist[b.objectiveId]);
      }
      expect(bank.practice.where((q) => q.binding!.isEnrichment), hasLength(16));
    });

    test('all 20 worked examples have no binding', () {
      for (final w in candidatePackage().bank.workedExamples) {
        expect(w.binding, isNull, reason: w.id);
        expect(w.hasCurriculumBinding, isFalse);
      }
    });

    test('an objective added to a worked example is refused', () {
      final b = bankJson();
      b['lessons'][0]['worked_examples'][0]['objective_id'] =
          'MI.ENG.KS3.ALG.07';
      expectRefused(
          () => parseCandidateLessonBank(encodeJson(b), candidateSchema()),
          'schema');
    });

    test('an unknown objective is refused', () {
      final b = bankJson();
      b['questions'][0]['objective_id'] = 'MI.ENG.KS3.ALG.99';
      expectRefused(
          () => parseCandidateLessonBank(encodeJson(b), candidateSchema()),
          'objective_binding');
    });

    test('a known objective on the wrong topic or level is refused', () {
      final b = bankJson();
      b['questions'][0]['objective_id'] = 'MI.ENG.KS3.PRB.03';
      expectRefused(
          () => parseCandidateLessonBank(encodeJson(b), candidateSchema()),
          'objective_binding');
      final l = bankJson();
      l['questions'][0]['level'] =
          'Beyond-GCSE enrichment; outside pilot formal coverage';
      expectRefused(
          () => parseCandidateLessonBank(encodeJson(l), candidateSchema()),
          'objective_binding');
    });

    test('a coverage or next-objective claim is refused', () {
      final b = bankJson();
      b['questions'][0]['formal_curriculum_coverage'] = true;
      expectRefused(
          () => parseCandidateLessonBank(encodeJson(b), candidateSchema()),
          'schema');
      final n = bankJson();
      n['questions'][0]['next_objective_id'] = 'MI.ENG.KS3.ALG.08';
      expectRefused(
          () => parseCandidateLessonBank(encodeJson(n), candidateSchema()),
          'schema');
    });
  });

  group('schema version and structure', () {
    void refusedBank(void Function(Map<String, dynamic> b) edit, String code) {
      final b = bankJson();
      edit(b);
      expectRefused(
          () => parseCandidateLessonBank(encodeJson(b), candidateSchema()), code);
    }

    test('the unmodified bank parses through the public parser', () {
      final bank = parseCandidateLessonBank(
          candidateFiles()['lesson_bank.json']!, candidateSchema());
      expect(bank.allItems, hasLength(60));
    });

    test('any other lesson schema version is refused', () {
      for (final v in [
        'mi_lesson_bank.candidate.v2',
        'mi_lesson_bank.candidate.v1 ',
        'MI_LESSON_BANK.CANDIDATE.V1',
        '',
      ]) {
        refusedBank((b) => b['schema_version'] = v, 'schema');
      }
      refusedBank((b) => b.remove('schema_version'), 'schema');
      refusedBank((b) => b['schema_version'] = 1, 'schema');
      refusedBank((b) => b['generator_version'] = '1.6', 'schema');
    });

    test('missing required fields are refused at every layer', () {
      refusedBank((b) => b.remove('questions'), 'schema');
      refusedBank((b) => b['questions'][0].remove('problem'), 'schema');
      refusedBank((b) => b['questions'][0].remove('objective_id'), 'schema');
      refusedBank((b) => b['lessons'][0].remove('educator_review'), 'schema');
      refusedBank(
          (b) => b['questions'][0]['verified_item'].remove('answer'), 'schema');
      refusedBank(
          (b) => b['questions'][0]['solution_steps'][0].remove('reason'),
          'schema');
    });

    test('unknown fields are refused at every layer', () {
      refusedBank((b) => b['extra'] = 1, 'schema');
      refusedBank((b) => b['questions'][0]['note'] = 'x', 'schema');
      refusedBank((b) => b['lessons'][1]['note'] = 'x', 'schema');
      refusedBank((b) => b['questions'][0]['verified_item']['note'] = 'x',
          'schema');
      refusedBank(
          (b) => b['questions'][0]['solution_steps'][0]['note'] = 'x', 'schema');
      refusedBank(
          (b) => b['questions'][0]['solution_steps'][0]['claims'][0]['note'] =
              'x',
          'schema');
      refusedBank((b) => b['questions'][0]['answer']['note'] = 'x', 'schema');
      refusedBank((b) => b['completion_contract']['note'] = 'x', 'schema');
    });

    test('wrong value types are refused, never coerced', () {
      refusedBank((b) => b['questions'][0]['difficulty'] = true, 'schema');
      refusedBank((b) => b['questions'][0]['difficulty'] = '1', 'schema');
      refusedBank((b) => b['questions'][0]['answer']['x'] = 7, 'schema');
      refusedBank((b) => b['questions'][0]['answer']['x'] = '7.0', 'schema');
      refusedBank((b) => b['questions'][0]['hints'] = 'a hint', 'schema');
      refusedBank((b) => b['questions'][0]['topic'] = 'geometry', 'schema');
    });

    test('an answer object matching no declared shape is refused', () {
      refusedBank(
          (b) => b['questions'][0]['answer'] = {'y': '7'}, 'schema');
      expectRefused(
          () => CandidateAnswer.fromJson(const {'x': '7', 'count': 1}),
          'unsupported_answer_shape');
    });
  });

  group('identity, integrity and counts', () {
    void refusedBank(void Function(Map<String, dynamic> b) edit, String code) {
      final b = bankJson();
      edit(b);
      expectRefused(
          () => parseCandidateLessonBank(encodeJson(b), candidateSchema()), code);
    }

    test('a duplicated practice question is refused', () {
      refusedBank((b) {
        final qs = b['questions'] as List;
        qs[1] = jsonDecode(jsonEncode(qs[0]));
      }, 'duplicate_id');
    });

    test('a duplicated worked example is refused', () {
      refusedBank((b) {
        final we = b['lessons'][1]['worked_examples'] as List;
        we[1] = jsonDecode(jsonEncode(we[0]));
      }, 'duplicate_id');
    });

    test('a practice ID reused as a worked example is refused', () {
      refusedBank((b) {
        final q = b['questions'][0];
        final w = b['lessons'][0]['worked_examples'][0];
        q['id'] = w['id'];
      }, 'duplicate_id');
    });

    test('missing or extra items are refused (frozen counts)', () {
      // The schema pins most array lengths; the parser re-checks the totals.
      void refusedCount(void Function(Map<String, dynamic> b) edit) {
        final b = bankJson();
        edit(b);
        expect(
            () => parseCandidateLessonBank(encodeJson(b), candidateSchema()),
            throwsA(isA<CandidateContractError>()
                .having((e) => e.code, 'code', isIn(['schema', 'metadata']))));
      }

      refusedCount((b) => (b['questions'] as List).removeLast());
      refusedCount(
          (b) => (b['lessons'][0]['worked_examples'] as List).removeLast());
      refusedCount((b) => (b['lessons'] as List).removeLast());
      refusedCount((b) => (b['questions'] as List)
          .add(jsonDecode(jsonEncode(b['questions'][0]))));
    });

    test('an ID that disagrees with its generation record is refused', () {
      refusedBank((b) {
        final q = b['questions'][0];
        q['verified_item']['generation']['seed'] = 3;
      }, 'stable_id');
    });

    test('display text that contradicts the verified item is refused', () {
      refusedBank(
          (b) => b['questions'][0]['problem'] = 'Solve 2x − 5 = 11.', 'metadata');
      refusedBank(
          (b) => b['questions'][0]['answer'] = {'x': '8'}, 'metadata');
    });

    test('changed verification evidence is refused', () {
      refusedBank(
          (b) => b['questions'][0]['mathematical_verification']
              ['intermediate_claims'] = 99,
          'mathematics');
    });

    test('an altered provenance identifier is refused', () {
      refusedBank(
          (b) => b['questions'][0]['provenance_id'] = 'a' * 64, 'disclosure');
    });

    test('host paths and private-source markers are refused', () {
      for (final leak in [
        'See C:\\Users\\someone\\book.pdf',
        'from /mnt/d/research_private/x',
        'chunk_id 42',
        'raw_chunk text',
      ]) {
        refusedBank((b) {
          b['questions'][0]['hints'][0] = leak;
          b['questions'][0]['verified_item']['hints'][0] = leak;
        }, 'disclosure');
      }
    });

    test('noncontiguous steps and disordered hint stages are refused', () {
      refusedBank((b) {
        for (final o in [b['questions'][0], b['questions'][0]['verified_item']]) {
          o['solution_steps'][1]['number'] = 5;
        }
      }, 'metadata');
      refusedBank((b) {
        final ev = b['questions'][0]['verified_item']['hint_evidence'] as List;
        ev[0]['stage'] = 'check';
      }, 'metadata');
    });

    test('a repeated problem statement is refused', () {
      refusedBank((b) {
        final w = b['lessons'][0]['worked_examples'];
        w[1]['problem'] = w[0]['problem'];
      }, 'duplicate_content');
    });
  });

  group('strict JSON: malformed and truncated input', () {
    Uint8List bytes(String s) => Uint8List.fromList(utf8.encode(s));

    test('the real bank truncated anywhere is refused', () {
      final raw = candidateFiles()['lesson_bank.json']!;
      for (final cut in [1, 100, raw.length ~/ 2, raw.length - 2]) {
        expectRefused(
            () => parseCandidateLessonBank(
                Uint8List.sublistView(raw, 0, cut), candidateSchema()),
            'parse');
      }
    });

    test('syntax errors, trailing data and empty input', () {
      expectRefused(() => decodeStrictJson(bytes('{"a": 1,}')), 'parse');
      expectRefused(() => decodeStrictJson(bytes('{"a": 1} x')), 'parse');
      expectRefused(() => decodeStrictJson(bytes('{"a": 1}{}')), 'parse');
      expectRefused(() => decodeStrictJson(bytes("{'a': 1}")), 'parse');
      expectRefused(() => decodeStrictJson(Uint8List(0)), 'resource_limit');
    });

    test('duplicate object keys are refused', () {
      expectRefused(
          () => decodeStrictJson(bytes('{"a": 1, "a": 1}')), 'parse');
    });

    test('non-integer, non-finite and leading-zero numbers are refused', () {
      for (final n in ['1.0', '1e3', '-0.5', 'NaN', 'Infinity', '01']) {
        expectRefused(() => decodeStrictJson(bytes('[$n]')), 'parse');
      }
      expect(decodeStrictJson(bytes('[-3, 0, 12]')), [-3, 0, 12]);
      expectRefused(() => decodeStrictJson(bytes('[${'9' * 30}]')),
          'resource_limit');
    });

    test('BOM, invalid UTF-8 and unpaired surrogates are refused', () {
      expectRefused(
          () => decodeStrictJson(Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode('{}')])),
          'parse');
      expectRefused(
          () => decodeStrictJson(Uint8List.fromList([0x22, 0xC3, 0x28, 0x22])),
          'parse');
      expectRefused(() => decodeStrictJson(bytes(r'["\ud800"]')), 'parse');
      expectRefused(() => decodeStrictJson(bytes(r'["\udc00x"]')), 'parse');
      expect(decodeStrictJson(bytes(r'["\ud83d\ude00"]')), ['😀']);
      expectRefused(
          () => decodeStrictJson(bytes('["a\u0001"]')), 'parse');
    });

    test('excessive nesting is refused', () {
      expectRefused(
          () => decodeStrictJson(bytes('${'[' * 70}${']' * 70}')),
          'resource_limit');
    });
  });

  group('schema definition', () {
    test('unsupported constructs and open objects are refused', () {
      expectRefused(
          () => CandidateSchema({'type': 'string', 'format': 'email'}),
          'schema_definition');
      expectRefused(
          () => CandidateSchema(
              {'type': 'object', 'properties': {}, 'required': []}),
          'schema_definition');
      expectRefused(
          () => CandidateSchema({r'$ref': 'https://example.com/s.json'})
              .validate(1),
          'schema_definition');
    });
  });

  group('archive and package layers', () {
    CandidatePackage loadUnpinned(Uint8List zip) => loadCandidatePackage(zip,
        expectedArchiveSha256: sha(zip));

    test('one changed byte breaks the archive pin', () {
      final zip = Uint8List.fromList(candidateArchiveBytes());
      zip[60000] ^= 0x01;
      expectRefused(() => loadCandidatePackage(zip), 'archive_pin');
    });

    test('a faithful re-zip of the same files is accepted (inner layers)', () {
      final pkg = loadUnpinned(writeStoredZip(packageEntries()));
      expect(pkg.bank.allItems, hasLength(60));
    });

    test('unsafe or unsupported ZIP forms are refused', () {
      final entries = packageEntries();
      expectRefused(
          () => readStoredZip(writeStoredZip(entries, method: 8)), 'archive');
      expectRefused(
          () => readStoredZip(writeStoredZip(entries, flags: 1)), 'archive');
      expectRefused(
          () => readStoredZip(writeStoredZip([...entries, entries.first])),
          'archive');
      expectRefused(
          () => readStoredZip(writeStoredZip([('../evil.txt', [1])])),
          'archive');
      expectRefused(
          () => readStoredZip(writeStoredZip([('private/x.json', [1])])),
          'archive');
      final zip = writeStoredZip(entries);
      expectRefused(
          () => readStoredZip(Uint8List.sublistView(zip, 0, zip.length - 30)),
          'archive');
      final withComment = Uint8List.fromList([...zip, 0x41]);
      expectRefused(() => readStoredZip(withComment), 'archive');
      final badCrc = Uint8List.fromList(zip);
      badCrc[60] ^= 0xFF; // inside DEVELOPMENT_ONLY.txt data (header 30 + name 20)
      expectRefused(() => readStoredZip(badCrc), 'archive');
    });

    test('an extra, missing or reordered entry is refused', () {
      final e = packageEntries();
      expectRefused(
          () => loadUnpinned(writeStoredZip([...e, ('chunks.json', [1])])),
          'inventory');
      expectRefused(
          () => loadUnpinned(writeStoredZip(e.sublist(0, 4))), 'inventory');
      expectRefused(
          () => loadUnpinned(writeStoredZip(e.reversed.toList())), 'inventory');
    });

    test('a manifest claiming approval is refused', () {
      final m = jsonDecode(utf8.decode(candidateFiles()['package_manifest.json']!))
          as Map<String, dynamic>;
      m['approved_for_learner_distribution'] = true;
      expectRefused(
          () => loadUnpinned(writeStoredZip(packageEntries(
              replace: {'package_manifest.json': encodeJson(m)}))),
          'package_status');
    });

    test('manifest schema version and unknown fields are refused', () {
      final v = jsonDecode(utf8.decode(candidateFiles()['package_manifest.json']!))
          as Map<String, dynamic>;
      v['schema_version'] = 'mi_lesson_bank.dev_package.v2';
      expectRefused(
          () => loadUnpinned(writeStoredZip(
              packageEntries(replace: {'package_manifest.json': encodeJson(v)}))),
          'schema_version');
      final u = jsonDecode(utf8.decode(candidateFiles()['package_manifest.json']!))
          as Map<String, dynamic>;
      u['signed_by'] = 'someone';
      expectRefused(
          () => loadUnpinned(writeStoredZip(
              packageEntries(replace: {'package_manifest.json': encodeJson(u)}))),
          'schema');
    });

    test('a payload that disagrees with the manifest is refused', () {
      final changed = utf8.encode('changed notice');
      expectRefused(
          () => loadUnpinned(writeStoredZip(packageEntries(
              replace: {'DEVELOPMENT_ONLY.txt': changed},
              rehashManifest: false))),
          'payload_integrity');
    });

    test('changed content with re-computed internal hashes is refused', () {
      // Internal checksums are not signatures: the pinned bank hash is.
      final b = bankJson();
      b['questions'][0]['hints'][0] = 'A different hint.';
      b['questions'][0]['verified_item']['hints'][0] = 'A different hint.';
      expectRefused(
          () => loadUnpinned(writeStoredZip(packageEntries(
              replace: {'lesson_bank.json': encodeJson(b)}))),
          'content_identity');
    });

    test('a validation report that disagrees with the bank is refused', () {
      final v = jsonDecode(utf8.decode(candidateFiles()['validation.json']!))
          as Map<String, dynamic>;
      v['intermediate_item_claims_verified'] = 715;
      expectRefused(
          () => loadUnpinned(writeStoredZip(
              packageEntries(replace: {'validation.json': encodeJson(v)}))),
          'package_status');
      final w = jsonDecode(utf8.decode(candidateFiles()['validation.json']!))
          as Map<String, dynamic>;
      w['worked_example_curriculum_bindings'] = 'present';
      expectRefused(
          () => loadUnpinned(writeStoredZip(
              packageEntries(replace: {'validation.json': encodeJson(w)}))),
          'package_status');
    });
  });
}

class _AllShapesEngine implements CandidateEngineAdapter {
  @override
  Set<CandidateAnswerShape> get supportedAnswerShapes =>
      CandidateAnswerShape.values.toSet();
}
