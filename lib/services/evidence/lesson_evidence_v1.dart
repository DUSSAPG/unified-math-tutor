/// Objective-evidence policy 1: the LC-1R rule at `a2f4753`, restored as a
/// pure function (LC-2R decision D-14). Immutable: it exists so the
/// recalculation notice can say what a learner's earlier status was.
///
/// Every answer to the lesson's practice objective counts, whatever was
/// answered. Threshold: at least 5 distinct items right and at least 4 of
/// the last 5 answers right. LC-1R's own state names map onto today's:
/// no evidence -> [ObjectiveEvidenceState.notAssessed], practice attempted
/// -> [ObjectiveEvidenceState.attempted], below threshold ->
/// [ObjectiveEvidenceState.developing].
library;

import '../../models/lesson/lesson.dart';
import '../../models/lesson/lesson_capabilities.dart';
import '../lesson_objective_evidence.dart' show ObjectiveEvidenceState;

abstract final class LessonEvidencePolicy1 {
  static const version = 1;
  static const minDistinctCorrect = 5;
  static const recentWindow = 5;
  static const minRecentCorrect = 4;

  static ObjectiveEvidenceState evaluate({
    required Lesson lesson,
    required String objectiveId,
    required Iterable<Map<String, dynamic>> records,
  }) {
    // LC-1R assessed only the practice set's own objective.
    if (lesson.practice?.objectiveId != objectiveId) {
      return ObjectiveEvidenceState.notAssessed;
    }
    final answers = [
      for (final r in records)
        if (r['type'] == 'question_answered' &&
            isLessonAnswerRecordSupported(r) &&
            r['lessonId'] == lesson.lessonId &&
            r['objectiveId'] == objectiveId)
          r,
    ];
    if (answers.isEmpty) return ObjectiveEvidenceState.notAssessed;
    if (answers.length < recentWindow) return ObjectiveEvidenceState.attempted;
    final distinctCorrect = {
      for (final a in answers)
        if (a['result'] == 'correct') a['contentRef'],
    }.length;
    final recent = answers.sublist(answers.length - recentWindow);
    final recentCorrect = recent.where((a) => a['result'] == 'correct').length;
    return distinctCorrect >= minDistinctCorrect &&
            recentCorrect >= minRecentCorrect
        ? ObjectiveEvidenceState.thresholdMet
        : ObjectiveEvidenceState.developing;
  }
}
