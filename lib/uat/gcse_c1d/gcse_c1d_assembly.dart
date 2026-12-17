import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';

import '../../models/lesson/lesson.dart';
import '../../services/lesson_availability_service.dart';
import '../../services/lesson_catalog_service.dart';
import 'gcse_c1d_embedded_sources.g.dart';

/// GCSE-C1D: assembles the GCSE Counting teaching-only draft for isolated
/// UAT.
///
/// Nothing here is reachable from `lib/main.dart` (a test walks the import
/// graph), and nothing is in `assets/`. The C1B draft and the C1C overlay
/// are used exactly as committed (embedded verbatim, see
/// `gcse_c1d_embedded_sources.g.dart`) and merged in memory, the same merge
/// the C1C tests apply.
const gcseC1dLessonId = 'gcse_ks4_counting_foundations';

/// The two review alternatives of the C1C slot contract. Neither is a
/// default: the launcher makes the tester pick one each time. Choosing one
/// for learners is educator item R-3.
const gcseC1dProfiles = ['c1a_five_slots', 'c1b_seven_examples'];

/// Asset keys served only by [GcseC1dUatBundle]; no real asset has them.
const gcseC1dStructureKey = 'uat-embedded/gcse_c1d/structure.json';
const gcseC1dTextKey = 'uat-embedded/gcse_c1d/text.en-GB.json';

Map<String, dynamic> _decode(GcseC1dEmbeddedSource s) =>
    jsonDecode(s.text) as Map<String, dynamic>;

/// The C1B structure with the C1C overlay's `finish` and per-example
/// `diagrams` added.
Map<String, dynamic> gcseC1dStructure() {
  final s = _decode(c1bStructure);
  final o = _decode(c1cOverlay)['structure'] as Map<String, dynamic>;
  s['finish'] = o['finish'];
  final byId = o['workedExamples'] as Map<String, dynamic>;
  for (final e in (s['workedExamples'] as List).cast<Map<String, dynamic>>()) {
    final add = byId[e['id']] as Map<String, dynamic>?;
    if (add != null) e.addAll(add);
  }
  return s;
}

/// The C1B text with the C1C overlay's recap, spoken Learn paragraphs and
/// diagram text added.
Map<String, dynamic> gcseC1dText() {
  final t = _decode(c1bText);
  final o = _decode(c1cOverlay)['text'] as Map<String, dynamic>;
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

WorkedExampleSlotContract gcseC1dSlotContract() =>
    WorkedExampleSlotContract.fromJson(_decode(c1cSlotContract));

/// [committedIndex] (the real `assets/lessons/index.json`) plus one row for
/// the assembled draft, with the C1A proposed capability declaration.
String gcseC1dIndex(String committedIndex) {
  final index = jsonDecode(committedIndex) as Map<String, dynamic>;
  final s = gcseC1dStructure();
  final contract = _decode(c1aContract);
  (index['lessons'] as List).add({
    'lessonId': s['lessonId'],
    'topicId': s['topicId'],
    'stage': s['stage'],
    'capabilities': (contract['capabilities']
        as Map<String, dynamic>)['indexDeclaration'],
    'structureAsset': gcseC1dStructureKey,
    'textAssets': {'en-GB': gcseC1dTextKey},
  });
  return jsonEncode(index);
}

/// [committedConfig] with the draft added to the **uat** entry only.
/// Development and production entries are returned unchanged, so even a
/// mis-built non-UAT binary resolves the draft to `notEnabled`.
String gcseC1dConfig(String committedConfig) {
  final config = jsonDecode(committedConfig) as Map<String, dynamic>;
  final uat = (config['environments'] as Map<String, dynamic>)['uat']
      as Map<String, dynamic>;
  uat['enabledLessons'] = [...uat['enabledLessons'] as List, gcseC1dLessonId];
  return jsonEncode(config);
}

/// Serves the assembled draft, the extended index and the UAT-only
/// configuration; every other key comes from [parent] unchanged.
class GcseC1dUatBundle extends CachingAssetBundle {
  GcseC1dUatBundle(this.parent);

  final AssetBundle parent;
  Map<String, String>? _overrides;

  Future<Map<String, String>> _built() async => _overrides ??= {
        LessonCatalogService.indexAsset: gcseC1dIndex(
            await parent.loadString(LessonCatalogService.indexAsset)),
        LessonAvailabilityService.configAsset: gcseC1dConfig(await parent
            .loadString(LessonAvailabilityService.configAsset)),
        gcseC1dStructureKey: jsonEncode(gcseC1dStructure()),
        gcseC1dTextKey: jsonEncode(gcseC1dText()),
      };

  @override
  Future<ByteData> load(String key) async {
    final v = (await _built())[key];
    if (v == null) return parent.load(key);
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(v)));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final v = (await _built())[key];
    return v ?? await parent.loadString(key, cache: cache);
  }
}

/// The real catalog over [GcseC1dUatBundle], showing the GCSE Counting
/// draft with the review profile chosen on the launcher. Every other lesson
/// is returned unchanged. With no profile chosen the draft does not load.
class GcseC1dProfileCatalog extends LessonCatalogService {
  GcseC1dProfileCatalog({required super.bundle});

  final WorkedExampleSlotContract contract = gcseC1dSlotContract();

  /// The review alternative in use; set by the launcher, never persisted.
  String? profile;

  @override
  Future<Lesson> load(String lessonId, Locale locale) async {
    final lesson = await super.load(lessonId, locale);
    if (lessonId != gcseC1dLessonId) return lesson;
    final p = profile;
    if (p == null) {
      throw StateError('GCSE-C1D: no review profile chosen.');
    }
    return lesson.selectWorkedExamples(contract, p);
  }
}

/// Catalog and availability for the isolated UAT build.
(GcseC1dProfileCatalog, LessonAvailabilityService) gcseC1dServices({
  required AssetBundle parent,
  required LessonBuildEnvironment environment,
}) {
  final bundle = GcseC1dUatBundle(parent);
  final catalog = GcseC1dProfileCatalog(bundle: bundle);
  return (
    catalog,
    LessonAvailabilityService(
      bundle: bundle,
      environment: environment,
      catalog: catalog,
    ),
  );
}
