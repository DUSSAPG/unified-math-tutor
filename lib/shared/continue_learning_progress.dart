import 'package:flutter/foundation.dart';

import '../models/continue_learning_checkpoint.dart';
import '../models/continue_learning_summary.dart';

/// MI-PRODUCT-09 (OB-4): the only progress the Home "Continue Learning" card
/// may show, derived from real, stored evidence.
///
/// * Numerator [answered]: questions the learner has answered in their one
///   in-progress Practice session (the checkpoint's `currentStep`, which the
///   practice adapter saves as the index of the next unanswered question).
/// * Denominator [total]: the number of questions in that same session
///   (`totalSteps`).
///
/// It is session progress only: never topic completion, accuracy or streak,
/// and never mixed with them. With no resumable Practice session (or a
/// checkpoint whose counts are unusable) there is no progress: [fromSummary]
/// returns `null` and the card shows a truthful empty state instead.
@immutable
class ContinueLearningProgress {
  const ContinueLearningProgress._({
    required this.stage,
    required this.answered,
    required this.total,
  });

  /// The session's curriculum stage as stored, e.g. "KS3".
  final String stage;
  final int answered;
  final int total;

  /// `answered / total`, always within 0..1.
  double get fraction => answered / total;

  static ContinueLearningProgress? fromSummary(
      ContinueLearningSummary? summary) {
    if (summary == null) return null;
    if (summary.activityType != ContinueLearningActivityType.practiceSession) {
      return null;
    }
    final total = summary.totalSteps;
    if (total <= 0) return null;
    final step = summary.currentStep;
    if (step < 0 || step > total) return null;
    return ContinueLearningProgress._(
      stage: summary.curriculumLevel.toUpperCase(),
      answered: step,
      total: total,
    );
  }
}
