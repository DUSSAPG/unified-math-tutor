// MI-CURR-04 Phase 5: the adapter contract for a later connection to the
// verified mathematics engine. Contract only: nothing implements
// [CandidateEngineAdapter] in this product, nothing calls it, and the engine
// is neither imported nor activated.
//
// The eligibility rule is the part that is fixed now: a candidate may be
// offered to an engine only once it is mathematically verified, educator
// approved, curriculum bound and its answer shape is supported by that
// engine. Every v1 candidate is refused because educator review is pending.
import 'candidate_lesson_bank.dart';

enum CandidateEngineRefusal {
  educatorReviewPending,
  curriculumBindingMissing,
  notApprovedForLearners,
  answerShapeUnsupported,
}

/// What a future engine adapter must provide.
abstract interface class CandidateEngineAdapter {
  /// Answer shapes this engine can check exactly (no floating point).
  Set<CandidateAnswerShape> get supportedAnswerShapes;
}

/// Every reason [item] may not be handed to [engine]; empty means eligible.
List<CandidateEngineRefusal> candidateEngineRefusals(
    CandidateItem item, CandidateEngineAdapter engine) {
  return [
    if (item.educatorReview == EducatorReviewStatus.pending ||
        !item.educatorApproved)
      CandidateEngineRefusal.educatorReviewPending,
    if (!item.hasCurriculumBinding)
      CandidateEngineRefusal.curriculumBindingMissing,
    if (!item.approvedForLearners) CandidateEngineRefusal.notApprovedForLearners,
    if (!engine.supportedAnswerShapes.contains(item.answer.shape))
      CandidateEngineRefusal.answerShapeUnsupported,
  ];
}
