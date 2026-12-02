import 'package:flutter_shared_models/question_item.dart';

import '../models/lesson/lesson.dart';
import '../models/lesson/lesson_assessment.dart';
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

/// One question as the lesson practice screen plays it (LC-2): either a
/// referenced bank question (multiple choice, marked by
/// [isLessonAnswerCorrect]) or an original assessment item (multiple
/// choice or typed, marked by the item's own deterministic rules).
class LessonPracticeEntry {
  LessonPracticeEntry.bank(LessonPracticeQuestion q, this.objectiveId)
      : contentRef = q.item.contentRef,
        sourceQuestionId = q.item.sourceQuestionId,
        assessmentItem = null,
        bankQuestion = q,
        format = LessonAnswerFormat.multipleChoice,
        prompt = q.question.question,
        options = q.question.options,
        correctIndex = q.question.correctIndex,
        explanationSteps = q.item.explanationSteps,
        answerText = q.question.options[q.question.correctIndex],
        inputLabel = null,
        inputHint = null,
        invalidAnswerHint = null;

  LessonPracticeEntry.assessment(LessonAssessmentItem item)
      : contentRef = item.id,
        objectiveId = item.objectiveId,
        sourceQuestionId = null,
        assessmentItem = item,
        bankQuestion = null,
        format = item.format,
        prompt = item.prompt,
        // C-2: options in the item's fixed display order; correctIndex is
        // the display position, and marking maps back to the authored one.
        options = item.displayOptionLabels,
        correctIndex = item.displayCorrectIndex,
        explanationSteps = item.steps,
        answerText = item.answerText,
        inputLabel = item.inputLabel,
        inputHint = item.inputHint,
        invalidAnswerHint = item.invalidAnswerHint;

  final String contentRef;
  final String objectiveId;
  final String? sourceQuestionId;
  final LessonAssessmentItem? assessmentItem;
  final LessonPracticeQuestion? bankQuestion;
  final LessonAnswerFormat format;
  final String prompt;
  final List<String> options;
  final int? correctIndex;
  final List<String> explanationSteps;
  final String answerText;
  final String? inputLabel;

  /// Item-specific typed-field helper and error text (R-8); null means
  /// the app's generic copy.
  final String? inputHint;
  final String? invalidAnswerHint;

  bool get isTyped => format.isConstructedResponse;

  /// Whether the typed answer may include a unit word or currency symbol,
  /// which a numeric keypad cannot type.
  bool get acceptsUnitOrCurrency =>
      (assessmentItem?.acceptedUnits.isNotEmpty ?? false) ||
      assessmentItem?.currency != null;

  LessonAnswerOutcome markChoice(int index) {
    final bank = bankQuestion;
    if (bank != null) {
      return isLessonAnswerCorrect(bank.question, index)
          ? LessonAnswerOutcome.correct
          : LessonAnswerOutcome.incorrect;
    }
    return assessmentItem!.markDisplayedChoice(index);
  }

  LessonAnswerOutcome markTyped(String input) =>
      markTypedDetailed(input).outcome;

  /// The letter a signed answer may be prefixed with (`x = −5`), or null
  /// (LC-3.1 `check.variable`).
  String? get variable => assessmentItem?.check['variable'] as String?;

  /// [markTyped] with the input-contract-2 detail (LC-2R.C, C-4).
  LessonTypedMark markTypedDetailed(String input) =>
      assessmentItem?.markTypedDetailed(input) ??
      const LessonTypedMark(LessonAnswerOutcome.invalid);
}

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
    if (practice == null || practice.sessions.isEmpty) return const [];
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

  /// The playable entries of `lesson.practiceSessions[sessionIndex]`.
  /// Assessment sessions need no I/O; bank sessions go through
  /// [resolveSession] unchanged.
  static Future<List<LessonPracticeEntry>> resolveEntries(
    Lesson lesson,
    int sessionIndex,
  ) async {
    final sessions = lesson.practiceSessions;
    final session = sessions[sessionIndex % sessions.length];
    if (session.isAssessment) {
      final pack = lesson.assessment!;
      return [
        for (final ref in session.refs)
          LessonPracticeEntry.assessment(pack.item(ref)!),
      ];
    }
    final questions = await resolveSession(lesson, session.setSessionIndex);
    return [
      for (final q in questions)
        LessonPracticeEntry.bank(q, lesson.practice!.objectiveId),
    ];
  }
}
