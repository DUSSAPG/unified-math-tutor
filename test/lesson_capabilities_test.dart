import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
import 'package:unified_math_tutor/models/lesson/lesson_capabilities.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';

/// GCSE-F1A (CG-1): fail-closed lesson availability on capability
/// declarations, plus the CG-2 record-compatibility predicate.
///
/// Nothing here adds GCSE content: "fraction" appears only as an example of
/// an answer format this build does NOT support.
const _lessonId = 'lc1_ks3_ratio_foundations';
const _index = 'assets/lessons/index.json';
const _pack = 'assets/lessons/lc2_ks3_ratio_assessment.json';

class _DiskBundle extends AssetBundle {
  _DiskBundle([this.overrides = const {}]);

  final Map<String, String?> overrides;

  String _read(String key) {
    if (overrides.containsKey(key)) {
      final v = overrides[key];
      if (v == null) throw FlutterError('Unable to load asset: $key');
      return v;
    }
    return File(key).readAsStringSync();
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

/// The committed index with the Ratio row's `capabilities` replaced
/// ([remove] drops it).
String _indexWith(Object? capabilities, {bool remove = false}) {
  final index = _readJson(_index);
  final row = (index['lessons'] as List)
      .cast<Map<String, dynamic>>()
      .singleWhere((r) => r['lessonId'] == _lessonId);
  if (remove) {
    row.remove('capabilities');
  } else {
    row['capabilities'] = capabilities;
  }
  return jsonEncode(index);
}

/// The committed pack with its first item's format replaced.
String _packWithFirstFormat(String format) {
  final pack = _readJson(_pack);
  ((pack['items'] as List).first as Map<String, dynamic>)['format'] = format;
  return jsonEncode(pack);
}

const _good = {
  'inputContractVersion': 2,
  'answerFormats': ['integer', 'mcq', 'ratio'],
  'evidencePolicyVersion': 3,
};

LessonAvailabilityService _service(
  LessonBuildEnvironment env, [
  Map<String, String?> overrides = const {},
]) {
  final bundle = _DiskBundle(overrides);
  return LessonAvailabilityService(
    bundle: bundle,
    environment: env,
    catalog: LessonCatalogService(bundle: bundle),
  );
}

Future<LessonAvailabilityReason> _reason(
  Map<String, String?> overrides, {
  LessonBuildEnvironment env = LessonBuildEnvironment.development,
}) async =>
    (await _service(env, overrides).decisionFor(_lessonId)).reason;

void main() {
  group('build capabilities', () {
    test('are derived from the code', () {
      final c = LessonBuildCapabilities.current;
      expect(c.inputContractVersion, lessonInputContractVersion);
      expect(c.answerFormats, {
        for (final f in LessonAnswerFormat.values) f.wireValue,
      });
      // LC-3.1 adds signed_integer (F1C integration).
      expect(c.answerFormats, {'mcq', 'integer', 'ratio', 'signed_integer'});
      expect(c.evidencePolicyVersions, {1, 2, 3});
      expect(c.evidencePolicyVersions, isNot(contains(4)));
    });

    test('the Python release gate mirrors them exactly', () {
      final py = File('scripts/lesson_release_gate.py').readAsStringSync();
      final contract = RegExp(r'^SUPPORTED_INPUT_CONTRACT = (\d+)$',
              multiLine: true)
          .firstMatch(py);
      final formats = RegExp(r'^SUPPORTED_ANSWER_FORMATS = \{([^}]*)\}$',
              multiLine: true)
          .firstMatch(py);
      final policies = RegExp(r'^SUPPORTED_EVIDENCE_POLICIES = \{([^}]*)\}$',
              multiLine: true)
          .firstMatch(py);
      final keys =
          RegExp(r'^CAPABILITY_KEYS = \{([^}]*)\}$', multiLine: true)
              .firstMatch(py);
      expect([contract, formats, policies, keys], everyElement(isNotNull));
      Set<String> strings(String s) =>
          RegExp(r'"([^"]+)"').allMatches(s).map((m) => m[1]!).toSet();
      final c = LessonBuildCapabilities.current;
      expect(int.parse(contract![1]!), c.inputContractVersion);
      expect(strings(formats![1]!), c.answerFormats);
      expect(
        policies![1]!.split(',').map((s) => int.parse(s.trim())).toSet(),
        c.evidencePolicyVersions,
      );
      expect(strings(keys![1]!), lessonCapabilityKeys);
    });
  });

  group('checkLessonCapabilities', () {
    final pack = _readJson(_pack);
    LessonCapabilityProblem? check(Object? d, [Map<String, dynamic>? p]) =>
        checkLessonCapabilities(declaration: d, packStructure: p);

    test('the committed Ratio declaration is accepted', () {
      final row = (_readJson(_index)['lessons'] as List)
          .cast<Map<String, dynamic>>()
          .singleWhere((r) => r['lessonId'] == _lessonId);
      expect(check(row['capabilities'], pack), isNull);
    });

    test('a missing declaration fails closed', () {
      expect(check(null, pack), LessonCapabilityProblem.declarationMissing);
      expect(check(null), LessonCapabilityProblem.declarationMissing);
    });

    test('malformed declarations fail closed', () {
      final cases = <String, Object?>{
        'not an object': 'all',
        'a list': [_good],
        'unknown key': {..._good, 'gradingPolicy': 1},
        'string contract': {..._good, 'inputContractVersion': '2'},
        'zero contract': {..._good, 'inputContractVersion': 0},
        'missing contract': {
          'answerFormats': _good['answerFormats'],
          'evidencePolicyVersion': 3,
        },
        'formats not a list': {..._good, 'answerFormats': 'mcq'},
        'missing formats': {
          'inputContractVersion': 2,
          'evidencePolicyVersion': 3,
        },
        'empty format': {
          ..._good,
          'answerFormats': ['integer', 'mcq', 'ratio', ''],
        },
        'non-string format': {
          ..._good,
          'answerFormats': ['integer', 'mcq', 'ratio', 7],
        },
        'duplicate format': {
          ..._good,
          'answerFormats': ['integer', 'mcq', 'ratio', 'mcq'],
        },
        'string policy': {..._good, 'evidencePolicyVersion': '3'},
        'pack without policy': {
          'inputContractVersion': 2,
          'answerFormats': ['integer', 'mcq', 'ratio'],
        },
      };
      for (final e in cases.entries) {
        expect(check(e.value, pack), LessonCapabilityProblem.declarationInvalid,
            reason: e.key);
      }
    });

    test('needs this build cannot meet are unsupported', () {
      final cases = <String, Object?>{
        'fraction format': {
          ..._good,
          'answerFormats': ['integer', 'mcq', 'ratio', 'fraction'],
        },
        'unordered list format': {
          ..._good,
          'answerFormats': ['integer', 'mcq', 'ratio', 'unordered_list'],
        },
        'newer input contract': {..._good, 'inputContractVersion': 3},
        'evidence policy 4': {..._good, 'evidencePolicyVersion': 4},
        'evidence policy 0': {..._good, 'evidencePolicyVersion': 0},
      };
      for (final e in cases.entries) {
        expect(check(e.value, pack), LessonCapabilityProblem.unsupported,
            reason: e.key);
      }
    });

    test('a declaration that misdescribes the content is a mismatch', () {
      expect(
        check({
          ..._good,
          'answerFormats': ['integer', 'mcq'],
        }, pack),
        LessonCapabilityProblem.mismatch,
      );
      expect(check({..._good, 'evidencePolicyVersion': 2}, pack),
          LessonCapabilityProblem.mismatch);
      final fractionPack =
          jsonDecode(_packWithFirstFormat('fraction')) as Map<String, dynamic>;
      expect(check(_good, fractionPack), LessonCapabilityProblem.mismatch);
      final noFormat = _readJson(_pack);
      ((noFormat['items'] as List).first as Map).remove('format');
      expect(check(_good, noFormat), LessonCapabilityProblem.mismatch);
      final noItems = _readJson(_pack)..remove('items');
      expect(check(_good, noItems), LessonCapabilityProblem.mismatch);
      final noPolicy = _readJson(_pack)..remove('evidencePolicy');
      expect(check(_good, noPolicy), LessonCapabilityProblem.mismatch);
    });

    test('a teaching-only lesson (no pack) declares no policy or policy 1', () {
      const teaching = {'inputContractVersion': 2, 'answerFormats': <String>[]};
      expect(check(teaching), isNull);
      expect(check({...teaching, 'evidencePolicyVersion': 1}), isNull);
      expect(check({...teaching, 'evidencePolicyVersion': 3}),
          LessonCapabilityProblem.mismatch);
    });

    test('the check honours an explicit build', () {
      const older = LessonBuildCapabilities(
        inputContractVersion: 1,
        answerFormats: {'mcq', 'integer'},
        evidencePolicyVersions: {1, 2},
      );
      expect(
        checkLessonCapabilities(
            declaration: _good, packStructure: pack, build: older),
        LessonCapabilityProblem.unsupported,
      );
    });
  });

  group('CG-1 availability decisions', () {
    test('the committed Ratio lesson stays available for review testing',
        () async {
      expect(await _reason(const {}),
          LessonAvailabilityReason.enabledForReviewTesting);
      expect(await _reason(const {}, env: LessonBuildEnvironment.uat),
          LessonAvailabilityReason.enabledForReviewTesting);
      expect(await _service(LessonBuildEnvironment.development)
          .capabilityProblemFor(_lessonId), isNull);
    });

    test('production behaviour is unchanged (no approval, not enabled)',
        () async {
      expect(await _reason(const {}, env: LessonBuildEnvironment.production),
          LessonAvailabilityReason.notEnabled);
    });

    test('a missing declaration denies the lesson', () async {
      expect(await _reason({_index: _indexWith(null, remove: true)}),
          LessonAvailabilityReason.capabilityDeclarationMissing);
      expect(await _reason({_index: _indexWith(null)}),
          LessonAvailabilityReason.capabilityDeclarationMissing);
    });

    test('a malformed declaration denies the lesson', () async {
      for (final bad in <Object>[
        'all',
        {..._good, 'extra': true},
        {..._good, 'inputContractVersion': '2'},
        {
          ..._good,
          'answerFormats': ['mcq', 'mcq', 'integer', 'ratio'],
        },
      ]) {
        expect(await _reason({_index: _indexWith(bad)}),
            LessonAvailabilityReason.capabilityDeclarationInvalid,
            reason: '$bad');
      }
    });

    test('an unsupported answer format denies the lesson', () async {
      final fractionDecl = {
        ..._good,
        'answerFormats': ['integer', 'mcq', 'ratio', 'fraction'],
      };
      expect(
        await _reason({
          _index: _indexWith(fractionDecl),
          _pack: _packWithFirstFormat('fraction'),
        }),
        LessonAvailabilityReason.capabilityUnsupported,
      );
      expect(
        await _reason(
            {_index: _indexWith({..._good, 'inputContractVersion': 3})}),
        LessonAvailabilityReason.capabilityUnsupported,
      );
      expect(
        await _reason(
            {_index: _indexWith({..._good, 'evidencePolicyVersion': 4})}),
        LessonAvailabilityReason.capabilityUnsupported,
      );
    });

    test('content using an undeclared format denies the lesson', () async {
      expect(await _reason({_pack: _packWithFirstFormat('fraction')}),
          LessonAvailabilityReason.capabilityMismatch);
      expect(
        await _reason({
          _index: _indexWith({
            ..._good,
            'answerFormats': ['integer', 'mcq'],
          }),
        }),
        LessonAvailabilityReason.capabilityMismatch,
      );
    });

    test('unsupported content is hidden from the Topic Hub list', () async {
      final ok = await _service(LessonBuildEnvironment.development)
          .availableLessonsFor(topicId: 'ratio_proportion', stage: 'KS3');
      expect(ok.map((e) => e.lessonId), [_lessonId]);
      final denied = await _service(LessonBuildEnvironment.development, {
        _pack: _packWithFirstFormat('fraction'),
      }).availableLessonsFor(topicId: 'ratio_proportion', stage: 'KS3');
      expect(denied, isEmpty);
    });

    test('the declaration does not change the reviewed content hash',
        () async {
      final withDecl = await _service(LessonBuildEnvironment.development)
          .identityFor(_lessonId);
      final without = await _service(LessonBuildEnvironment.development,
              {_index: _indexWith(null, remove: true)})
          .identityFor(_lessonId);
      expect(withDecl!.contentHash, without!.contentHash);
      final manifest = _readJson('docs/content/review/LC2RE_MANIFEST.json');
      expect(jsonEncode(manifest), contains(withDecl.contentHash));
    });

    test('the pure decision denies capability problems before approval',
        () {
      // Even a (synthetic) matching approval cannot override CG-1.
      for (final p in LessonCapabilityProblem.values) {
        final d = decideLessonAvailability(
          environment: LessonBuildEnvironment.development,
          config: LessonAvailabilityConfig.parse(jsonEncode({
            'schema': lessonAvailabilitySchema,
            'environments': {
              for (final e in ['development', 'uat', 'production'])
                e: {
                  'enabledLessons': [_lessonId],
                  'allowPendingReview': e != 'production',
                },
            },
          }), LessonBuildEnvironment.development),
          lessonId: _lessonId,
          identity: const LessonContentIdentity(
            lessonId: _lessonId,
            reviewStatus: 'pending_educational_review',
            lessonContentVersion: 1,
            packId: null,
            packContentVersion: null,
            registryVersion: null,
            contentHash: '',
            textLocales: {'en-GB'},
            requiredScopes: {},
          ),
          capabilityProblem: p,
          approvals: const LessonApprovals.none(),
        );
        expect(d.available, isFalse, reason: '$p');
      }
    });
  });

  group('CG-2 isLessonAnswerRecordSupported', () {
    Map<String, dynamic> rec([Map<String, dynamic> extra = const {}]) => {
          'type': 'question_answered',
          'lessonId': _lessonId,
          'questionId': 'q1',
          'result': 'correct',
          ...extra,
        };

    test('the legacy shape (no metadata) stays supported', () {
      expect(isLessonAnswerRecordSupported(rec()), isTrue);
      expect(isLessonAnswerRecordSupported(rec({'answerFormat': 'mcq'})),
          isTrue);
    });

    test('current metadata is supported', () {
      for (final extra in <Map<String, dynamic>>[
        {'answerFormat': 'ratio', 'inputContractVersion': 2},
        {'answerFormat': 'integer', 'inputContractVersion': 1},
        {'evidencePolicyVersion': 3},
        {'evidencePolicyVersion': 2},
        {'evidencePolicyVersion': 1},
      ]) {
        expect(isLessonAnswerRecordSupported(rec(extra)), isTrue,
            reason: '$extra');
      }
    });

    test('unknown or malformed metadata is not supported', () {
      for (final extra in <Map<String, dynamic>>[
        {'inputContractVersion': 3},
        {'inputContractVersion': 0},
        {'inputContractVersion': '2'},
        {'inputContractVersion': 2.0},
        {'answerFormat': 'fraction'},
        {'answerFormat': 'unordered_list'},
        {'answerFormat': 1},
        {'evidencePolicyVersion': 4},
        {'evidencePolicyVersion': '3'},
      ]) {
        expect(isLessonAnswerRecordSupported(rec(extra)), isFalse,
            reason: '$extra');
      }
    });

    test('the predicate never mutates the record', () {
      final r = rec({'answerFormat': 'fraction', 'inputContractVersion': 3});
      final before = jsonEncode(r);
      isLessonAnswerRecordSupported(r);
      expect(jsonEncode(r), before);
    });
  });
}
