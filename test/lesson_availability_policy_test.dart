import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/core/config/env.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';

/// LC-2 integration safety gate: the central lesson-availability policy.
///
/// Every approval record in this file is a SYNTHETIC TEST FIXTURE built in
/// memory. None is an educational approval and none is written to assets.
const _lessonId = 'lc1_ks3_ratio_foundations';
const _config = LessonAvailabilityService.configAsset;
const _approvals = LessonAvailabilityService.approvalsAsset;
const _lessonAsset = 'assets/lessons/lc1_ks3_ratio_foundations.json';

/// Serves real asset files from disk, with per-key overrides (null = the
/// asset is missing).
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

  @override
  Future<T> loadStructuredData<T>(
          String key, Future<T> Function(String value) parser) async =>
      parser(_read(key));
}

String _configJson({
  List<String> development = const [_lessonId],
  bool developmentPending = true,
  List<String> uat = const [_lessonId],
  bool uatPending = true,
  List<String> production = const [],
  bool productionPending = false,
}) =>
    jsonEncode({
      'schema': lessonAvailabilitySchema,
      'environments': {
        'development': {
          'enabledLessons': development,
          'allowPendingReview': developmentPending,
        },
        'uat': {'enabledLessons': uat, 'allowPendingReview': uatPending},
        'production': {
          'enabledLessons': production,
          'allowPendingReview': productionPending,
        },
      },
    });

String _approvalsJson(List<Object?> records) =>
    jsonEncode({'schema': lessonApprovalsSchema, 'records': records});

Map<String, Object?> _syntheticRecord(
  LessonContentIdentity id, {
  Map<String, Object?> changes = const {},
}) =>
    {
      'recordId': 'SYNTHETIC-TEST-FIXTURE',
      'lessonId': id.lessonId,
      'assessmentPackId': id.packId,
      'lessonContentVersion': id.lessonContentVersion,
      'packContentVersion': id.packContentVersion,
      'registryVersion': id.registryVersion,
      'contentHash': id.contentHash,
      'textLocale': 'en-GB',
      'outcome': 'approved',
      'status': 'active',
      'scope': id.requiredScopes.toList(),
      'reviewer': {
        'name': 'SYNTHETIC TEST FIXTURE',
        'role': 'SYNTHETIC TEST FIXTURE',
      },
      'reviewDate': '2026-01-01',
      'acknowledgement': 'SYNTHETIC TEST FIXTURE: not an approval',
      'reviewRecord': 'synthetic/test-only.md',
      ...changes,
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
  LessonBuildEnvironment env, [
  Map<String, String?> overrides = const {},
]) async =>
    (await _service(env, overrides).decisionFor(_lessonId)).reason;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const dev = LessonBuildEnvironment.development;
  const uat = LessonBuildEnvironment.uat;
  const prod = LessonBuildEnvironment.production;

  late LessonContentIdentity identity;
  setUpAll(() async {
    identity = (await _service(dev).identityFor(_lessonId))!;
  });

  group('build environment', () {
    test('prod and uat map directly; dev is development only in debug', () {
      expect(
          resolveLessonBuildEnvironment(env: AppEnv.prod, releaseMode: false),
          prod);
      expect(resolveLessonBuildEnvironment(env: AppEnv.prod, releaseMode: true),
          prod);
      expect(resolveLessonBuildEnvironment(env: AppEnv.uat, releaseMode: true),
          uat);
      expect(resolveLessonBuildEnvironment(env: AppEnv.dev, releaseMode: false),
          dev);
    });

    test('a release build without ENV is treated as production', () {
      expect(resolveLessonBuildEnvironment(env: AppEnv.dev, releaseMode: true),
          prod);
    });
  });

  group('committed configuration', () {
    final raw = File(_config).readAsStringSync();

    test('production defaults to disabled and never allows pending review', () {
      final c = LessonAvailabilityConfig.parse(raw, prod);
      expect(c.isValid, isTrue);
      expect(c.enabledLessons, isEmpty);
      expect(c.allowPendingReview, isFalse);
    });

    test('development and UAT enable the pending lesson explicitly', () {
      for (final env in [dev, uat]) {
        final c = LessonAvailabilityConfig.parse(raw, env);
        expect(c.isValid, isTrue, reason: env.name);
        // LC-3.1 adds the pending KS3 Algebra lesson and LC-4.1 the
        // teaching-only Coordinates lesson (dev/UAT only).
        expect(
            c.enabledLessons,
            {
              _lessonId,
              'lc3_ks3_linear_equations',
              'lc4_ks3_coordinates_translation',
            },
            reason: env.name);
        expect(c.allowPendingReview, isTrue, reason: env.name);
      }
    });

    test('no approval records exist in the repository', () {
      final data = jsonDecode(File(_approvals).readAsStringSync()) as Map;
      expect(data['schema'], lessonApprovalsSchema);
      expect(data['records'], isEmpty);
    });

    test('production: the real lesson is off and gets no Hub card', () async {
      final s = _service(prod);
      final d = await s.decisionFor(_lessonId);
      expect(d.available, isFalse);
      expect(d.reason, LessonAvailabilityReason.notEnabled);
      expect(
          await s.availableLessonsFor(
              topicId: 'ratio_proportion', stage: 'KS3'),
          isEmpty);
    });

    test('development and UAT: the real lesson is shown for review testing',
        () async {
      for (final env in [dev, uat]) {
        final s = _service(env);
        expect((await s.decisionFor(_lessonId)).reason,
            LessonAvailabilityReason.enabledForReviewTesting,
            reason: env.name);
        final cards = await s.availableLessonsFor(
            topicId: 'ratio_proportion', stage: 'KS3');
        expect(cards.map((e) => e.lessonId), [_lessonId], reason: env.name);
      }
    });
  });

  group('missing or malformed configuration disables every lesson', () {
    test('missing file', () async {
      for (final env in [dev, uat, prod]) {
        expect(await _reason(env, {_config: null}),
            LessonAvailabilityReason.configMissing,
            reason: env.name);
      }
    });

    final malformed = <String, String>{
      'not JSON': '{oops',
      'not an object': '[]',
      'wrong schema': jsonEncode({'schema': 'lesson-availability/v0'}),
      'no environments': jsonEncode({'schema': lessonAvailabilitySchema}),
      'no entry for the environment': jsonEncode({
        'schema': lessonAvailabilitySchema,
        'environments': {'uat': {}},
      }),
      'enabledLessons not a list': jsonEncode({
        'schema': lessonAvailabilitySchema,
        'environments': {
          'development': {
            'enabledLessons': _lessonId,
            'allowPendingReview': true,
          },
        },
      }),
      'duplicate lesson': _configJson(development: [_lessonId, _lessonId]),
      'empty lesson id': _configJson(development: ['']),
      'allowPendingReview missing': jsonEncode({
        'schema': lessonAvailabilitySchema,
        'environments': {
          'development': {
            'enabledLessons': [_lessonId],
          },
        },
      }),
      'allowPendingReview not a bool': jsonEncode({
        'schema': lessonAvailabilitySchema,
        'environments': {
          'development': {
            'enabledLessons': [_lessonId],
            'allowPendingReview': 'yes',
          },
        },
      }),
      'unknown field': jsonEncode({
        'schema': lessonAvailabilitySchema,
        'environments': {
          'development': {
            'enabledLessons': [_lessonId],
            'allowPendingReview': true,
            'skipReview': true,
          },
        },
      }),
    };
    for (final MapEntry(key: name, value: raw) in malformed.entries) {
      test(name, () async {
        expect(await _reason(dev, {_config: raw}),
            LessonAvailabilityReason.configInvalid);
      });
    }

    test('production allowing pending review is rejected outright', () async {
      final raw = _configJson(production: [_lessonId], productionPending: true);
      expect(LessonAvailabilityConfig.parse(raw, prod).isValid, isFalse);
      expect(await _reason(prod, {_config: raw}),
          LessonAvailabilityReason.configInvalid);
    });
  });

  group('content identity', () {
    test('matches the LC-2R.E review manifest exactly', () {
      final manifest = jsonDecode(
          File('docs/content/review/LC2RE_MANIFEST.json')
              .readAsStringSync()) as Map<String, dynamic>;
      expect(identity.contentHash, manifest['contentHash']);
      final versions = manifest['versions'] as Map<String, dynamic>;
      expect(identity.lessonContentVersion, versions['lessonContentVersion']);
      expect(identity.packContentVersion, versions['packContentVersion']);
      expect(identity.registryVersion, versions['registryVersion']);
    });

    test('is still pending review, in en-GB only, with four scopes', () {
      expect(identity.reviewStatus, 'pending_educational_review');
      expect(identity.packId, 'lc2_ks3_ratio_assessment');
      expect(identity.textLocales, {'en-GB'});
      expect(identity.requiredScopes, {
        lessonScopeLearn,
        lessonScopeWorkedExamples,
        lessonScopeAssessment,
        lessonScopeLegacyPractice,
      });
    });

    test('canonical JSON matches Python json.dumps(sort_keys, compact)', () {
      expect(
          canonicalJson({
            'b': [1, 2.5, true, null],
            'a': {'é': 'ü"\\\n\u0001', 'Z': 'x'},
          }),
          '{"a":{"Z":"x","é":"ü\\"\\\\\\n\\u0001"},"b":[1,2.5,true,null]}');
    });
  });

  group('production with the lesson enabled', () {
    final enabled = _configJson(production: [_lessonId]);

    test('pending content without a record is not shown', () async {
      expect(await _reason(prod, {_config: enabled}),
          LessonAvailabilityReason.approvalMissing);
      expect(await _reason(prod, {_config: enabled, _approvals: null}),
          LessonAvailabilityReason.approvalMissing);
    });

    test("the content's own 'approved' field is not proof of sign-off",
        () async {
      final structure = jsonDecode(File(_lessonAsset).readAsStringSync())
          as Map<String, dynamic>
        ..['reviewStatus'] = 'approved';
      expect(
          await _reason(prod, {
            _config: enabled,
            _lessonAsset: jsonEncode(structure),
          }),
          LessonAvailabilityReason.approvalMissing);
    });

    test('a valid synthetic record for exactly this content is accepted',
        () async {
      final s = _service(prod, {
        _config: enabled,
        _approvals: _approvalsJson([_syntheticRecord(identity)]),
      });
      expect((await s.decisionFor(_lessonId)).reason,
          LessonAvailabilityReason.approved);
      expect(
          (await s.availableLessonsFor(
                  topicId: 'ratio_proportion', stage: 'KS3'))
              .map((e) => e.lessonId),
          [_lessonId]);
    });

    final invalid = <String, (Map<String, Object?>, LessonAvailabilityReason)>{
      'withdrawn': (
        {'status': 'withdrawn'},
        LessonAvailabilityReason.approvalWithdrawn
      ),
      'outcome not approved': (
        {'outcome': 'revise'},
        LessonAvailabilityReason.approvalInvalid
      ),
      'pending outcome': (
        {'outcome': 'pending_educational_review'},
        LessonAvailabilityReason.approvalInvalid
      ),
      'no reviewer name': (
        {
          'reviewer': {'name': '', 'role': 'Teacher'}
        },
        LessonAvailabilityReason.approvalInvalid
      ),
      'no acknowledgement': (
        {'acknowledgement': ' '},
        LessonAvailabilityReason.approvalInvalid
      ),
      'bad date': (
        {'reviewDate': '1 Jan 2026'},
        LessonAvailabilityReason.approvalInvalid
      ),
      'malformed hash': (
        {'contentHash': 'abc'},
        LessonAvailabilityReason.approvalInvalid
      ),
      'old lesson version': (
        {'lessonContentVersion': 5},
        LessonAvailabilityReason.approvalVersionMismatch
      ),
      'old pack version': (
        {'packContentVersion': 4},
        LessonAvailabilityReason.approvalVersionMismatch
      ),
      'other pack': (
        {'assessmentPackId': 'another_pack'},
        LessonAvailabilityReason.approvalVersionMismatch
      ),
      'registry version': (
        {'registryVersion': 2},
        LessonAvailabilityReason.approvalVersionMismatch
      ),
      'content fingerprint mismatch': (
        {'contentHash': 'f' * 64},
        LessonAvailabilityReason.approvalFingerprintMismatch
      ),
      'other text locale': (
        {'textLocale': 'de-CH'},
        LessonAvailabilityReason.approvalTextLocaleMismatch
      ),
      'scope without assessment': (
        {
          'scope': [lessonScopeLearn, lessonScopeWorkedExamples]
        },
        LessonAvailabilityReason.approvalScopeIncomplete
      ),
      'scope without legacy practice': (
        {
          'scope': [
            lessonScopeLearn,
            lessonScopeWorkedExamples,
            lessonScopeAssessment
          ]
        },
        LessonAvailabilityReason.approvalScopeIncomplete
      ),
    };
    for (final MapEntry(key: name, value: (changes, expected))
        in invalid.entries) {
      test('rejects a record with $name', () async {
        final s = _service(prod, {
          _config: enabled,
          _approvals:
              _approvalsJson([_syntheticRecord(identity, changes: changes)]),
        });
        final d = await s.decisionFor(_lessonId);
        expect(d.reason, expected);
        expect(d.available, isFalse);
      });
    }

    test('a withdrawal overrides an active record for the same content',
        () async {
      expect(
          await _reason(prod, {
            _config: enabled,
            _approvals: _approvalsJson([
              _syntheticRecord(identity),
              _syntheticRecord(identity, changes: {'status': 'withdrawn'}),
            ]),
          }),
          LessonAvailabilityReason.approvalWithdrawn);
    });

    test('a malformed record blocks even beside a valid one', () async {
      expect(
          await _reason(prod, {
            _config: enabled,
            _approvals: _approvalsJson([_syntheticRecord(identity), 'junk']),
          }),
          LessonAvailabilityReason.approvalInvalid);
    });

    test('a record approves only the content it names', () async {
      final structure = jsonDecode(File(_lessonAsset).readAsStringSync())
          as Map<String, dynamic>;
      (structure['provenance'] as Map)['note'] = 'edited after review';
      expect(
          await _reason(prod, {
            _config: enabled,
            _lessonAsset: jsonEncode(structure),
            _approvals: _approvalsJson([_syntheticRecord(identity)]),
          }),
          LessonAvailabilityReason.approvalFingerprintMismatch);
    });

    test('a malformed approvals file blocks', () async {
      for (final raw in [
        '{oops',
        jsonEncode({'schema': 'x', 'records': []})
      ]) {
        expect(await _reason(prod, {_config: enabled, _approvals: raw}),
            LessonAvailabilityReason.approvalsInvalid);
      }
    });

    test('unreadable lesson content is not shown', () async {
      expect(await _reason(prod, {_config: enabled, _lessonAsset: '{oops'}),
          LessonAvailabilityReason.contentUnreadable);
    });
  });

  group('development and UAT', () {
    test('without allowPendingReview they need an approval like production',
        () async {
      final raw = _configJson(developmentPending: false, uatPending: false);
      expect(await _reason(dev, {_config: raw}),
          LessonAvailabilityReason.approvalMissing);
      expect(await _reason(uat, {_config: raw}),
          LessonAvailabilityReason.approvalMissing);
      expect(
          await _reason(dev, {
            _config: raw,
            _approvals: _approvalsJson([_syntheticRecord(identity)]),
          }),
          LessonAvailabilityReason.approved);
    });

    test('a lesson that is not listed stays off', () async {
      expect(await _reason(dev, {_config: _configJson(development: [])}),
          LessonAvailabilityReason.notEnabled);
      expect(await _reason(uat, {_config: _configJson(uat: [])}),
          LessonAvailabilityReason.notEnabled);
    });

    test('an unknown lesson id is never available', () async {
      final s = _service(dev, {
        _config: _configJson(development: [_lessonId, 'no_such_lesson']),
      });
      expect((await s.decisionFor('no_such_lesson')).reason,
          LessonAvailabilityReason.contentUnreadable);
    });
  });
}
