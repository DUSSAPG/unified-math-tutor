import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';

import '../models/lesson/lesson.dart';

/// One row of `assets/lessons/index.json`.
class LessonIndexEntry {
  const LessonIndexEntry({
    required this.lessonId,
    required this.topicId,
    required this.stage,
    required this.structureAsset,
    required this.textAssets,
  });

  final String lessonId;
  final String topicId;
  final String stage;
  final String structureAsset;

  /// Locale tag (e.g. `en-GB`) → text asset path.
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
      entries.add(LessonIndexEntry(
        lessonId: id,
        topicId: e['topicId'] as String,
        stage: e['stage'] as String,
        structureAsset: e['structureAsset'] as String,
        textAssets: Map.unmodifiable(texts),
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
      return lesson;
    }();
  }

  /// Test isolation only.
  void resetForTests() {
    _index = null;
    _lessons.clear();
  }
}
