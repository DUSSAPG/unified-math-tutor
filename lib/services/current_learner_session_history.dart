import 'continue_learning_service.dart';
import 'session_history_service.dart';

/// MI-PRODUCT-23A: completed practice sessions for the learner currently
/// using the app, for every learner- or family-facing progress view
/// (Journey, Family progress, "What your child is learning", Parent cheat
/// sheet).
///
/// `SessionHistoryService` keeps one device-wide list. Reading it unfiltered
/// showed one learner's activity to another. This reads only records whose
/// `learnerScopeId` equals the current scope from
/// `ContinueLearningService`, the same scope practice records are written
/// with.
///
/// Fails closed: before the scope is resolved it returns no sessions rather
/// than everyone's. Legacy records with no `learnerScopeId` (written before
/// scoping existed) are never attributed to anyone. They are not deleted,
/// reassigned or shown.
Future<List<PracticeSessionResult>> loadCurrentLearnerSessionHistory() async {
  final scope = ContinueLearningService.instance;
  if (!scope.isInitialized) return const <PracticeSessionResult>[];
  return SessionHistoryService.instance
      .loadForLearnerScope(scope.currentLearnerScopeId);
}
