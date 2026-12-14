// MI-PRODUCT-01 Phase 5: the boundary between curriculum practice and a
// verified tutor, as a host-testable interface only.
//
// Developer-only. Nothing in learner navigation imports this file (enforced
// by test/mi_product01_boundary_test.dart). It does not link the
// mi_verified_tutor package, open storage, authenticate anyone, or show any
// explanation that has not been approved by an educator. See
// docs/integration/MI_PRODUCT_01_CONSOLIDATION.md section 6.

/// Review state of one explanation text. Only [approved] text may reach a
/// learner; MI-AI-15's 41 explanation differences are all [pending].
enum ExplanationReview { pending, approved, rejected }

/// A problem that has passed mathematical verification and has a reviewed
/// curriculum mapping. Only such problems become practice items.
class ReviewedProblem {
  const ReviewedProblem({
    required this.problemId,
    required this.topicId,
    required this.prompt,
    required this.mathematicallyVerified,
    required this.curriculumReviewed,
    this.explanation = const [],
    this.explanationReview = ExplanationReview.pending,
  });

  final String problemId;
  final String topicId;
  final String prompt;
  final bool mathematicallyVerified;
  final bool curriculumReviewed;
  final List<String> explanation;
  final ExplanationReview explanationReview;
}

/// Why a problem was not turned into a practice item.
enum PracticeRefusal {
  unsupportedTopic,
  notMathematicallyVerified,
  notCurriculumReviewed,
}

/// A practice item, or the reason there is none.
class PracticeItemResult {
  const PracticeItemResult._(this.item, this.refusal);
  const PracticeItemResult.item(PracticeItem item) : this._(item, null);
  const PracticeItemResult.refused(PracticeRefusal r) : this._(null, r);

  final PracticeItem? item;
  final PracticeRefusal? refusal;
}

class PracticeItem {
  const PracticeItem(this.problem);
  final ReviewedProblem problem;
}

/// The grade a deterministic verifier gives. Never produced by an LLM.
enum VerifiedGrade { correct, incorrect, unreadable }

/// A deterministic grader for one topic.
abstract interface class DeterministicGrader {
  String get topicId;
  VerifiedGrade grade(PracticeItem item, String learnerInput);
}

/// One recorded attempt. Records the grade only: no mastery, cause or
/// misconception is inferred (MI-AI-21 ED-05 is open).
class AttemptRecord {
  const AttemptRecord(this.problemId, this.grade);
  final String problemId;
  final VerifiedGrade grade;
}

/// Where attempts go. The only implementation here is in memory; durable,
/// encrypted, learner-scoped storage is MI-AI lineage work and is not
/// activated (MI-AI-21 SEC-01..SEC-07 open).
abstract interface class AttemptRecorder {
  void record(AttemptRecord attempt);
}

class InMemoryAttemptRecorder implements AttemptRecorder {
  final attempts = <AttemptRecord>[];
  @override
  void record(AttemptRecord attempt) => attempts.add(attempt);
}

/// The boundary itself: reviewed problem -> practice item -> deterministic
/// grade -> recorded attempt -> explanation only if approved.
class VerifiedPracticeBoundary {
  VerifiedPracticeBoundary({
    required Iterable<DeterministicGrader> graders,
    required this.recorder,
  }) : _graders = {for (final g in graders) g.topicId: g};

  final Map<String, DeterministicGrader> _graders;
  final AttemptRecorder recorder;

  Set<String> get supportedTopics => _graders.keys.toSet();

  PracticeItemResult toPracticeItem(ReviewedProblem p) {
    if (!_graders.containsKey(p.topicId)) {
      return const PracticeItemResult.refused(PracticeRefusal.unsupportedTopic);
    }
    if (!p.mathematicallyVerified) {
      return const PracticeItemResult.refused(
          PracticeRefusal.notMathematicallyVerified);
    }
    if (!p.curriculumReviewed) {
      return const PracticeItemResult.refused(
          PracticeRefusal.notCurriculumReviewed);
    }
    return PracticeItemResult.item(PracticeItem(p));
  }

  VerifiedGrade submit(PracticeItem item, String learnerInput) {
    final g = _graders[item.problem.topicId]!.grade(item, learnerInput);
    if (g != VerifiedGrade.unreadable) {
      recorder.record(AttemptRecord(item.problem.problemId, g));
    }
    return g;
  }

  /// Explanation lines a learner may see: empty unless educator-approved.
  List<String> displayableExplanation(PracticeItem item) =>
      item.problem.explanationReview == ExplanationReview.approved
          ? List.unmodifiable(item.problem.explanation)
          : const [];
}
