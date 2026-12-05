import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson_capabilities.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';

/// GCSE-F1C integration check: every lesson in the merged index (Ratio,
/// LC-3.1 Algebra, LC-4.1 Coordinates) declares capabilities that this
/// build supports and that describe its content; teaching-only lessons
/// declare no answer formats; removing or breaking any declaration still
/// fails closed. Reads the committed assets only.
const _index = 'assets/lessons/index.json';

class _DiskBundle extends AssetBundle {
  _DiskBundle([this.overrides = const {}]);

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

Map<String, dynamic> _readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

List<Map<String, dynamic>> _rows() =>
    (_readJson(_index)['lessons'] as List).cast<Map<String, dynamic>>();

LessonAvailabilityService _service(
  LessonBuildEnvironment env, [
  Map<String, String> overrides = const {},
]) {
  final bundle = _DiskBundle(overrides);
  return LessonAvailabilityService(
    bundle: bundle,
    environment: env,
    catalog: LessonCatalogService(bundle: bundle),
  );
}

void main() {
  test('the merged index holds exactly the three expected lessons', () {
    expect(_rows().map((r) => r['lessonId']), [
      'lc1_ks3_ratio_foundations',
      'lc3_ks3_linear_equations',
      'lc4_ks3_coordinates_translation',
    ]);
  });

  test('signed_integer is supported by this build', () {
    expect(LessonBuildCapabilities.current.answerFormats,
        contains('signed_integer'));
    expect(
      checkLessonCapabilities(
        declaration: const {
          'inputContractVersion': 2,
          'answerFormats': ['signed_integer'],
          'evidencePolicyVersion': 1,
        },
        packStructure: null,
      ),
      isNull,
    );
  });

  for (final row in _rows()) {
    final id = row['lessonId'] as String;
    group(id, () {
      test('declares valid capabilities that describe its content', () {
        final a = row['assessment'] as Map<String, dynamic>?;
        final pack = a == null ? null : _readJson(a['structureAsset'] as String);
        expect(
          checkLessonCapabilities(
              declaration: row['capabilities'], packStructure: pack),
          isNull,
        );
      });

      test('the declaration agrees with the bound lesson', () async {
        final bundle = _DiskBundle();
        final lesson = await LessonCatalogService(bundle: bundle)
            .load(id, const Locale('en', 'GB'));
        final caps = row['capabilities'] as Map<String, dynamic>;
        expect(caps['evidencePolicyVersion'] ?? 1, lesson.evidencePolicyVersion);
        if (!lesson.hasQuestions) {
          expect(caps['answerFormats'], isEmpty,
              reason: 'a teaching-only lesson declares no answer formats');
        }
      });

      test('available for review testing in development and UAT only',
          () async {
        for (final env in [
          LessonBuildEnvironment.development,
          LessonBuildEnvironment.uat,
        ]) {
          expect((await _service(env).decisionFor(id)).reason,
              LessonAvailabilityReason.enabledForReviewTesting,
              reason: '$env');
        }
        expect(
            (await _service(LessonBuildEnvironment.production).decisionFor(id))
                .available,
            isFalse);
      });

      test('a missing, malformed or unsupported declaration fails closed',
          () async {
        String withCaps(Object? caps, {bool remove = false}) {
          final index = _readJson(_index);
          final r = (index['lessons'] as List)
              .cast<Map<String, dynamic>>()
              .singleWhere((x) => x['lessonId'] == id);
          remove ? r.remove('capabilities') : r['capabilities'] = caps;
          return jsonEncode(index);
        }

        final good = row['capabilities'] as Map<String, dynamic>;
        final cases = <String, (String, LessonAvailabilityReason)>{
          'missing': (
            withCaps(null, remove: true),
            LessonAvailabilityReason.capabilityDeclarationMissing
          ),
          'malformed': (
            withCaps('all'),
            LessonAvailabilityReason.capabilityDeclarationInvalid
          ),
          'unsupported format': (
            withCaps({
              ...good,
              'answerFormats': [...good['answerFormats'] as List, 'fraction'],
            }),
            LessonAvailabilityReason.capabilityUnsupported
          ),
          'policy 4': (
            withCaps({...good, 'evidencePolicyVersion': 4}),
            LessonAvailabilityReason.capabilityUnsupported
          ),
        };
        for (final e in cases.entries) {
          expect(
            (await _service(LessonBuildEnvironment.development,
                        {_index: e.value.$1})
                    .decisionFor(id))
                .reason,
            e.value.$2,
            reason: e.key,
          );
        }
      });
    });
  }
}
