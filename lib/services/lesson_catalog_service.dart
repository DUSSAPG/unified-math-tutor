import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';

import '../models/lesson/lesson.dart';
import '../models/lesson/lesson_assessment.dart';
import '../models/lesson/reasoning_structure.dart';

/// One row of `assets/lessons/index.json`.
class LessonIndexEntry {
  const LessonIndexEntry({
    required this.lessonId,
    required this.topicId,
    required this.stage,
    required this.structureAsset,
    required this.textAssets,
    this.assessment,
    this.capabilities,
  });

  final String lessonId;
  final String topicId;
  final String stage;
  final String structureAsset;

  /// Locale tag (e.g. `en-GB`) → text asset path.
  final Map<String, String> textAssets;

  /// The lesson's original assessment pack (LC-2), if it has one.
  final LessonAssessmentIndexEntry? assessment;

  /// The raw `capabilities` declaration (GCSE-F1A, CG-1), null when absent.
  /// Kept unparsed: a malformed declaration makes only this lesson
  /// unavailable (see `checkLessonCapabilities`), never the whole index.
  final Object? capabilities;
}

/// The `assessment` object of an index row (LC-2).
class LessonAssessmentIndexEntry {
  const LessonAssessmentIndexEntry({
    required this.packId,
    required this.structureAsset,
    required this.textAssets,
  });

  final String packId;
  final String structureAsset;
  final Map<String, String> textAssets;
}

/// Loads lessons from the offline lesson assets (LC-1).
///
/// Lessons are found by (topicId, stage) from the index, so the Topic Hub
/// never hard-codes which topic has a lesson. Text is resolved per locale
/// with a deterministic fallback: exact tag, then same language, then
/// [fallbackLocale]. The bound [Lesson.locale] records which text was used,
/// so screens can say plainly when a lesson is shown in English.
class LessonCatalogService {
  LessonCatalogService({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static LessonCatalogService instance = LessonCatalogService();

  static const indexAsset = 'assets/lessons/index.json';
  static const fallbackLocale = 'en-GB';

  final AssetBundle _bundle;
  Future<List<LessonIndexEntry>>? _index;
  final Map<String, Future<Lesson>> _lessons = {};

  Future<List<LessonIndexEntry>> index() => _index ??= _loadIndex();

  Future<List<LessonIndexEntry>> _loadIndex() async {
    final raw = jsonDecode(await _bundle.loadString(indexAsset))
        as Map<String, dynamic>;
    if (raw['schemaVersion'] != Lesson.supportedSchemaVersion) {
      throw FormatException(
          'Lesson index: unsupported schemaVersion ${raw['schemaVersion']}.');
    }
    final entries = <LessonIndexEntry>[];
    final seen = <String>{};
    for (final e in (raw['lessons'] as List).cast<Map<String, dynamic>>()) {
      final id = e['lessonId'] as String;
      if (!seen.add(id)) {
        throw FormatException('Lesson index: duplicate lessonId "$id".');
      }
      final texts = (e['textAssets'] as Map).cast<String, String>();
      if (!texts.containsKey(fallbackLocale)) {
        throw FormatException(
            'Lesson index: "$id" has no $fallbackLocale text asset.');
      }
      LessonAssessmentIndexEntry? assessment;
      final a = e['assessment'];
      if (a != null) {
        if (a is! Map<String, dynamic>) {
          throw FormatException('Lesson index: "$id" assessment malformed.');
        }
        final packTexts = (a['textAssets'] as Map).cast<String, String>();
        if (!packTexts.containsKey(fallbackLocale)) {
          throw FormatException('Lesson index: "$id" assessment has no '
              '$fallbackLocale text asset.');
        }
        assessment = LessonAssessmentIndexEntry(
          packId: a['packId'] as String,
          structureAsset: a['structureAsset'] as String,
          textAssets: Map.unmodifiable(packTexts),
        );
      }
      entries.add(LessonIndexEntry(
        lessonId: id,
        topicId: e['topicId'] as String,
        stage: e['stage'] as String,
        structureAsset: e['structureAsset'] as String,
        textAssets: Map.unmodifiable(texts),
        assessment: assessment,
        capabilities: e['capabilities'],
      ));
    }
    return List.unmodifiable(entries);
  }

  Future<List<LessonIndexEntry>> lessonsFor({
    required String topicId,
    required String stage,
  }) async =>
      [
        for (final e in await index())
          if (e.topicId == topicId && e.stage == stage) e,
      ];

  /// The text locale tag used for [locale]: exact match, then the same
  /// language, then [fallbackLocale].
  static String resolveTextLocale(LessonIndexEntry entry, Locale locale) {
    final tag = locale.countryCode == null || locale.countryCode!.isEmpty
        ? locale.languageCode
        : '${locale.languageCode}-${locale.countryCode}';
    if (entry.textAssets.containsKey(tag)) return tag;
    final sameLanguage = entry.textAssets.keys
        .where((k) => k.split('-').first == locale.languageCode)
        .toList()
      ..sort();
    if (sameLanguage.isNotEmpty) return sameLanguage.first;
    return fallbackLocale;
  }

  Future<Lesson> load(String lessonId, Locale locale) async {
    final entry = (await index()).firstWhere(
      (e) => e.lessonId == lessonId,
      orElse: () => throw ArgumentError('Unknown lesson "$lessonId".'),
    );
    final textLocale = resolveTextLocale(entry, locale);
    return _lessons['$lessonId|$textLocale'] ??= () async {
      final structure =
          jsonDecode(await _bundle.loadString(entry.structureAsset))
              as Map<String, dynamic>;
      final text =
          jsonDecode(await _bundle.loadString(entry.textAssets[textLocale]!))
              as Map<String, dynamic>;
      final lesson = Lesson.bind(structure, text);
      if (lesson.topicId != entry.topicId || lesson.stage != entry.stage) {
        throw FormatException(
            'Lesson $lessonId: index mapping disagrees with its structure.');
      }
      final a = entry.assessment;
      if (a == null) return lesson;
      // The pack's text follows the lesson's text locale where it exists,
      // otherwise the fallback, so the two never mix languages silently.
      final packLocale = a.textAssets.containsKey(lesson.locale)
          ? lesson.locale
          : fallbackLocale;
      final packStructure =
          jsonDecode(await _bundle.loadString(a.structureAsset))
              as Map<String, dynamic>;
      final packText =
          jsonDecode(await _bundle.loadString(a.textAssets[packLocale]!))
              as Map<String, dynamic>;
      // Policy 3 packs name a reasoning-structure registry (LC-2R.A).
      final registryAsset = LessonAssessmentPack.registryAssetOf(packStructure);
      final registry = registryAsset == null
          ? null
          : ReasoningStructureRegistry.bind(
              jsonDecode(await _bundle.loadString(registryAsset))
                  as Map<String, dynamic>,
              {for (final o in lesson.objectives) o.id},
            );
      final pack = LessonAssessmentPack.bind(packStructure, packText, lesson,
          registry: registry);
      if (pack.packId != a.packId) {
        throw FormatException(
            'Lesson $lessonId: index names pack "${a.packId}", '
            'asset is "${pack.packId}".');
      }
      return lesson.withAssessment(pack);
    }();
  }

  /// Test isolation only.
  void resetForTests() {
    _index = null;
    _lessons.clear();
  }
}
