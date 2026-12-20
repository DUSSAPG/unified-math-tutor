import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/continue_learning_checkpoint.dart';
import '../../services/learner_scope_resolver.dart';
import '../../services/lesson_catalog_service.dart';
import '../../core/config/build_flags.dart';
import '../../services/jsonl_pack_loader.dart';
import '../../services/pack_registry_service.dart';
import 'parent_support.dart';

/// Read-only projection of existing storage, never device-wide legacy history.
class ParentProgressSnapshot {
  const ParentProgressSnapshot({
    required this.learnerId,
    this.completedSessions = 0,
    this.answered = 0,
    this.correct = 0,
    this.topics = const [],
    this.topicStages = const {},
    this.days = const {},
    this.unfinished,
    this.incompleteRecords = false,
    this.support,
  });

  final String learnerId;
  final ParentSupportRecommendation? support;
  final int completedSessions;
  final int answered;
  final int correct;
  final List<String> topics;

  /// Canonical topic -> stages supported by current-version scoped lesson records.
  /// No mastery, objective coverage or inferred need is represented.
  final Map<String, List<String>> topicStages;

  /// UTC date -> [recorded answers, recorded correct answers]. No ability trend.
  final Map<String, List<int>> days;
  final ContinueLearningCheckpoint? unfinished;
  final bool incompleteRecords;
}

abstract interface class ParentProgressSource {
  Future<ParentProgressSnapshot> load(String learnerId);
}

class LocalParentProgressSource implements ParentProgressSource {
  LocalParentProgressSource({this.clock});
  final DateTime Function()? clock;
  @override
  Future<ParentProgressSnapshot> load(String learnerId) async {
    final prefs = await SharedPreferences.getInstance();
    final scope = LearnerScopeId.learnerProfile(learnerId).value;
    // Freeze this explicit scope before asynchronous content reads.
    final records = List<String>.of(
        prefs.getStringList('lesson_evidence_v1_$scope') ?? const []);
    final checkpoint =
        prefs.getString('continue_learning_checkpoint_v1_$scope');
    // MI-PARENT-11A: only this profile's committed session IDs are read from
    // the shared practice history, to tell a committed completion from an
    // unfinished checkpoint. Its answers and counts are never projected.
    final committed = parentCommittedPracticeSessionIds(
        prefs.getString('practice_session_history'), scope);
    final index = await LessonCatalogService.instance.index();
    final versions = <String, int>{};
    for (final entry in index) {
      try {
        final lesson = await LessonCatalogService.instance
            .load(entry.lessonId, const Locale('en', 'GB'));
        versions[entry.lessonId] = lesson.contentVersion;
      } catch (_) {
        // An unavailable lesson may not create a guide association. Existing
        // read-only count projection still follows its established contract.
      }
    }
    final topics = {for (final entry in index) entry.lessonId: entry.topicId};
    final stages = {for (final entry in index) entry.lessonId: entry.stage};
    List<Map<String, dynamic>>? packRecords;
    final supportAllowed = BuildFlags.parentIntelligencePilot &&
        isParentSupportSyntheticProfile(learnerId);
    if (supportAllowed && checkpoint != null) {
      try {
        final parsed =
            ContinueLearningCheckpoint.tryDecode(jsonDecode(checkpoint));
        if (parsed != null &&
            parsed.learnerScopeId == scope &&
            PackRegistryService.practiceStages
                .contains(parsed.curriculumLevel)) {
          final pack = await PackRegistryService.instance
              .forStage(parsed.curriculumLevel);
          packRecords = await JsonlPackLoader.instance.load(pack);
          final ids = parsed.restorationPayload['questionIds'];
          if (ids is List &&
              JsonlPackLoader.instance
                  .quarantineFor(pack.path)
                  .any((d) => ids.contains(d.rawId))) {
            packRecords = null;
          }
        }
      } catch (_) {
        // Preserve the checkpoint. Never invoke resume/init/quarantine services.
      }
    }
    final support = supportAllowed
        ? recommendParentSupport(
            learnerId: learnerId,
            nowUtc: (clock ?? DateTime.now)().toUtc(),
            records: records,
            checkpoint: checkpoint,
            lessonTopics: topics,
            lessonStages: stages,
            lessonVersions: versions,
            packRecords: packRecords,
            committedPracticeSessionIds: committed ?? const {},
            practiceHistoryReadable: committed != null,
          )
        : ParentSupportRecommendation.unavailable(learnerId);
    return projectParentProgress(
      learnerId: learnerId,
      support: support,
      records: records,
      checkpoint: checkpoint,
      lessonTopics: {for (final entry in index) entry.lessonId: entry.topicId},
      lessonStages: {for (final entry in index) entry.lessonId: entry.stage},
      lessonVersions: versions,
      committedPracticeSessionIds: committed ?? const {},
    );
  }
}

const _topicNames = {
  'number_place_value': 'Number and place value',
  'fractions': 'Fractions',
  'decimals': 'Decimals',
  'percentages': 'Percentages',
  'ratio_proportion': 'Ratio and proportion',
  'algebra': 'Algebra',
  'geometry_measures': 'Geometry and measures',
  'probability': 'Probability',
  'statistics': 'Statistics',
};

/// MI-PARENT-07: parent-facing topic name; unknown IDs are never guessed.
String parentTopicLabel(String? topicId) =>
    _topicNames[topicId] ?? 'an unrecognised topic';

ParentProgressSnapshot projectParentProgress({
  required String learnerId,
  required List<String> records,
  required String? checkpoint,
  required Map<String, String> lessonTopics,
  Map<String, String> lessonStages = const {},
  Map<String, int> lessonVersions = const {},
  ParentSupportRecommendation? support,
  Set<String> committedPracticeSessionIds = const {},
}) {
  if (learnerId.trim().isEmpty) throw const FormatException('Missing learner');
  final scope = LearnerScopeId.learnerProfile(learnerId).value;
  final answers = <String, Map<String, dynamic>>{};
  final completions = <String, Map<String, dynamic>>{};
  final conflicts = <String>{};
  var incomplete = false;
  for (final raw in records) {
    try {
      final value = jsonDecode(raw);
      if (value is! Map<String, dynamic> ||
          value['schemaVersion'] is! int ||
          value['schemaVersion'] != 1 ||
          value['learnerScopeId'] != scope ||
          value['lessonId'] is! String ||
          (value['lessonId'] as String).isEmpty ||
          value['contentVersion'] is! int ||
          (value['contentVersion'] as int) < 1 ||
          value['timestamp'] is! String ||
          DateTime.tryParse(value['timestamp'] as String) == null) {
        incomplete = true;
        continue;
      }
      final type = value['type'];
      if (type != 'question_answered' && type != 'practice_session_completed') {
        continue;
      }
      final session = value['sessionInstanceId'];
      if (session != null && (session is! String || session.isEmpty)) {
        incomplete = true;
        continue;
      }
      if (type == 'question_answered') {
        if (value['contentRef'] is! String ||
            (value['contentRef'] as String).isEmpty ||
            !['correct', 'incorrect'].contains(value['result'])) {
          incomplete = true;
          continue;
        }
      } else {
        final count = value['questionCount'];
        final correct = value['correctCount'];
        if (count is! int ||
            count < 1 ||
            correct is! int ||
            correct < 0 ||
            correct > count) {
          incomplete = true;
          continue;
        }
      }
      // Canonicalize legacy maps for replay deduplication without inventing IDs.
      final sorted = Map.fromEntries(
          value.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
      final key = session == null
          ? jsonEncode(sorted)
          : jsonEncode([
              type,
              value['lessonId'],
              value['contentVersion'],
              session,
              if (type == 'question_answered') value['contentRef']
            ]);
      final target = type == 'question_answered' ? answers : completions;
      final previous = target[key];
      if (previous != null &&
          (previous['result'] != value['result'] ||
              previous['correctCount'] != value['correctCount'] ||
              previous['questionCount'] != value['questionCount'])) {
        conflicts.add(key);
        incomplete = true;
      } else {
        target.putIfAbsent(key, () => value);
      }
    } catch (_) {
      incomplete = true;
    }
  }
  for (final key in conflicts) {
    answers.remove(key);
    completions.remove(key);
  }
  final recent = [...answers.values, ...completions.values]..sort((a, b) =>
      DateTime.parse(b['timestamp'] as String)
          .compareTo(DateTime.parse(a['timestamp'] as String)));
  final topics = <String>{};
  final topicStages = <String, Set<String>>{};
  for (final record in recent) {
    final label = _topicNames[lessonTopics[record['lessonId']]];
    if (label != null) topics.add(label);
    final id = record['lessonId'];
    final topicId = lessonTopics[id];
    final stage = lessonStages[id];
    if (topicId != null &&
        _topicNames.containsKey(topicId) &&
        const {'KS2', 'KS3', 'KS4', 'KS5'}.contains(stage) &&
        lessonVersions[id] == record['contentVersion']) {
      topicStages.putIfAbsent(topicId, () => <String>{}).add(stage!);
    }
  }
  final days = <String, List<int>>{};
  for (final record in answers.values) {
    final date = DateTime.parse(record['timestamp'] as String)
        .toUtc()
        .toIso8601String()
        .substring(0, 10);
    final counts = days.putIfAbsent(date, () => [0, 0]);
    counts[0]++;
    if (record['result'] == 'correct') counts[1]++;
  }
  ContinueLearningCheckpoint? unfinished;
  if (checkpoint != null) {
    try {
      final parsed =
          ContinueLearningCheckpoint.tryDecode(jsonDecode(checkpoint));
      if (parsed != null && parsed.learnerScopeId == scope) {
        // MI-PARENT-11A: a committed completion is not unfinished practice.
        if (parsed.currentStep != parsed.totalSteps ||
            !committedPracticeSessionIds.contains(parsed.checkpointId)) {
          unfinished = parsed;
        }
      } else {
        incomplete = true;
      }
    } catch (_) {
      incomplete = true;
    }
  }
  return ParentProgressSnapshot(
    learnerId: learnerId,
    support: support,
    completedSessions: completions.length,
    answered: answers.length,
    correct: answers.values.where((a) => a['result'] == 'correct').length,
    topics: List.unmodifiable(topics),
    topicStages: Map.unmodifiable(topicStages.map(
        (k, v) => MapEntry(k, List<String>.unmodifiable(v.toList()..sort())))),
    days: Map.unmodifiable(days),
    unfinished: unfinished,
    incompleteRecords: incomplete,
  );
}

/// Selection and request generation are independent: A -> B -> A cannot revive
/// the first A response. Previous records disappear before starting any I/O.
class ParentProgressController extends ChangeNotifier {
  ParentProgressController(this.source);
  final ParentProgressSource source;
  String? learnerId;
  ParentProgressSnapshot? snapshot;
  bool loading = false;
  bool failed = false;
  int _generation = 0;
  bool _disposed = false;

  Future<void> select(String? id) async {
    final generation = ++_generation;
    learnerId = id;
    snapshot = null;
    failed = false;
    loading = id != null;
    notifyListeners();
    if (id == null) return;
    try {
      final result = await source.load(id);
      if (_disposed || generation != _generation) return;
      if (result.learnerId != id) throw const FormatException('Scope mismatch');
      snapshot = result;
    } catch (_) {
      if (_disposed || generation != _generation) return;
      failed = true;
    }
    if (_disposed || generation != _generation) return;
    loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
