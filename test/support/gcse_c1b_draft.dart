import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';

import 'gcse_c1a_fixture.dart';

/// GCSE-C1B test harness (no `main()`, never run on its own).
///
/// The C1B draft lesson lives under `docs/learning_architecture/gcse_c1b/`
/// in the real lesson asset schema, but outside `assets/`: it is not in
/// pubspec's asset folders, the lesson index or the availability
/// configuration, so no build can load it. These helpers serve the draft
/// files from disk through [DiskBundle] with an in-memory index row, so the
/// real binder and the real lesson screens can be exercised in tests only.
const draftDir = 'docs/learning_architecture/gcse_c1b';
const draftStructurePath =
    '$draftDir/gcse_ks4_counting_foundations.draft.json';
const draftTextPath =
    '$draftDir/gcse_ks4_counting_foundations.draft.en-GB.json';
const diagramSpecsPath = '$draftDir/gcse_c1b_diagram_specs.draft.v1.json';
const provenancePath = '$draftDir/gcse_c1b_provenance.v1.json';
const reviewPackPath = '$draftDir/GCSE_C1B_EDUCATOR_REVIEW_PACK.md';
const accessibilityNotesPath = '$draftDir/GCSE_C1B_ACCESSIBILITY_NOTES.md';
const contentDocPath =
    'docs/learning_architecture/GCSE_C1B_COUNTING_LESSON_CONTENT.md';
const draftCurriculumMarker = 'c1b_draft.not_a_curriculum_mapping';

Map<String, dynamic> draftStructure() => readJson(draftStructurePath);
Map<String, dynamic> draftText() => readJson(draftTextPath);

/// The committed index plus one row pointing at the draft files on disk.
String indexWithDraft() {
  final index = readJson(indexAsset);
  final s = draftStructure();
  (index['lessons'] as List).add({
    'lessonId': s['lessonId'],
    'topicId': s['topicId'],
    'stage': s['stage'],
    'capabilities': proposedDeclaration(),
    'structureAsset': draftStructurePath,
    'textAssets': {'en-GB': draftTextPath},
  });
  return jsonEncode(index);
}

/// Catalog and availability over the repository, the draft index row and
/// [overrides]. Without a configuration override the committed
/// configuration applies, which does not list the draft anywhere.
(LessonCatalogService, LessonAvailabilityService) draftServices({
  required LessonBuildEnvironment environment,
  bool enableForReview = false,
}) {
  final bundle = DiskBundle({
    indexAsset: indexWithDraft(),
    if (enableForReview) configAsset: configEnabling(environment),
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

/// Every learner-facing string in the draft text asset, with a label.
List<(String, String)> learnerStrings() {
  final t = draftText();
  final out = <(String, String)>[
    ('title', t['title'] as String),
    ('summary', t['summary'] as String),
  ];
  for (final e in (t['objectives'] as Map).entries) {
    out.add(('objective ${e.key}', e.value as String));
  }
  for (final e in (t['prerequisites'] as Map).entries) {
    out.add(('prerequisite ${e.key}', e.value as String));
  }
  for (final e in (t['sections'] as Map<String, dynamic>).entries) {
    final s = e.value as Map<String, dynamic>;
    out.add(('${e.key} heading', s['heading'] as String));
    for (final p in (s['paragraphs'] as List).cast<String>()) {
      out.add(('${e.key} paragraph', p));
    }
    out.add(('${e.key} keyPoint', s['keyPoint'] as String));
  }
  for (final e in (t['workedExamples'] as Map<String, dynamic>).entries) {
    final x = e.value as Map<String, dynamic>;
    for (final k in ['title', 'problem', 'problemSpoken', 'answer']) {
      if (x[k] != null) out.add(('${e.key} $k', x[k] as String));
    }
    if (x['answerSpoken'] != null) {
      out.add(('${e.key} answerSpoken', x['answerSpoken'] as String));
    }
    for (final step in (x['steps'] as List).cast<Map<String, dynamic>>()) {
      for (final k in ['explanation', 'working', 'workingSpoken']) {
        if (step[k] != null) out.add(('${e.key} step $k', step[k] as String));
      }
    }
  }
  return out;
}

String sha256OfFileLf(String path) => sha256
    .convert(utf8.encode(File(path).readAsStringSync().replaceAll('\r\n', '\n')))
    .toString();
