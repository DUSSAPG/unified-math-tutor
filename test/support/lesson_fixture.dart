import 'dart:convert';
import 'dart:io';

import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
import 'package:unified_math_tutor/models/lesson/reasoning_structure.dart';

/// Pure (file-read) binding of the real KS3 ratio lesson and its pack for
/// unit tests, including the policy-3 structure registry (LC-2R.A). No
/// `main()`, never run on its own.
const ratioLessonId = 'lc1_ks3_ratio_foundations';
const ratioPackId = 'lc2_ks3_ratio_assessment';
const ratioRegistryAsset = 'assets/lessons/ks3_ratio_structures.json';

Map<String, dynamic> readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Lesson bindRatioLessonOnly() => Lesson.bind(
      readJson('assets/lessons/$ratioLessonId.json'),
      readJson('assets/lessons/$ratioLessonId.en-GB.json'),
    );

ReasoningStructureRegistry bindRatioRegistry(Lesson lesson) =>
    ReasoningStructureRegistry.bind(
      readJson(ratioRegistryAsset),
      {for (final o in lesson.objectives) o.id},
    );

/// The lesson with its pack attached, as the catalogue binds it.
Lesson bindRatioLesson() {
  final base = bindRatioLessonOnly();
  return base.withAssessment(LessonAssessmentPack.bind(
    readJson('assets/lessons/$ratioPackId.json'),
    readJson('assets/lessons/$ratioPackId.en-GB.json'),
    base,
    registry: bindRatioRegistry(base),
  ));
}

/// The lesson bound with a mutated copy of the pack (catalogue-change
/// tests: revised items, wording-only edits, retirements).
Lesson bindRatioLessonWith(
  void Function(Map<String, dynamic> structure, Map<String, dynamic> text)
      mutate,
) {
  final base = bindRatioLessonOnly();
  final structure = readJson('assets/lessons/$ratioPackId.json');
  final text = readJson('assets/lessons/$ratioPackId.en-GB.json');
  mutate(structure, text);
  return base.withAssessment(LessonAssessmentPack.bind(
    structure,
    text,
    base,
    registry: bindRatioRegistry(base),
  ));
}

/// The lesson with the item pool LC-2 shipped (24 items): every LC-2R.B
/// variant (`_07` onwards) retired, so it is never offered and never counts.
/// Engine tests about thin or exhausted pools use this; the real pack is
/// the LC-2R.B pool.
Lesson bindRatioLessonLc2Pool() => bindRatioLessonWith((structure, text) {
      for (final i
          in (structure['items'] as List).cast<Map<String, dynamic>>()) {
        if (int.parse((i['id'] as String).split('_').last) >= 7) {
          i['status'] = 'retired';
          i['retiredReason'] = 'Test fixture: the LC-2 (24-item) pool.';
        }
      }
    });

/// The structure JSON of one pack item, by short id (e.g. `simplify_04`).
Map<String, dynamic> packItem(Map<String, dynamic> structure, String short) =>
    (structure['items'] as List)
        .cast<Map<String, dynamic>>()
        .firstWhere((i) => i['id'] == '$ratioPackId.$short');
