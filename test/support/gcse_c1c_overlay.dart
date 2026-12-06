import 'dart:convert';

import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/services/lesson_catalog_service.dart';

import 'gcse_c1a_fixture.dart';
import 'gcse_c1b_draft.dart';

/// GCSE-C1C test harness (no `main()`, never run on its own).
///
/// Merges the C1C teaching overlay into the C1B draft in memory (the draft
/// files themselves are never changed) and serves the result to the real
/// catalog and lesson screens. Nothing here is in `assets/`.
const overlayPath =
    'docs/learning_architecture/gcse_c1c/gcse_c1c_teaching_overlay.draft.json';
const slotContractPath =
    'docs/learning_architecture/gcse_c1c/gcse_c1c_example_slot_contract.proposed.v1.json';
const c1cDocPath =
    'docs/learning_architecture/GCSE_C1C_TEACHING_COMPONENTS.md';
const _overlayStructureAsset = 'test-fixture/gcse_c1c/structure.json';
const _overlayTextAsset = 'test-fixture/gcse_c1c/text.en-GB.json';

Map<String, dynamic> overlay() => readJson(overlayPath);

Map<String, dynamic> _deepCopy(Map<String, dynamic> m) =>
    jsonDecode(jsonEncode(m)) as Map<String, dynamic>;

/// The C1B structure with the overlay's `finish` and per-example
/// `diagrams` added.
Map<String, dynamic> overlaidStructure() {
  final s = _deepCopy(draftStructure());
  final o = overlay()['structure'] as Map<String, dynamic>;
  s['finish'] = o['finish'];
  final byId = o['workedExamples'] as Map<String, dynamic>;
  for (final e in (s['workedExamples'] as List).cast<Map<String, dynamic>>()) {
    final add = byId[e['id']] as Map<String, dynamic>?;
    if (add != null) e.addAll(add);
  }
  return s;
}

/// The C1B text with the overlay's recap, spoken paragraphs and diagram
/// text added.
Map<String, dynamic> overlaidText() {
  final t = _deepCopy(draftText());
  final o = overlay()['text'] as Map<String, dynamic>;
  t['recap'] = o['recap'];
  for (final e in (o['sections'] as Map<String, dynamic>).entries) {
    ((t['sections'] as Map)[e.key] as Map<String, dynamic>)
        .addAll(e.value as Map<String, dynamic>);
  }
  for (final e in (o['workedExamples'] as Map<String, dynamic>).entries) {
    ((t['workedExamples'] as Map)[e.key] as Map<String, dynamic>)
        .addAll(e.value as Map<String, dynamic>);
  }
  return t;
}

String _indexWithOverlay() {
  final index = readJson(indexAsset);
  final s = overlaidStructure();
  (index['lessons'] as List).add({
    'lessonId': s['lessonId'],
    'topicId': s['topicId'],
    'stage': s['stage'],
    'capabilities': proposedDeclaration(),
    'structureAsset': _overlayStructureAsset,
    'textAssets': {'en-GB': _overlayTextAsset},
  });
  return jsonEncode(index);
}

/// Catalog and availability for the overlaid draft. Without
/// [enableForReview] the committed configuration applies, which lists the
/// lesson nowhere.
(LessonCatalogService, LessonAvailabilityService) overlayServices({
  required LessonBuildEnvironment environment,
  bool enableForReview = false,
}) {
  final bundle = DiskBundle({
    indexAsset: _indexWithOverlay(),
    _overlayStructureAsset: jsonEncode(overlaidStructure()),
    _overlayTextAsset: jsonEncode(overlaidText()),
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
