import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';

import 'support/lesson_fixture.dart';

/// GCSE-F1E acceptance fix. LC-4.1 (ae36c68) rejected external evidence
/// mapped to a supporting objective ("An assessment item or external-evidence
/// entry targeting a supporting objective fails to bind",
/// LC41_COORDINATES_LEARNING_FOUNDATION.md). The LC-3.1/LC-4.1 merge
/// resolution kept LC-3.1's whole `lesson_assessment.dart` and lost that
/// check. A supporting objective is taught and never assessed on its own,
/// so no evidence source of any kind may count towards it.
const _supportingId = 'ks3_ratio.f1e_supporting_probe';

/// The committed Ratio lesson plus one synthetic supporting objective that
/// no item, practice or external mapping targets.
Lesson _ratioWithSupportingProbe() {
  final s = readJson('assets/lessons/$ratioLessonId.json');
  final t = readJson('assets/lessons/$ratioLessonId.en-GB.json');
  (s['objectives'] as List).add({
    'id': _supportingId,
    'curriculumObjectiveId': 'eng_nc.ks3.ratio.notation_and_simplest_form',
    'role': 'supporting',
  });
  (t['objectives'] as Map)[_supportingId] = 'A supporting idea (test only).';
  return Lesson.bind(s, t);
}

/// The pack text names every lesson objective, so the probe needs a label
/// and an evidence scope too (test only).
Map<String, dynamic> _packText() {
  final t = readJson('assets/lessons/$ratioPackId.en-GB.json');
  (t['objectiveLabels'] as Map)[_supportingId] = 'Supporting probe';
  (t['objectiveEvidenceScopes'] as Map)[_supportingId] = 'Not assessed.';
  return t;
}

LessonAssessmentPack _bindPack(Lesson lesson, Map<String, dynamic> pack) =>
    LessonAssessmentPack.bind(
      pack,
      _packText(),
      lesson,
      registry: bindRatioRegistry(lesson),
    );

void main() {
  test('control: the probe objective alone does not affect binding', () {
    final lesson = _ratioWithSupportingProbe();
    expect(
        lesson.objectives.singleWhere((o) => o.id == _supportingId).role,
        LessonObjectiveRole.supporting);
    final pack =
        _bindPack(lesson, readJson('assets/lessons/$ratioPackId.json'));
    expect(pack.externalEvidence, isNotEmpty);
  });

  test('external evidence may not map to a supporting objective', () {
    final lesson = _ratioWithSupportingProbe();
    final pack = readJson('assets/lessons/$ratioPackId.json');
    final external = (pack['externalEvidence'] as List).cast<Map>();
    expect(external, isNotEmpty);
    external.first['objectiveId'] = _supportingId;
    expect(
      () => _bindPack(lesson, pack),
      throwsA(isA<FormatException>().having((e) => e.message, 'message',
          contains('supporting objective "$_supportingId"'))),
    );
  });

  test('external evidence on an assessed objective still binds', () {
    final lesson = _ratioWithSupportingProbe();
    final pack = _bindPack(lesson, readJson('assets/lessons/$ratioPackId.json'));
    final assessed = {
      for (final o in lesson.objectives)
        if (o.role == LessonObjectiveRole.assessed) o.id,
    };
    for (final m in pack.externalEvidence) {
      expect(assessed, contains(m.objectiveId));
    }
  });
}
