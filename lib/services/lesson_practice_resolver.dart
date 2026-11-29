import 'package:flutter_shared_models/question_item.dart';

import '../models/lesson/lesson.dart';
import 'practice_availability_resolver.dart';
import 'practice_pack_question_mapper.dart';

/// One playable lesson practice question: the lesson's own reference and
/// explanation, bound to the unchanged pack record it points at.
class LessonPracticeQuestion {
  const LessonPracticeQuestion({
    required this.item,
    required this.record,
    required this.question,
  });

  final LessonPracticeItem item;

  /// The pack record exactly as loaded (never modified).
  final Map<String, dynamic> record;

  /// Built by the same [questionFromPackJson] mapper practice sessions use,
  /// so options, the correct index and the stored topic are identical.
  final QuestionItem question;
}

/// The same marking rule `PracticeScreen` applies
/// (`attempt.selectedIndex == attempt.correctIndex`).
bool isLessonAnswerCorrect(QuestionItem question, int selectedIndex) =>
    selectedIndex == question.correctIndex;

/// Resolves a lesson's curated practice items against the live question
/// pack through [PracticeAvailabilityResolver] (the existing loader, with
/// its quarantine policy), rather than reading packs a second way.
class LessonPracticeResolver {
  const LessonPracticeResolver._();

  /// Every item whose source record is present and still matches the
  /// lesson's declared stage and topic, in session order. Items whose
  /// record is missing or re-tagged are left out, never substituted.
  static Future<List<LessonPracticeQuestion>> resolveSession(
    Lesson lesson,
    int sessionIndex,
  ) async {
    final practice = lesson.practice;
    final refs = practice.sessions[sessionIndex % practice.sessions.length];
    final outcome = await PracticeAvailabilityResolver.resolveTopicDrill(
      practice.sourceStage,
      practice.sourceTopicId,
    );
    if (outcome is! PracticeLoadReady) return const [];
    final byId = {
      for (final r in outcome.records)
        if (r['id'] is String) r['id'] as String: r,
    };
    final resolved = <LessonPracticeQuestion>[];
    for (final ref in refs) {
      final item = practice.itemFor(ref);
      final record = byId[item.sourceQuestionId];
      if (record == null ||
          record['stage'] != practice.sourceStage ||
          record['topicId'] != practice.sourceTopicId) {
        continue;
      }
      resolved.add(LessonPracticeQuestion(
        item: item,
        record: record,
        question: questionFromPackJson(record),
      ));
    }
    return resolved;
  }
}
