import 'dart:convert';

import '../../core/practice_topic_mapping.dart' show canonicalTopicIds;
import '../../models/continue_learning_checkpoint.dart';
import '../../models/practice_session_restoration_payload.dart';
import 'parent_guide_mapping.dart';
import 'parent_maths_help_catalog.dart';

enum ParentEvidenceState {
  active,
  completed,
  stale,
  ambiguous,
  unavailable,
  missing,
  unsupported,
}

/// A transient, immutable read model. Never persisted as learner progress.
/// Synthetic IDs are a developer convention, not authenticated ownership.
bool isParentSupportSyntheticProfile(String id) =>
    RegExp(r'^synthetic-[a-zA-Z0-9_-]+$').hasMatch(id) ||
    const {'parent03_ada', 'parent03_ben'}.contains(id);

class ParentSupportRecommendation {
  const ParentSupportRecommendation._({
    required this.learnerId,
    required this.state,
    required this.explanation,
    this.source,
    this.sessionId,
    this.stageId,
    this.topicId,
    this.evidenceAtUtc,
    this.guideId,
  });

  static const schema = 'mi-parent-support/v1';
  static const staleAfter = Duration(days: 30);
  final String learnerId;
  final ParentEvidenceState state;
  final String explanation;
  final String? source, sessionId, stageId, topicId, guideId;
  final DateTime? evidenceAtUtc;

  Map<String, Object?> toJson() => Map.unmodifiable({
        'schemaVersion': schema,
        'learnerProfileId': learnerId,
        'state': state.name,
        'source': source,
        'sessionId': sessionId,
        'stageId': stageId,
        'topicId': topicId,
        'evidenceAtUtc': evidenceAtUtc?.toUtc().toIso8601String(),
        'guideId': guideId,
        'explanation': explanation,
        'contentStatus': 'development_only_original_draft',
        'educatorReview': 'pending',
        'stageReview': 'pending',
        'mathematicalReview': topicId == 'geometry_measures'
            ? 'arithmetic_only_broader_review_pending'
            : 'worked_example_checks_only',
      });

  static ParentSupportRecommendation unavailable(String learnerId) =>
      ParentSupportRecommendation._(
        learnerId: learnerId,
        state: ParentEvidenceState.unavailable,
        explanation: 'Personalised support is available only for explicitly '
            'selected synthetic developer profiles. No family ownership is verified.',
      );
}

/// Pure projection of a single explicit profile's existing wire records.
/// [packRecords] must come from the checkpoint's exact stage registry entry.
/// No resume service, migration, quarantine, answer write or fuzzy label lookup.
/// MI-PARENT-11A: [committedPracticeSessionIds] are this profile's session IDs
/// with a committed practice-history completion (see
/// [parentCommittedPracticeSessionIds]); [practiceHistoryReadable] is false
/// when that history could not be decoded.
ParentSupportRecommendation recommendParentSupport({
  required String learnerId,
  required DateTime nowUtc,
  required String? checkpoint,
  required List<String> records,
  required Map<String, String> lessonTopics,
  required Map<String, String> lessonStages,
  required Map<String, int> lessonVersions,
  List<Map<String, dynamic>>? packRecords,
  Set<String> committedPracticeSessionIds = const {},
  bool practiceHistoryReadable = true,
}) {
  if (!isParentSupportSyntheticProfile(learnerId)) {
    return ParentSupportRecommendation.unavailable(learnerId);
  }
  final scope = 'learner:$learnerId';
  final now = nowUtc.toUtc();
  ParentSupportRecommendation result(ParentEvidenceState state, String why,
          {_Evidence? evidence, String? guideId}) =>
      ParentSupportRecommendation._(
          learnerId: learnerId,
          state: state,
          explanation: why,
          source: evidence?.source,
          sessionId: evidence?.session,
          stageId: evidence?.stage,
          topicId: evidence?.topic,
          evidenceAtUtc: evidence?.time,
          guideId: guideId);

  ParentSupportRecommendation match(_Evidence e) {
    if (e.time.isAfter(now)) {
      return result(ParentEvidenceState.unavailable,
          'The evidence is dated in the future. No topic is recommended.',
          evidence: e);
    }
    if (now.difference(e.time) > ParentSupportRecommendation.staleAfter) {
      return result(
          ParentEvidenceState.stale,
          'This record is over 30 days old. It cannot establish what is being '
          'practised now. No personalised guide is selected.',
          evidence: e);
    }
    final guides = parentMathsHelp
        .where((g) => g.topicId == e.topic && g.stageId == e.stage)
        .toList();
    if (guides.length != 1) {
      return result(
          ParentEvidenceState.unsupported,
          'The recorded topic and stage have no compatible parent guide. '
          'A similarly named topic or another stage is not substituted.',
          evidence: e);
    }
    // MI-PARENT-08: topic and stage are necessary, not sufficient.
    final mapping = parentGuideMappingFor(guides.single.id);
    if (mapping == null) {
      return result(
          ParentEvidenceState.unsupported,
          'The parent guide for this topic is browse-only: it does not teach '
          'what this practice covers. No personalised guide is selected.',
          evidence: e);
    }
    final covered = e.active
        ? e.subtopics.isNotEmpty &&
            e.subtopics.every(mapping.practiceSubtopics.contains)
        : mapping.lessonIds.contains(e.lessonId);
    if (!covered) {
      return result(
          ParentEvidenceState.unsupported,
          e.active
              ? 'This practice covers part of the topic that the parent guide '
                  'does not teach. No personalised guide is selected.'
              : 'This lesson is not one the parent guide is mapped to. No '
                  'personalised guide is selected.',
          evidence: e);
    }
    return result(
        e.active ? ParentEvidenceState.active : ParentEvidenceState.completed,
        e.active
            ? 'An unfinished practice session for this selected synthetic learner '
                'has the same topic and stage IDs as this optional guide. '
                'Its question IDs and topic tags resolve in the current stage pack.'
            : 'The most recent valid completed lesson practice for this selected '
                'synthetic learner has the same topic and stage IDs as this '
                'optional guide. Its lesson content version matches the current catalogue.',
        evidence: e,
        guideId: guides.single.id);
  }

  ParentSupportRecommendation? activeFailure;
  if (checkpoint != null) {
    try {
      final raw = jsonDecode(checkpoint);
      final c = ContinueLearningCheckpoint.tryDecode(raw);
      if (c == null ||
          c.learnerScopeId != scope ||
          raw['schemaVersion'] is! int ||
          _utcTimestamp(raw['startedAtUtc']) == null ||
          _utcTimestamp(raw['updatedAtUtc']) == null ||
          c.updatedAtUtc.isBefore(c.startedAtUtc) ||
          c.updatedAtUtc.isAfter(now)) {
        return result(
            ParentEvidenceState.unavailable,
            'The unfinished record is corrupted, incompatible or belongs to '
            'another profile. It was not changed.');
      }
      // MI-PARENT-11A: every step count up to the total is classified here,
      // so a saved checkpoint can never fall through to older history by
      // omission. Only a checkpoint over 30 days old may yield to completions.
      final payload =
          PracticeSessionRestorationPayload.tryDecode(c.restorationPayload);
      if (payload == null ||
          payload.questionIds.length != c.totalSteps ||
          payload.selectedIndices.length != c.currentStep ||
          payload.questionIds.toSet().length != payload.questionIds.length) {
        return result(
            ParentEvidenceState.unavailable,
            'The unfinished record has invalid or duplicate question references. '
            'It was not changed.');
      }
      final e = _Evidence('continue_learning_checkpoint_v1', c.checkpointId,
          c.curriculumLevel, c.topicId, c.updatedAtUtc, true);
      final fresh = now.difference(c.updatedAtUtc) <=
          ParentSupportRecommendation.staleAfter;
      // At the final step, PR #16 saves the last answer with its feedback
      // showing (answerChecked) before committing completion to practice
      // history and clearing the checkpoint. Only history can distinguish an
      // unfinished final question from a committed but uncleared completion.
      // Resumable sessions cannot complete before the final step.
      final finalStep = c.currentStep == c.totalSteps;
      if (finalStep && !practiceHistoryReadable) {
        if (fresh) {
          return result(
              ParentEvidenceState.unavailable,
              'Practice history cannot be read, so it cannot be established '
              'whether this saved session was completed. No guide is selected '
              'and no older topic is substituted.',
              evidence: e);
        }
        activeFailure = match(e);
      } else if (finalStep &&
          committedPracticeSessionIds.contains(c.checkpointId)) {
        // Completion was committed but the checkpoint was not yet cleared.
        // It is not unfinished practice: treat it exactly as the cleared
        // checkpoint that Home and the resolver already treat it as.
      } else if (finalStep && !payload.answerChecked) {
        if (fresh) {
          return result(
              ParentEvidenceState.unavailable,
              'Every answer in the saved session is recorded, but its completion '
              'was not committed and no feedback is showing. It is neither '
              'resumable nor completed, so no guide is selected and no older '
              'topic is substituted.',
              evidence: e);
        }
        activeFailure = match(e);
      } else if (!fresh) {
        activeFailure = match(e);
      } else if (!const {'KS2', 'KS3', 'KS4', 'KS5'}
              .contains(c.curriculumLevel) ||
          c.contentVersion != c.curriculumLevel.toLowerCase() ||
          c.topicId == null ||
          !canonicalTopicIds.contains(c.topicId)) {
        return result(
            ParentEvidenceState.unsupported,
            'The unfinished session has no supported exact topic/stage '
            'coordinate. No topic is inferred from labels or an unfiltered '
            'session, and no older topic is substituted.',
            evidence: e);
      } else if (packRecords == null) {
        return result(
            ParentEvidenceState.unavailable,
            'Current practice content is unavailable. The unfinished record '
            'was preserved without attempting to resume it, and no older '
            'topic is substituted.',
            evidence: e);
      } else {
        final byId = <String, List<Map<String, dynamic>>>{};
        for (final row in packRecords) {
          if (row['id'] is String) {
            byId.putIfAbsent(row['id'] as String, () => []).add(row);
          }
        }
        for (var i = 0; i < payload.questionIds.length; i++) {
          final rows = byId[payload.questionIds[i]];
          if (rows == null || rows.length != 1) {
            return result(
                rows == null
                    ? ParentEvidenceState.unavailable
                    : ParentEvidenceState.ambiguous,
                'A saved question reference is missing or duplicated in current '
                'content. No guide is selected and no record was changed.',
                evidence: e);
          }
          final row = rows.single;
          final options = row['options'];
          final correctIndex = row['correct_index'] ?? row['answer_index'];
          if (row['stage'] != c.curriculumLevel ||
              row['topicId'] != c.topicId ||
              options is! List ||
              options.isEmpty ||
              options.any((o) => o is! String) ||
              correctIndex is! int ||
              correctIndex < 0 ||
              correctIndex >= options.length ||
              (i < payload.selectedIndices.length &&
                  payload.selectedIndices[i] >= options.length)) {
            return result(
                ParentEvidenceState.ambiguous,
                'Saved practice and current content do not agree on one topic '
                'or a valid saved answer index. No guide is selected.',
                evidence: e);
          }
        }
        final matched = match(_Evidence(
            e.source, e.session, e.stage, e.topic, e.time, true, subtopics: {
          for (final id in payload.questionIds)
            byId[id]!.single['subtopicId'] as String?
        }));
        if (matched.state != ParentEvidenceState.stale) return matched;
        activeFailure = matched;
      }
    } catch (_) {
      return result(ParentEvidenceState.unavailable,
          'The unfinished record cannot be read safely. It was not changed.');
    }
  }

  final completed = <String, Map<String, dynamic>>{};
  final fingerprints = <String, String>{};
  var unavailable = false;
  for (final raw in records) {
    try {
      final value = jsonDecode(raw);
      if (value is! Map<String, dynamic> || value['learnerScopeId'] != scope) {
        unavailable = true;
        continue;
      }
      if (value['type'] != 'practice_session_completed') continue;
      final id = value['sessionInstanceId'];
      final time = _utcTimestamp(value['timestamp']);
      final count = value['questionCount'];
      final correct = value['correctCount'];
      if (value['schemaVersion'] is! int ||
          value['schemaVersion'] != 1 ||
          id is! String ||
          id.trim().isEmpty ||
          value['lessonId'] is! String ||
          value['contentVersion'] is! int ||
          time == null ||
          time.isAfter(now) ||
          count is! int ||
          count < 1 ||
          correct is! int ||
          correct < 0 ||
          correct > count ||
          value['setId'] is! String ||
          (value['setId'] as String).isEmpty ||
          value['sessionIndex'] is! int ||
          (value['sessionIndex'] as int) < 0) {
        unavailable = true;
        continue;
      }
      final fingerprint = jsonEncode(Map.fromEntries(
          value.entries.toList()..sort((a, b) => a.key.compareTo(b.key))));
      if (fingerprints.containsKey(id) && fingerprints[id] != fingerprint) {
        return result(
            ParentEvidenceState.ambiguous,
            'Conflicting completed records share a session ID. No personalised '
            'guide is selected; all learner records are preserved.');
      }
      fingerprints[id] = fingerprint;
      completed[id] = value;
    } catch (_) {
      unavailable = true;
    }
  }
  // Do not choose an older completion when a damaged record could be newer.
  if (unavailable) {
    return activeFailure ??
        result(
            ParentEvidenceState.unavailable,
            'Some scoped records are corrupted, unowned, undated or unsupported. '
            'The latest completed practice cannot be established safely.');
  }
  if (completed.isEmpty) {
    return activeFailure ??
        result(
            ParentEvidenceState.missing,
            'No usable unfinished session or dated completed lesson practice with '
            'a session ID is recorded for this synthetic learner.');
  }
  final recent = completed.values.toList()
    ..sort((a, b) => _utcTimestamp(b['timestamp'])!
        .compareTo(_utcTimestamp(a['timestamp'])!));
  if (recent.length > 1 &&
      _utcTimestamp(recent[0]['timestamp']) ==
          _utcTimestamp(recent[1]['timestamp'])) {
    return result(
        ParentEvidenceState.ambiguous,
        'More than one completed session has the latest timestamp. '
        'No ordering or personalised topic is guessed.');
  }
  final latest = recent.first;
  final lesson = latest['lessonId'];
  final topic = lessonTopics[lesson];
  final stage = lessonStages[lesson];
  if (topic == null ||
      !canonicalTopicIds.contains(topic) ||
      stage == null ||
      lessonVersions[lesson] != latest['contentVersion']) {
    return activeFailure ??
        result(
            ParentEvidenceState.unsupported,
            'The latest completed session cannot be bound to a current lesson '
            'topic, stage and content version. No older topic is substituted.');
  }
  return match(_Evidence(
      'lesson_evidence_v1',
      latest['sessionInstanceId'] as String,
      stage,
      topic,
      _utcTimestamp(latest['timestamp'])!,
      false,
      lessonId: lesson as String));
}

/// MI-PARENT-11A: session IDs with a committed completion in the raw
/// `practice_session_history` value, for exactly [learnerScopeId]. Entries of
/// other profiles and legacy entries without both IDs are ignored. Returns
/// `null` when the value cannot be decoded (completion status unknown).
/// Read-only; never repairs or rewrites the history.
Set<String>? parentCommittedPracticeSessionIds(
    String? rawHistory, String learnerScopeId) {
  if (rawHistory == null) return <String>{};
  try {
    final list = jsonDecode(rawHistory);
    if (list is! List) return null;
    final ids = <String>{};
    for (final entry in list) {
      if (entry is! Map) return null;
      final id = entry['sessionId'];
      if (entry['learnerScopeId'] == learnerScopeId &&
          id is String &&
          id.isNotEmpty) {
        ids.add(id);
      }
    }
    return ids;
  } catch (_) {
    return null;
  }
}

DateTime? _utcTimestamp(Object? value) {
  if (value is! String) {
    return null;
  }
  final match = RegExp(
          r'^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2}):(\d{2})(?:\.\d{1,6})?(Z|[+-]\d{2}:\d{2})$')
      .firstMatch(value);
  if (match == null) {
    return null;
  }
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  if (month < 1 ||
      month > 12 ||
      day < 1 ||
      day > DateTime.utc(year, month + 1, 0).day ||
      int.parse(match[4]!) > 23 ||
      int.parse(match[5]!) > 59 ||
      int.parse(match[6]!) > 59) {
    return null;
  }
  final zone = match[7]!;
  if (zone != 'Z' &&
      (int.parse(zone.substring(1, 3)) > 23 ||
          int.parse(zone.substring(4, 6)) > 59)) {
    return null;
  }
  return DateTime.tryParse(value)?.toUtc();
}

class _Evidence {
  const _Evidence(
      this.source, this.session, this.stage, this.topic, this.time, this.active,
      {this.subtopics = const {}, this.lessonId});
  final String source, session, stage;
  final String? topic;
  final DateTime time;
  final bool active;

  /// MI-PARENT-08: `subtopicId` of every saved question (unfinished only).
  final Set<String?> subtopics;

  /// MI-PARENT-08: lesson of a completed session.
  final String? lessonId;
}
