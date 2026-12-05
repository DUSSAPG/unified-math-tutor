import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson_capabilities.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';

/// GCSE-F1D correction to GCSE-F1A (CG-1): an assessment pack without an
/// `evidencePolicy` block is the LC-2 shape, which `LessonAssessmentPack.bind`
/// has always bound as evidence policy 2. The capability check must agree
/// with the binder, and must still fail closed for anything else.
const _lessonId = 'lc1_ks3_ratio_foundations';
const _index = 'assets/lessons/index.json';
const _pack = 'assets/lessons/lc2_ks3_ratio_assessment.json';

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

/// The committed Ratio pack with its `evidencePolicy` block removed.
Map<String, dynamic> _legacyPack() => _readJson(_pack)..remove('evidencePolicy');

List<String> _formatsOf(Map<String, dynamic> pack) => {
      for (final i in pack['items'] as List) (i as Map)['format'] as String,
    }.toList();

Map<String, Object> _decl(int policy, List<String> formats) => {
      'inputContractVersion': 2,
      'answerFormats': formats,
      'evidencePolicyVersion': policy,
    };

/// The committed index with the Ratio row declaring [caps].
String _indexWith(Map<String, Object> caps) {
  final index = _readJson(_index);
  final row = (index['lessons'] as List)
      .cast<Map<String, dynamic>>()
      .singleWhere((r) => r['lessonId'] == _lessonId);
  row['capabilities'] = caps;
  return jsonEncode(index);
}

void main() {
  final legacy = _legacyPack();
  final formats = _formatsOf(legacy);

  test('a pack without a policy block declared as policy 2 is accepted', () {
    expect(
      checkLessonCapabilities(
          declaration: _decl(2, formats), packStructure: legacy),
      isNull,
    );
  });

  test('any other declared policy is still a mismatch', () {
    for (final policy in [1, 3]) {
      expect(
        checkLessonCapabilities(
            declaration: _decl(policy, formats), packStructure: legacy),
        LessonCapabilityProblem.mismatch,
        reason: 'policy $policy',
      );
    }
  });

  test('a present but malformed policy block still fails closed', () {
    for (final bad in <Object>[
      'two',
      2,
      const <String, Object>{},
      const {'id': 'x', 'version': '2'},
      const <Object>[],
    ]) {
      expect(
        checkLessonCapabilities(
          declaration: _decl(2, formats),
          packStructure: {...legacy, 'evidencePolicy': bad},
        ),
        LessonCapabilityProblem.mismatch,
        reason: '$bad',
      );
    }
  });

  test('the correction enables no unsupported format or policy 4', () {
    expect(LessonBuildCapabilities.current.evidencePolicyVersions,
        isNot(contains(4)));
    expect(
      checkLessonCapabilities(
          declaration: _decl(4, formats), packStructure: legacy),
      LessonCapabilityProblem.unsupported,
    );
    final fraction = _legacyPack();
    ((fraction['items'] as List).first as Map)['format'] = 'fraction';
    expect(
      checkLessonCapabilities(
          declaration: _decl(2, [...formats, 'fraction']),
          packStructure: fraction),
      LessonCapabilityProblem.unsupported,
    );
    expect(
      checkLessonCapabilities(
          declaration: _decl(2, formats), packStructure: fraction),
      LessonCapabilityProblem.mismatch,
    );
  });

  test('the check agrees with the binder for a legacy pack', () async {
    final bundle = _DiskBundle({
      _pack: jsonEncode(legacy),
      _index: _indexWith(_decl(2, formats)),
    });
    final lesson = await LessonCatalogService(bundle: bundle)
        .load(_lessonId, const Locale('en', 'GB'));
    expect(lesson.evidencePolicyVersion, 2);
    final decision = await LessonAvailabilityService(
      bundle: bundle,
      environment: LessonBuildEnvironment.development,
      catalog: LessonCatalogService(bundle: bundle),
    ).decisionFor(_lessonId);
    expect(decision.reason, LessonAvailabilityReason.enabledForReviewTesting);
  });
}
