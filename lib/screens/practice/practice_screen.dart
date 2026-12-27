import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_shared_models/question_item.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';

import '../../app/system_back_claims.dart';
import '../../models/continue_learning_checkpoint.dart';
import '../../models/practice_context.dart';
import '../../models/practice_session_restoration_payload.dart';
import '../../models/graph_question.dart';
import '../../services/ali_learning_recommendation.dart';
import '../../services/continue_learning_destination_resolver.dart';
import '../../services/continue_learning_service.dart';
import '../../services/curriculum_service.dart';
import '../../services/local_preferences_service.dart';
import '../../services/mascot_fuel_service.dart';
import '../../services/nav_visibility_service.dart';
import '../../services/pack_registry_service.dart';
import '../../services/practice_availability_resolver.dart';
import '../../services/practice_context_service.dart';
import '../../services/practice_pack_question_mapper.dart';
import '../../services/session_history_service.dart';
import '../../services/streak_service.dart';
import '../../services/topic_catalog_service.dart';
import '../../shared/math_notation_formatter.dart';
import '../../shared/responsive/app_breakpoints.dart';
import '../../shared/theme/app_spacing.dart';
import '../../shared/theme/app_theme.dart';
import '../../widgets/shared/reward_confetti.dart';
import '../../widgets/mascot_card.dart';
import '../../widgets/graphs/simple_graph_card.dart';

// ─── Enums ────────────────────────────────────────────────────────────────────

enum _PracticeMode { quickStart, topicDrill, timedChallenge, examSimulator }

enum _ScreenState { setup, session, summary, unavailable }

/// D2 — why [_ScreenState.unavailable] is showing, so the view can show the
/// right truthful message. Never a generic technical error either way.
enum _UnavailableReason { stage, topic }

/// `_loadSession`'s own outcome — mirrors [PracticeLoadOutcome] but carries
/// screen-ready [QuestionItem]s/graphs on success instead of raw pack
/// records, since mapping raw JSON into those is this screen's concern, not
/// the resolver's.
sealed class _ResolvedSessionOutcome {
  const _ResolvedSessionOutcome();
}

class _ResolvedSessionReady extends _ResolvedSessionOutcome {
  const _ResolvedSessionReady({
    required this.questions,
    required this.graphs,
    required this.topicIds,
  });
  final List<QuestionItem> questions;
  final Map<String, GraphQuestion> graphs;

  /// Display-only: each record's canonical `topicId` tag, keyed by
  /// question id (see [topicIdFromPackJson]).
  final Map<String, String> topicIds;
}

class _ResolvedSessionStageUnavailable extends _ResolvedSessionOutcome {
  const _ResolvedSessionStageUnavailable();
}

class _ResolvedSessionTopicUnavailable extends _ResolvedSessionOutcome {
  const _ResolvedSessionTopicUnavailable();
}

enum _ExamChoice {
  gcseFoundation,
  gcseHigher,
  oxfordTrack,
  swissGymnasium,
  entranceExamPrep,
}

/// Only the GCSE tiers have real question content today (they map to the
/// KS4 pack). Oxford Track / Swiss Gymnasium are future exam packs and stay
/// locked — selecting them routes to the upgrade/waitlist screen instead.
/// entranceExamPrep is always available: it has its own registered pack
/// (see entrance_exam_hub_screen.dart) and doesn't route through this
/// screen's generic MCQ session engine at all — selecting it pushes
/// straight to /entrance-exam instead (see _ExamChoicePicker's onTap).
bool _examChoiceAvailable(_ExamChoice exam, String stage) {
  switch (exam) {
    case _ExamChoice.gcseFoundation:
    case _ExamChoice.gcseHigher:
      return stage == 'KS4';
    case _ExamChoice.oxfordTrack:
    case _ExamChoice.swissGymnasium:
      return false;
    case _ExamChoice.entranceExamPrep:
      return true;
  }
}

String _examChoiceLabel(AppLocalizations l10n, _ExamChoice exam) {
  switch (exam) {
    case _ExamChoice.gcseFoundation:
      return l10n.availabilityGcseFoundationOption;
    case _ExamChoice.gcseHigher:
      return l10n.availabilityGcseHigherOption;
    case _ExamChoice.oxfordTrack:
      return l10n.topicsTrackOxford;
    case _ExamChoice.swissGymnasium:
      return l10n.practiceExamSwissGymnasium;
    case _ExamChoice.entranceExamPrep:
      return l10n.practiceExamEntranceExamPrep;
  }
}

// ─── Root Widget ─────────────────────────────────────────────────────────────

class PracticeScreen extends StatefulWidget {
  final String? selectedTopic;
  final String? selectedTopicId;
  final bool autoStart;

  /// Pre-selects this stage instead of defaulting to
  /// `CurriculumService.instance.stage` (the learner's general current
  /// stage). Set by the Topic Learning Hub when the learner explicitly
  /// chose a different stage there — honouring it here is what prevents a
  /// silent stage substitution: without it, a Hub selection of "KS4" would
  /// quietly reopen Practice on the learner's unrelated global stage.
  /// `null` (the default) preserves every existing call site's behaviour.
  final String? initialStage;

  /// Pre-selects Quick Start mode on the setup screen (still requires an
  /// explicit Start press — never auto-starts). Set by the Topic Learning
  /// Hub's Quick Start card. Ignored when [selectedTopicId] or
  /// [selectedTopic] is also set (Topic Drill takes priority, matching
  /// existing behaviour).
  final bool preselectQuickStart;

  /// Reopens directly into an in-progress session, bypassing setup —
  /// produced only by `ContinueLearningDestinationResolver
  /// .resolvePracticeSession`, never by hand-constructing a route or
  /// passing arbitrary IDs. `null` (the default) is the normal entry path
  /// every existing call site already uses; this is additive and does not
  /// change their behaviour. Wired through the validated Continue Learning handoff.
  ///
  /// IMPORTANT for any future integrator: restoration only runs from
  /// `initState()`. If a `PracticeScreen(resumeFrom: ...)` is built at the
  /// same widget-tree position as an existing unkeyed `PracticeScreen`
  /// (e.g. the same route rebuilding with new `extra`), Flutter's element
  /// reconciliation will reuse the existing `State` and call
  /// `didUpdateWidget` instead of `initState` — silently skipping
  /// restoration. Give it a distinguishing `key` (e.g.
  /// `ValueKey(resumeFrom.checkpointId)`) whenever it might replace a
  /// differently-configured `PracticeScreen` already on screen.
  final ResolvedPracticeResume? resumeFrom;

  /// Set by the Topic Learning Hub (both Topic Drill and Quick Start cards)
  /// to the topicId of the Hub that was open when the learner tapped. While
  /// non-null and the screen is showing setup (not an in-progress session,
  /// which already has its own exit-confirmation PopScope), system/gesture
  /// Back deterministically re-opens that same Hub instead of falling
  /// through to whatever default shell-branch back behaviour would
  /// otherwise apply — see the PopScope in build(). `null` (the default)
  /// preserves every non-Hub call site's existing Back behaviour untouched.
  final String? returnToHubTopicId;

  /// MI-PRODUCT-23: starts a Topic Drill for [selectedTopicId] at
  /// [initialStage] immediately, without the setup screen. Set only by the
  /// ALI recommendation's action, after it has confirmed the drill is
  /// available; [_startSession] still fails closed to the unavailable view
  /// if the content has gone. Ignored unless both [selectedTopicId] and
  /// [initialStage] are set.
  final bool autoStartTopicDrill;

  const PracticeScreen({
    super.key,
    this.selectedTopic,
    this.selectedTopicId,
    this.autoStart = false,
    this.resumeFrom,
    this.initialStage,
    this.preselectQuickStart = false,
    this.returnToHubTopicId,
    this.autoStartTopicDrill = false,
  });

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen>
    with WidgetsBindingObserver {
  static const List<int> _counts = [10, 20, 30];
  static const int _secondsPerQuestion = 45;

  _ScreenState _screenState = _ScreenState.setup;
  _UnavailableReason? _unavailableReason;
  _PracticeMode? _selectedMode;
  int _selectedCount = 10;
  late String _selectedStage =
      widget.initialStage ?? CurriculumService.instance.stage;
  _ExamChoice? _selectedExam;
  bool _isLoading = false;

  // Topic Drill truthfulness: which stages actually have real, non-
  // quarantined questions for widget.selectedTopicId, per the same D2
  // resolver _startSession itself uses — computed once up front so setup
  // can refuse to let Start be pressed (and greys out any stage chip that
  // isn't real) for a combination that would only ever land on the
  // Unavailable screen. null means "not computed yet" (still loading, or
  // this isn't a topic-scoped entry at all).
  Map<String, bool>? _topicDrillAvailabilityByStage;
  bool _topicDrillAvailabilityLoading = false;

  List<QuestionItem> _questions = [];
  final Map<String, GraphQuestion> _graphsByQuestionId = {};

  // Topic heading only (F-5b): each question's canonical topicId tag, and
  // the single topic this session was filtered to (null for a genuinely
  // topic-less, stage-wide session). Never used for selection, marking,
  // progress or analytics, which keep using QuestionItem.topic and
  // widget.selectedTopicId exactly as before.
  final Map<String, String> _topicIdsByQuestionId = {};

  /// MI-PRODUCT-23: the ALI next step for the session just completed,
  /// computed from the learner's scoped history after this session was
  /// recorded. `null` outside the summary.
  Future<AliRecommendation>? _recommendation;
  String? _sessionTopicId;
  int _currentIndex = 0;
  int? _selectedOption;
  bool _checked = false;
  int _correctCount = 0;
  final List<SessionQuestionResult> _attempts = [];

  Timer? _sessionTimer;
  int? _secondsRemaining;

  // Continue Learning: only tracked for the two modes a checkpoint can
  // exist for (quickStart, topicDrill — see _isResumableMode). null means
  // "no checkpoint owned by this session instance yet."
  String? _continueLearningCheckpointId;
  DateTime? _continueLearningStartedAtUtc;
  String? _sessionScope;
  bool _finishing = false;
  bool _exitDialogOpen = false;
  // F-18R-1: set when the Exit dialog's route first builds. Until then the
  // dialog is pushed but cannot yet be popped normally.
  bool _exitDialogBuilt = false;

  bool get _isResumableMode =>
      _selectedMode == _PracticeMode.quickStart ||
      _selectedMode == _PracticeMode.topicDrill;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ContinueLearningService.instance.updateSerial
        .addListener(_checkSessionScope);
    MascotFuelService.instance.init();
    final resume = widget.resumeFrom;
    if (resume != null) {
      _restoreFromResolvedResume(resume);
    } else if (widget.autoStartTopicDrill &&
        widget.selectedTopicId != null &&
        widget.initialStage != null) {
      _selectedMode = _PracticeMode.topicDrill;
      WidgetsBinding.instance.addPostFrameCallback((_) => _startSession());
    } else if (widget.autoStart) {
      _selectedMode = _PracticeMode.quickStart;
      WidgetsBinding.instance.addPostFrameCallback((_) => _startSession());
    } else if (widget.preselectQuickStart) {
      // Arrived from the Topic Learning Hub's Quick Start card — still
      // lands on setup with Start requiring an explicit press (see
      // PracticeScreen.preselectQuickStart doc), never auto-starts. Checked
      // BEFORE the plain selectedTopicId branch below: P0 content-integrity
      // repair means a Hub-launched Quick Start now ALSO carries a topicId
      // (for exact-topic filtering, see _loadSession), so this must win the
      // MODE even though a topicId is present — only Topic Drill's own card
      // should ever select topicDrill mode.
      _selectedMode = _PracticeMode.quickStart;
      if (widget.selectedTopicId != null) {
        // Same truthfulness signal Topic Drill uses — after the P0 repair
        // both modes share the identical exact-topic availability per
        // stage, so greying out a stage chip that has no real content is
        // just as correct here.
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _loadTopicDrillAvailability());
      }
    } else if (widget.selectedTopicId != null || widget.selectedTopic != null) {
      // Arrived from the Topics selector (or the Topic Learning Hub's Topic
      // Drill card) with a topic already chosen.
      _selectedMode = _PracticeMode.topicDrill;
      if (widget.selectedTopicId != null) {
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _loadTopicDrillAvailability());
      }
    }
  }

  /// Topic Drill truthfulness: resolves, once, whether
  /// [PracticeScreen.selectedTopicId] actually has real questions in each
  /// of the app's stages, via the exact same resolver `_startSession` uses
  /// to build a session — never a separate guess. Populates
  /// [_topicDrillAvailabilityByStage] so `build()` can keep Start disabled
  /// (and the stage picker from offering a stage that would only ever
  /// fail) for a stage/topic pairing with zero matching questions, instead
  /// of letting the learner discover that only after pressing Start.
  Future<void> _loadTopicDrillAvailability() async {
    final topicId = widget.selectedTopicId;
    if (topicId == null) return;
    setState(() => _topicDrillAvailabilityLoading = true);
    final stages = PackRegistryService.practiceStages;
    final outcomes = await Future.wait(
      stages.map((s) => PracticeAvailabilityResolver.resolveTopicDrill(
            s,
            topicId,
          )),
    );
    if (!mounted) return;
    setState(() {
      _topicDrillAvailabilityByStage = {
        for (var i = 0; i < stages.length; i++)
          stages[i]: outcomes[i] is PracticeLoadReady,
      };
      _topicDrillAvailabilityLoading = false;
    });
  }

  /// Jumps directly into session state from a validated
  /// [ResolvedPracticeResume] — the governed-resolver hand-off point. Never
  /// re-derives the question set itself; every id/answer already came
  /// through `ContinueLearningDestinationResolver`, which is the only place
  /// content is looked up and validated.
  void _restoreFromResolvedResume(ResolvedPracticeResume resume) {
    final service = ContinueLearningService.instance;
    _sessionScope = resume.learnerScopeId ?? service.currentLearnerScopeId;
    if (_sessionScope != service.currentLearnerScopeId) return;
    _selectedMode = resume.topicId != null
        ? _PracticeMode.topicDrill
        : _PracticeMode.quickStart;
    _selectedStage = resume.stage;
    _questions = resume.questions;
    _graphsByQuestionId
      ..clear()
      ..addAll(resume.graphsByQuestionId);
    _topicIdsByQuestionId
      ..clear()
      ..addAll(resume.topicIdsByQuestionId);
    _sessionTopicId = resume.topicId;
    _currentIndex = resume.currentStep;
    _selectedOption = resume.answerChecked ? resume.selectedIndices.last : null;
    _checked = resume.answerChecked;
    _correctCount = 0;
    _attempts
      ..clear()
      ..addAll(_reconstructAttempts(resume));
    for (final attempt in _attempts) {
      if (attempt.selectedIndex == attempt.correctIndex) _correctCount++;
    }
    _screenState = _ScreenState.session;
    _secondsRemaining = null; // Timed Challenge is never resumable — see
    // _isResumableMode and the Continue Learning Contract report's scoping
    // decision on truthful timer restoration.

    _continueLearningCheckpointId = resume.checkpointId;
    _continueLearningStartedAtUtc = resume.startedAtUtc;
    if (service.isInitialized) {
      final payload = PracticeSessionRestorationPayload(
        questionIds: [for (final q in resume.questions) q.id],
        selectedIndices: resume.selectedIndices,
        answerChecked: resume.answerChecked,
      );
      unawaited(service.saveCheckpoint(ContinueLearningCheckpoint(
        schemaVersion: ContinueLearningCheckpoint.currentSchemaVersion,
        checkpointId: resume.checkpointId,
        learnerScopeId: _sessionScope!,
        activityType: ContinueLearningActivityType.practiceSession,
        contentVersion: resume.stage.toLowerCase(),
        curriculumLevel: resume.stage,
        topicId: resume.topicId,
        currentStep: resume.selectedIndices.length,
        totalSteps: resume.questions.length,
        startedAtUtc: resume.startedAtUtc,
        updatedAtUtc: DateTime.now().toUtc(),
        resumeCount: resume.resumeCount + 1,
        restorationPayload: payload.toJson(),
      )));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      NavVisibilityService.instance.hide();
      if (_questions.isNotEmpty) {
        PracticeContextService.instance.set(PracticeContext(
          stage: _selectedStage,
          questionText: _questions[_currentIndex].question,
          topic: _questions[_currentIndex].topic,
        ));
      }
    });
  }

  List<SessionQuestionResult> _reconstructAttempts(
      ResolvedPracticeResume resume) {
    final attempts = <SessionQuestionResult>[];
    for (var i = 0; i < resume.selectedIndices.length; i++) {
      final question = resume.questions[i];
      attempts.add(SessionQuestionResult(
        question: question.question,
        options: question.options,
        correctIndex: question.correctIndex,
        selectedIndex: resume.selectedIndices[i],
        topic: question.topic,
        explanation: question.explanation,
        questionId: question.id.isEmpty ? null : question.id,
        topicId: _topicIdsByQuestionId[question.id],
      ));
    }
    return attempts;
  }

  @override
  void dispose() {
    ContinueLearningService.instance.updateSerial
        .removeListener(_checkSessionScope);
    WidgetsBinding.instance.removeObserver(this);
    _sessionTimer?.cancel();
    NavVisibilityService.instance.show();
    super.dispose();
  }

  void _checkSessionScope() {
    if (_sessionScope != null &&
        _sessionScope !=
            ContinueLearningService.instance.currentLearnerScopeId) {
      _goBack();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_secondsRemaining == null || _screenState != _ScreenState.session) {
      return;
    }
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        _sessionTimer?.cancel();
        _sessionTimer = null;
      case AppLifecycleState.resumed:
        if (_sessionTimer == null && (_secondsRemaining ?? 0) > 0) {
          _resumeTimer();
        }
      case AppLifecycleState.detached:
        break;
    }
  }

  void _onModeSelected(_PracticeMode mode) {
    final hasTopic =
        widget.selectedTopicId != null || widget.selectedTopic != null;
    if (mode == _PracticeMode.topicDrill && !hasTopic) {
      // Topic Drill needs a topic first — open the existing topic selector
      // rather than starting a generic/mixed session.
      context.push('/topics');
      return;
    }
    setState(() => _selectedMode = mode);
  }

  void _startTimerIfNeeded() {
    _sessionTimer?.cancel();
    if (_selectedMode != _PracticeMode.timedChallenge) {
      _secondsRemaining = null;
      return;
    }
    _secondsRemaining = _selectedCount * _secondsPerQuestion;
    _resumeTimer();
  }

  void _resumeTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final remaining = (_secondsRemaining ?? 1) - 1;
      if (remaining <= 0) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
        _finishSession();
      } else {
        setState(() => _secondsRemaining = remaining);
      }
    });
  }

  Future<void> _startSession() async {
    final stages = PackRegistryService.practiceStages;
    if (stages.isEmpty) return;
    final stage =
        stages.contains(_selectedStage) ? _selectedStage : stages.first;
    // A genuinely new session never inherits a previous session's Continue
    // Learning identity — see saveCheckpoint's "one checkpoint per learner
    // scope" model: a fresh id here simply replaces whatever was stored.
    _continueLearningCheckpointId = null;
    _continueLearningStartedAtUtc = null;
    _sessionScope = ContinueLearningService.instance.currentLearnerScopeId;
    _finishing = false;
    final scope = _sessionScope;
    setState(() => _isLoading = true);
    try {
      final outcome = await _loadSession(stage);
      if (!mounted ||
          scope != ContinueLearningService.instance.currentLearnerScopeId ||
          scope != _sessionScope) {
        return;
      }
      switch (outcome) {
        case _ResolvedSessionStageUnavailable():
          setState(() {
            _selectedStage = stage;
            _unavailableReason = _UnavailableReason.stage;
            _screenState = _ScreenState.unavailable;
          });
        case _ResolvedSessionTopicUnavailable():
          setState(() {
            _selectedStage = stage;
            _unavailableReason = _UnavailableReason.topic;
            _screenState = _ScreenState.unavailable;
          });
        case _ResolvedSessionReady(
            :final questions,
            :final graphs,
            :final topicIds,
          ):
          setState(() {
            _selectedStage = stage;
            _questions = questions;
            _graphsByQuestionId
              ..clear()
              ..addAll(graphs);
            _topicIdsByQuestionId
              ..clear()
              ..addAll(topicIds);
            // _loadSession filters to exactly this topic whenever it is
            // non-null, in every mode, so it truthfully names the session.
            _sessionTopicId = widget.selectedTopicId;
            _currentIndex = 0;
            _selectedOption = null;
            _checked = false;
            _correctCount = 0;
            _attempts.clear();
            _screenState = _ScreenState.session;
          });
          NavVisibilityService.instance.hide();
          PracticeContextService.instance.set(PracticeContext(
            stage: stage,
            questionText: questions[0].question,
            topic: questions[0].topic,
          ));
          _startTimerIfNeeded();
      }
    } catch (_) {
      // Pack failed to load — stay on setup screen; spinner clears via finally.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Routes to the D2/P0 resolver by mode. P0 content-integrity repair: a
  /// [topicId] is honoured for BOTH modes now — Topic Drill and a Topic-
  /// Hub-launched Quick Start alike get the exact same tag-equality filter,
  /// never a fuzzy/fallback match and never a substitution into the
  /// stage-wide pool. Only a genuinely topic-less Quick Start (Home/
  /// Practice, no Topic Hub context — `topicId == null`) still draws from
  /// the whole stage. Maps the resolver's raw records into ready-to-render
  /// [QuestionItem]s/graphs only on a real, non-empty result.
  Future<_ResolvedSessionOutcome> _loadSession(String stage) async {
    final topicId = widget.selectedTopicId;
    final isTopicDrill = _selectedMode == _PracticeMode.topicDrill;
    final PracticeLoadOutcome outcome = isTopicDrill && topicId != null
        ? await PracticeAvailabilityResolver.resolveTopicDrill(stage, topicId)
        : await PracticeAvailabilityResolver.resolveQuickStart(
            stage,
            // null for a genuinely topic-less Quick Start (Home/Practice,
            // no Topic Hub context) — resolveQuickStart itself only applies
            // the exact-topic filter when this is non-null.
            topicId: isTopicDrill ? null : topicId,
          );

    switch (outcome) {
      case PracticeLoadStageUnavailable():
        return const _ResolvedSessionStageUnavailable();
      case PracticeLoadTopicUnavailable():
        return const _ResolvedSessionTopicUnavailable();
      case PracticeLoadReady(:final records):
        final shuffled = List<Map<String, dynamic>>.of(records)..shuffle();
        final selected = shuffled.take(_selectedCount).toList();
        final graphs = <String, GraphQuestion>{
          for (final json in selected)
            if (GraphQuestion.fromQuestionJson(json) != null)
              (json['id'] as String? ?? ''): GraphQuestion.fromQuestionJson(
                json,
              )!,
        };
        return _ResolvedSessionReady(
          questions: selected.map(questionFromPackJson).toList(),
          graphs: graphs,
          topicIds: <String, String>{
            for (final json in selected)
              if (topicIdFromPackJson(json) case final topicId?)
                (json['id'] as String? ?? ''): topicId,
          },
        );
    }
  }

  void _goBack() {
    _sessionTimer?.cancel();
    PracticeContextService.instance.clear();
    NavVisibilityService.instance.show();
    // Leaving normally is not abandonment — any saved checkpoint stays in
    // storage, resumable later. Only this widget instance's own tracking of
    // "which checkpoint am I updating" is forgotten, so a subsequent fresh
    // _startSession() can never mistake itself for a continuation of the
    // session just left.
    _continueLearningCheckpointId = null;
    _continueLearningStartedAtUtc = null;
    _sessionScope = null;
    setState(() {
      _screenState = _ScreenState.setup;
      _unavailableReason = null;
      _recommendation = null;
      _questions = [];
      _graphsByQuestionId.clear();
      _topicIdsByQuestionId.clear();
      _sessionTopicId = null;
      _currentIndex = 0;
      _selectedOption = null;
      _checked = false;
      _correctCount = 0;
      _attempts.clear();
      _secondsRemaining = null;
    });
  }

  Future<void> _confirmExitSession() async {
    // One confirmation at a time, whichever Back path asked for it.
    if (_exitDialogOpen) return;
    _exitDialogOpen = true;
    _exitDialogBuilt = false;
    final l10n = AppLocalizations.of(context);
    final bool? confirmed;
    try {
      confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          _exitDialogBuilt = true;
          return AlertDialog(
            title: Text(l10n.practiceExitSessionTitle),
            content: Text(_isResumableMode
                ? l10n.practiceSaveExitBody
                : l10n.practiceExitSessionBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.commonCancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(_isResumableMode
                    ? l10n.practiceSaveExit
                    : l10n.practiceExit),
              ),
            ],
          );
        },
      );
    } finally {
      _exitDialogOpen = false;
    }
    if (confirmed == true && mounted) {
      await _saveOrUpdateContinueLearningCheckpoint();
      if (mounted) _goBack();
    }
  }

  Future<void> _nextQuestion() async {
    if (!_checked ||
        _finishing ||
        _sessionScope !=
            ContinueLearningService.instance.currentLearnerScopeId) {
      return;
    }
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _checked = false;
      });
      PracticeContextService.instance.set(PracticeContext(
        stage: _selectedStage,
        questionText: _questions[_currentIndex].question,
        topic: _questions[_currentIndex].topic,
      ));
      await _saveOrUpdateContinueLearningCheckpoint();
    } else {
      await _finishSession();
    }
  }

  /// Saves or updates this session's Continue Learning checkpoint after a
  /// stable learner action (advancing past an answered question) — never
  /// while an option is merely selected-but-not-checked, and never for
  /// Timed Challenge/Exam Simulator (see `_isResumableMode`'s doc comment
  /// on the Continue Learning Contract report's scoping decision). A no-op
  /// if the service isn't ready; never throws into the UI.
  Future<void> _saveOrUpdateContinueLearningCheckpoint() async {
    if (!_isResumableMode) return;
    if (_attempts.isEmpty) return; // no meaningful progress yet
    final service = ContinueLearningService.instance;
    if (!service.isInitialized ||
        _sessionScope != service.currentLearnerScopeId) {
      return;
    }

    final now = DateTime.now().toUtc();
    _continueLearningCheckpointId ??= service.generateCheckpointId();
    _continueLearningStartedAtUtc ??= now;

    final payload = PracticeSessionRestorationPayload(
      questionIds: [for (final q in _questions) q.id],
      selectedIndices: [for (final a in _attempts) a.selectedIndex],
      answerChecked: _checked,
    );
    final checkpoint = ContinueLearningCheckpoint(
      schemaVersion: ContinueLearningCheckpoint.currentSchemaVersion,
      checkpointId: _continueLearningCheckpointId!,
      learnerScopeId: _sessionScope!,
      activityType: ContinueLearningActivityType.practiceSession,
      contentVersion: _selectedStage.toLowerCase(),
      curriculumLevel: _selectedStage,
      topicId: _sessionTopicId,
      currentStep: _attempts.length,
      totalSteps: _questions.length,
      startedAtUtc: _continueLearningStartedAtUtc!,
      updatedAtUtc: now,
      resumeCount:
          ContinueLearningService.instance.currentCheckpoint?.checkpointId ==
                  _continueLearningCheckpointId
              ? ContinueLearningService.instance.currentCheckpoint!.resumeCount
              : 0,
      restorationPayload: payload.toJson(),
    );
    await service.saveCheckpoint(checkpoint);
  }

  /// MI-PRODUCT-23: opens the recommended Topic Drill as a fresh Practice
  /// route with `go` (never `push` — a pushed shell-branch route duplicates
  /// its GlobalKey), the same way the Topic Learning Hub launches a drill.
  /// The new session records its answers through the normal history path,
  /// so the next summary's recommendation reflects them.
  void _startRecommendedDrill(AliRecommendation recommendation) {
    final stage = recommendation.stage;
    final topicId = recommendation.topicId;
    final router = GoRouter.maybeOf(context);
    if (stage == null || topicId == null || router == null) return;
    router.go('/practice', extra: <String, dynamic>{
      'topicId': topicId,
      'stage': stage,
      'autoStartTopicDrill': true,
      'hubNavNonce': 'ali-${DateTime.now().microsecondsSinceEpoch}',
    });
  }

  Future<void> _finishSession() async {
    if (_finishing ||
        _sessionScope !=
            ContinueLearningService.instance.currentLearnerScopeId) {
      return;
    }
    _finishing = true;
    _sessionTimer?.cancel();
    PracticeContextService.instance.clear();
    NavVisibilityService.instance.show();
    await SessionHistoryService.instance.add(PracticeSessionResult(
      sessionId: _continueLearningCheckpointId,
      learnerScopeId: _sessionScope,
      stage: _selectedStage,
      completedAt: DateTime.now(),
      questions: List.unmodifiable(_attempts),
    ));
    if (!mounted ||
        _sessionScope !=
            ContinueLearningService.instance.currentLearnerScopeId) {
      return;
    }
    await StreakService.instance.recordSessionCompletion();
    await MascotFuelService.instance.addFuel(5);
    final completedCheckpointId = _continueLearningCheckpointId;
    if (completedCheckpointId != null) {
      await ContinueLearningService.instance.markCompleted(
        completedCheckpointId,
      );
      _continueLearningCheckpointId = null;
      _continueLearningStartedAtUtc = null;
    }
    if (!mounted) return;
    final scope = _sessionScope;
    setState(() {
      _recommendation = scope == null
          ? null
          : AliLearningRecommendationService.instance.recommendFor(
              learnerScopeId: scope,
              currentStage: _selectedStage,
            );
      _screenState = _ScreenState.summary;
    });
  }

  String _examSimulatorSubtitle(AppLocalizations l10n, String effectiveStage) {
    final exam = _selectedExam;
    if (exam == null || !_examChoiceAvailable(exam, effectiveStage)) {
      return l10n.practiceExamSimulatorSelectPrompt;
    }
    return l10n.practiceModeExamSimulatorSubFor(_examChoiceLabel(l10n, exam));
  }

  /// F-16-1: Android system Back reaches the app as a Router back-button
  /// request, not as a Navigator pop. Practice is the only page of its
  /// shell-branch Navigator, so go_router's popRoute() skips that Navigator
  /// (it cannot pop) and asks the root Navigator, which holds only the shell
  /// and cannot pop either — the app exits and the PopScopes in
  /// [_buildScreen] are never consulted. This handler is registered with the
  /// Router (see [_RouterBackGuard]) and answers first, but only when this
  /// screen is what the learner is looking at; otherwise it returns false and
  /// the request continues exactly as before. Each state maps Back to the
  /// same action as its own on-screen control.
  Future<bool> _handleRouterBack() async {
    if (!mounted) return false;
    if (_exitDialogOpen) {
      // F-18R-1: a second Back inside the same frame arrives after the
      // dialog was pushed but before it was built. Falling through then
      // reaches the app-exit fallback, so consume it; once the dialog is
      // built the root Navigator dismisses it as usual.
      return !_exitDialogBuilt;
    }
    // Inactive shell branches stay mounted but have tickers disabled.
    if (!TickerMode.valuesOf(context).enabled) return false;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;
    // A dialog, sheet or page above the shell is popped normally.
    if (Navigator.of(context, rootNavigator: true).canPop()) return false;
    switch (_screenState) {
      case _ScreenState.session:
        unawaited(_confirmExitSession());
        return true;
      case _ScreenState.summary:
      case _ScreenState.unavailable:
        _goBack();
        return true;
      case _ScreenState.setup:
        final hubTopicId = widget.returnToHubTopicId;
        if (hubTopicId == null) return false;
        context.go('/topics/hub', extra: {'topicId': hubTopicId});
        return true;
    }
  }

  /// Whether [_handleRouterBack] would act in the current state, so system
  /// Back must keep reaching Flutter (F-18-1, see [SystemBackClaims]).
  bool get _claimsSystemBack => switch (_screenState) {
        _ScreenState.session ||
        _ScreenState.summary ||
        _ScreenState.unavailable =>
          true,
        _ScreenState.setup => widget.returnToHubTopicId != null,
      };

  @override
  Widget build(BuildContext context) => _RouterBackGuard(
        onBack: _handleRouterBack,
        claimsBack: _claimsSystemBack,
        child: _buildScreen(context),
      );

  Widget _buildScreen(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stages = PackRegistryService.practiceStages;
    final effectiveStage = stages.isEmpty
        ? _selectedStage
        : (stages.contains(_selectedStage) ? _selectedStage : stages.first);
    final modes = [
      (
        _PracticeMode.quickStart,
        l10n.practiceModeQuickStart,
        l10n.practiceModeQuickStartSub,
        LucideIcons.target
      ),
      (
        _PracticeMode.topicDrill,
        l10n.practiceModeTopicDrill,
        l10n.practiceModeTopicDrillSub,
        LucideIcons.calculator
      ),
      (
        _PracticeMode.timedChallenge,
        l10n.practiceModeTimedChallenge,
        l10n.practiceModeTimedChallengeSub,
        Icons.timer
      ),
      (
        _PracticeMode.examSimulator,
        l10n.practiceModeExamSimulator,
        _examSimulatorSubtitle(l10n, effectiveStage),
        LucideIcons.badgeCheck
      ),
    ];

    final examSelectionValid = _selectedExam != null &&
        _examChoiceAvailable(_selectedExam!, effectiveStage);
    // Topic Drill truthfulness: gates whenever a topic was actually chosen
    // (widget.selectedTopicId != null), for EITHER topicDrill or quickStart
    // mode — P0 content-integrity repair made a Topic-Hub-launched Quick
    // Start exact-topic too, so it shares the identical per-stage
    // availability signal. Timed Challenge/Exam Simulator/a topic-less
    // Quick Start never filter by topic, so they're unaffected.
    final isTopicScoped = (_selectedMode == _PracticeMode.topicDrill ||
            _selectedMode == _PracticeMode.quickStart) &&
        widget.selectedTopicId != null;
    final topicDrillStageReady = !isTopicScoped ||
        (_topicDrillAvailabilityByStage?[effectiveStage] ?? false);
    final canStart = _selectedMode != null &&
        (_selectedMode != _PracticeMode.examSimulator || examSelectionValid) &&
        (!isTopicScoped ||
            (!_topicDrillAvailabilityLoading && topicDrillStageReady));

    if (_screenState == _ScreenState.summary) {
      return _SummaryView(
        correctCount: _correctCount,
        totalCount: _questions.length,
        onClose: _goBack,
        recommendation: _recommendation,
        onStartRecommendation: _startRecommendedDrill,
      );
    }

    if (_screenState == _ScreenState.unavailable) {
      return _UnavailableView(
        reason: _unavailableReason ?? _UnavailableReason.topic,
        onBack: _goBack,
      );
    }

    if (_screenState == _ScreenState.session) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _confirmExitSession();
        },
        child: _SessionView(
          questions: _questions,
          graphsByQuestionId: _graphsByQuestionId,
          topicIdsByQuestionId: _topicIdsByQuestionId,
          sessionTopicId: _sessionTopicId,
          currentIndex: _currentIndex,
          selectedOption: _selectedOption,
          checked: _checked,
          onOptionSelected: (i) => setState(() => _selectedOption = i),
          onCheck: () async {
            if (_checked ||
                _selectedOption == null ||
                _sessionScope !=
                    ContinueLearningService.instance.currentLearnerScopeId) {
              return;
            }
            final correct =
                _selectedOption == _questions[_currentIndex].correctIndex;
            setState(() {
              _checked = true;
              if (correct) {
                _correctCount++;
              }
              _attempts.add(SessionQuestionResult(
                question: _questions[_currentIndex].question,
                options: _questions[_currentIndex].options,
                correctIndex: _questions[_currentIndex].correctIndex,
                selectedIndex: _selectedOption!,
                topic: _questions[_currentIndex].topic,
                explanation: _questions[_currentIndex].explanation,
                questionId: _questions[_currentIndex].id.isEmpty
                    ? null
                    : _questions[_currentIndex].id,
                topicId:
                    _topicIdsByQuestionId[_questions[_currentIndex].id],
              ));
            });
            await _saveOrUpdateContinueLearningCheckpoint();
            if (_sessionScope !=
                ContinueLearningService.instance.currentLearnerScopeId) {
              return;
            }
            if (correct) {
              await MascotFuelService.instance.addFuel(4);
              await MascotFuelService.instance.incrementDailyMission();
            } else {
              MascotFuelService.instance.showIncorrectFeedback();
            }
          },
          onNext: _nextQuestion,
          onBack: _confirmExitSession,
          secondsRemaining: _secondsRemaining,
        ),
      );
    }

    final setupView = _SetupView(
      selectedTopic: widget.selectedTopic,
      selectedTopicId: widget.selectedTopicId,
      selectedMode: _selectedMode,
      onModeSelected: _onModeSelected,
      selectedCount: _selectedCount,
      onCountSelected: (count) => setState(() => _selectedCount = count),
      selectedStage: _selectedStage,
      onStageSelected: (stage) => setState(() {
        _selectedStage = stage;
        if (_selectedExam != null &&
            !_examChoiceAvailable(_selectedExam!, stage)) {
          _selectedExam = null;
        }
      }),
      showExamPicker: _selectedMode == _PracticeMode.examSimulator,
      selectedExam: _selectedExam,
      onExamSelected: (exam) => setState(() => _selectedExam = exam),
      isLoading: _isLoading,
      canStart: canStart,
      onStart: canStart && !_isLoading ? _startSession : null,
      counts: _counts,
      stages: PackRegistryService.practiceStages,
      modes: modes,
      topicDrillAvailabilityByStage: _topicDrillAvailabilityByStage,
      topicDrillAvailabilityLoading: _topicDrillAvailabilityLoading,
    );

    final hubTopicId = widget.returnToHubTopicId;
    if (hubTopicId == null) return setupView;

    // Deliberate, not a stack-based pop: Practice is a shell-branch tab
    // root with no AppBar back arrow of its own, and how a cross-branch
    // push/go's Navigator stack resolves system Back is not something to
    // depend on here. Explicitly re-opening the exact Hub the learner came
    // from is the only way "Back returns predictably to the prior Hub"
    // holds regardless of how this screen was reached.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go('/topics/hub', extra: {'topicId': hubTopicId});
      },
      child: setupView,
    );
  }
}

// ─── Router Back guard (F-16-1) ───────────────────────────────────────────────

/// Registers [onBack] with the enclosing Router's back-button dispatcher, the
/// same mechanism as [BackButtonListener], but inert when there is no Router
/// (screens pumped under a plain [MaterialApp] in tests keep relying on their
/// PopScopes). [onBack] returning false lets the request continue to the
/// router's normal pop handling.
///
/// While [claimsBack] is true and this branch is visible, it also claims
/// system Back through [SystemBackClaims] so Android keeps delivering Back to
/// Flutter instead of finishing the Activity (F-18-1).
class _RouterBackGuard extends StatefulWidget {
  final Future<bool> Function() onBack;
  final bool claimsBack;
  final Widget child;

  const _RouterBackGuard({
    required this.onBack,
    required this.claimsBack,
    required this.child,
  });

  @override
  State<_RouterBackGuard> createState() => _RouterBackGuardState();
}

class _RouterBackGuardState extends State<_RouterBackGuard> {
  BackButtonDispatcher? _parent;
  ChildBackButtonDispatcher? _dispatcher;

  Future<bool> _invoke() => widget.onBack();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final parent = Router.maybeOf(context)?.backButtonDispatcher;
    if (!identical(parent, _parent)) {
      _dispatcher?.removeCallback(_invoke);
      _dispatcher = null;
      _parent = parent;
      if (parent != null) {
        _dispatcher = parent.createChildBackButtonDispatcher()
          ..addCallback(_invoke)
          ..takePriority();
      }
    }
    _updateClaim();
  }

  @override
  void didUpdateWidget(covariant _RouterBackGuard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateClaim();
  }

  // Inactive shell branches stay mounted with tickers disabled; TickerMode
  // is a dependency, so switching tabs re-runs didChangeDependencies.
  void _updateClaim() => SystemBackClaims.setClaim(
        this,
        _dispatcher != null &&
            widget.claimsBack &&
            TickerMode.valuesOf(context).enabled,
      );

  @override
  void dispose() {
    _dispatcher?.removeCallback(_invoke);
    SystemBackClaims.setClaim(this, false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// ─── Setup View ───────────────────────────────────────────────────────────────

class _SetupView extends StatelessWidget {
  final String? selectedTopic;
  final String? selectedTopicId;
  final _PracticeMode? selectedMode;
  final ValueChanged<_PracticeMode> onModeSelected;
  final int selectedCount;
  final ValueChanged<int> onCountSelected;
  final String selectedStage;
  final ValueChanged<String> onStageSelected;
  final bool showExamPicker;
  final _ExamChoice? selectedExam;
  final ValueChanged<_ExamChoice> onExamSelected;
  final bool isLoading;
  final bool canStart;
  final VoidCallback? onStart;
  final List<int> counts;
  final List<String> stages;
  final List<(_PracticeMode, String, String, IconData)> modes;
  // Topic Drill truthfulness: stage -> "has real questions for
  // selectedTopicId", from the same D2 resolver a real session load uses.
  // null while not yet computed (or not a topic-scoped entry at all).
  final Map<String, bool>? topicDrillAvailabilityByStage;
  final bool topicDrillAvailabilityLoading;

  const _SetupView({
    required this.selectedTopic,
    required this.selectedTopicId,
    required this.selectedMode,
    required this.onModeSelected,
    required this.selectedCount,
    required this.onCountSelected,
    required this.selectedStage,
    required this.onStageSelected,
    required this.showExamPicker,
    required this.selectedExam,
    required this.onExamSelected,
    required this.isLoading,
    required this.canStart,
    required this.onStart,
    required this.counts,
    required this.stages,
    required this.modes,
    required this.topicDrillAvailabilityByStage,
    required this.topicDrillAvailabilityLoading,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom +
        kBottomNavigationBarHeight +
        AppSpacing.xl;
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final locale = Localizations.localeOf(context);
    final effectiveStage = stages.isEmpty
        ? null
        : (stages.contains(selectedStage) ? selectedStage : stages.first);

    return SingleChildScrollView(
      key: const PageStorageKey<String>('practice_setup'),
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // D2 locale truthfulness: while ENABLE_CH_PACKS stays disabled,
          // every locale (including fr-CH/de-CH/it-CH) actually loads
          // English pack content — this makes that explicit before either
          // Quick Start or Topic Drill begins, rather than letting the
          // learner's own interface language imply the questions match it.
          // en-GB (and any other English variant) shows nothing here.
          if (locale.languageCode != 'en')
            Padding(
              key: const Key('practiceEnglishContentNotice'),
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.cardSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colors.divider),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline,
                        size: 18, color: colors.secondaryText),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.practiceEnglishContentNotice,
                        style: TextStyle(
                            color: colors.secondaryText, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          FutureBuilder<TopicDisplay>(
            future: selectedTopicId != null
                ? TopicCatalogService.instance.byId(selectedTopicId!, locale)
                : selectedTopic != null
                    ? TopicCatalogService.instance.byRawLabel(
                        selectedTopic!,
                        locale,
                      )
                    : TopicCatalogService.instance.byId('mixed_review', locale),
            builder: (context, snapshot) {
              final title = snapshot.data?.title ??
                  selectedTopic ??
                  l10n.practiceMixedReview;
              final notice = _topicAvailabilityNotice(
                l10n: l10n,
                colors: colors,
                topicTitle: title,
                effectiveStage: effectiveStage,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: colors.accent,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (notice != null) ...[
                    const SizedBox(height: 8),
                    notice,
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            l10n.practiceChooseMode,
            style: TextStyle(color: colors.secondaryText, fontSize: 15),
          ),
          const SizedBox(height: 16),
          // Stage chips (compact, secondary)
          if (stages.isEmpty)
            Text(
              l10n.practiceNoQuestions,
              style: TextStyle(color: colors.secondaryText),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: stages.map((stage) {
                final sel = stage == effectiveStage;
                // Topic Drill truthfulness: once availability is known, a
                // stage with zero real questions for this topic is shown
                // dimmed and made non-tappable — never silently jumped
                // past, never selectable into a dead end. While still
                // loading (topicDrillAvailabilityByStage == null), every
                // stage stays fully interactive rather than flashing a
                // wrong disabled state.
                final gated = selectedTopicId != null &&
                    selectedMode == _PracticeMode.topicDrill;
                final available = !gated ||
                    topicDrillAvailabilityByStage == null ||
                    (topicDrillAvailabilityByStage![stage] ?? true);
                return Opacity(
                  opacity: available ? 1 : 0.4,
                  child: _SelectableControl(
                    key: Key('practiceStageChip-$stage'),
                    selected: sel,
                    onTap: available ? () => onStageSelected(stage) : null,
                    borderRadius: BorderRadius.circular(20),
                    child: Ink(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: sel
                            ? colors.primaryAction.withValues(alpha: 0.14)
                            : colors.cardSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: sel ? colors.accent : colors.divider,
                          width: sel ? 2 : 1,
                        ),
                      ),
                      child: Text(
                        stage,
                        style: TextStyle(
                          color: sel ? colors.accent : colors.secondaryText,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          if (showExamPicker) ...[
            const SizedBox(height: 16),
            Text(
              l10n.practiceSelectExamLabel,
              style: TextStyle(
                color: colors.secondaryText,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.availabilitySharedPoolNotice),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _ExamChoice.values.map((exam) {
                final available =
                    _examChoiceAvailable(exam, effectiveStage ?? '');
                final sel = exam == selectedExam;
                final label = _examChoiceLabel(l10n, exam);
                return _SelectableControl(
                  key: Key('practiceExamChip-${exam.name}'),
                  selected: sel,
                  borderRadius: BorderRadius.circular(20),
                  onTap: !available
                      ? () => context.push('/upgrade')
                      : exam == _ExamChoice.entranceExamPrep
                          // Entrance Exam Preparation has its own paper
                          // structure, timing model, and self-assessed
                          // method-marking flow — it doesn't fit this
                          // screen's generic MCQ session engine, so
                          // selecting it navigates straight to its own
                          // area instead of setting _selectedExam.
                          ? () => context.push('/entrance-exam')
                          : () => onExamSelected(exam),
                  child: Ink(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: sel
                          ? colors.primaryAction.withValues(alpha: 0.14)
                          : colors.cardSurface,
                      // Unavailable-exam border stays a fixed dark-amber
                      // tint regardless of theme, pairing with the fixed
                      // premium lock/label below.
                      border: Border.all(
                        color: sel
                            ? colors.accent
                            : (available
                                ? colors.divider
                                : const Color(0xFF2A2010)),
                        width: sel ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!available) ...[
                          const Icon(Icons.lock,
                              size: 12, color: Color(0xFFFF9500)),
                          const SizedBox(width: 4),
                        ],
                        ConstrainedBox(
                          constraints: BoxConstraints(
                              maxWidth: MediaQuery.sizeOf(context).width - 96),
                          child: Text(
                            label,
                            style: TextStyle(
                              color: sel
                                  ? colors.accent
                                  : (available
                                      ? colors.secondaryText
                                      : const Color(0xFFFF9500)),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            l10n.practiceModeLabel,
            style: TextStyle(
              color: colors.secondaryText,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          ...modes.map((modeData) {
            final (mode, title, subtitle, icon) = modeData;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ModeCard(
                title: title,
                subtitle: subtitle,
                icon: icon,
                selected: selectedMode == mode,
                onTap: () => onModeSelected(mode),
              ),
            );
          }),
          const SizedBox(height: 20),
          Text(
            l10n.practiceQuestionsLabel,
            style: TextStyle(
              color: colors.secondaryText,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: counts.map((count) {
              final sel = count == selectedCount;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _SelectableControl(
                  key: Key('practiceCountChip-$count'),
                  selected: sel,
                  onTap: () => onCountSelected(count),
                  borderRadius: BorderRadius.circular(12),
                  // The bare digit is not a meaningful name on its own;
                  // reuse the visible group heading (already translated in
                  // every locale) rather than adding a new string.
                  semanticsLabel: '$count ${l10n.practiceQuestionsLabel}',
                  child: Ink(
                    width: 72,
                    height: 44,
                    decoration: BoxDecoration(
                      color: sel
                          ? colors.primaryAction.withValues(alpha: 0.14)
                          : colors.cardSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: sel ? colors.accent : colors.divider,
                        width: sel ? 2 : 1,
                      ),
                    ),
                    child: Center(
                      child: ExcludeSemantics(
                        child: Text(
                          '$count',
                          style: TextStyle(
                            color: sel ? colors.accent : colors.primaryText,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: stages.isEmpty ? null : onStart,
              style: FilledButton.styleFrom(
                backgroundColor: canStart && !isLoading
                    ? colors.primaryAction
                    : colors.divider,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: isLoading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        // The button's own background falls back to
                        // colors.divider while loading (see backgroundColor
                        // above), so the spinner uses the same dim tone the
                        // theme already uses for disabled button content,
                        // rather than a fixed white that vanishes on a pale
                        // Light Theme divider.
                        color: colors.tertiaryText,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            l10n.practiceStartButton,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// Topic Drill truthfulness: a small, honest inline explanation for why
  /// Start is currently disabled — never a silent dead end. Returns null
  /// whenever there's nothing to say: not a topic-scoped entry, the
  /// resolver hasn't finished yet, or the currently selected stage
  /// genuinely does have real content for this topic.
  Widget? _topicAvailabilityNotice({
    required AppLocalizations l10n,
    required AppSemanticColors colors,
    required String topicTitle,
    required String? effectiveStage,
  }) {
    final gated =
        selectedTopicId != null && selectedMode == _PracticeMode.topicDrill;
    final availability = topicDrillAvailabilityByStage;
    if (!gated || availability == null || effectiveStage == null) return null;
    if (availability[effectiveStage] ?? false) return null;

    final otherStages =
        availability.entries.where((e) => e.value).map((e) => e.key).toList();
    final message = otherStages.isEmpty
        ? l10n.practiceTopicUnavailableEverywhere(topicTitle)
        : l10n.practiceTopicUnavailableForStage(
            topicTitle,
            effectiveStage,
            otherStages.join(', '),
          );
    return Container(
      key: const Key('practiceTopicUnavailableNotice'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: colors.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colors.secondaryText, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Selectable control ───────────────────────────────────────────────────────

/// Practice Accessibility Closure (F-3): every single-choice practice
/// control — stage, exam, mode and question-count chips, and the answer
/// options — is one merged semantics node carrying its visible name, the
/// button role, its selected state within a single-choice group, its
/// enabled state and its tap action. This is the same pattern as the
/// Reading Size picker (Settings > Accessibility). InkWell rather than
/// GestureDetector gives keyboard focus, a visible focus highlight (the
/// callers paint with Ink, so the highlight is not hidden under an opaque
/// Container) and Enter/Space activation.
///
/// For answer options, `selected` is only the learner's current choice; it
/// never says whether that choice is correct.
class _SelectableControl extends StatelessWidget {
  const _SelectableControl({
    super.key,
    required this.selected,
    required this.onTap,
    required this.borderRadius,
    required this.child,
    this.semanticsLabel,
    this.semanticsValue,
    this.liveRegion = false,
  });

  final bool selected;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  /// Replaces the merged visible text as the node's name. Callers that set
  /// it wrap their visible text in ExcludeSemantics so it is not read twice.
  final String? semanticsLabel;

  /// Read after the name (a value, not a hint, so it is spoken even when
  /// TalkBack usage hints are off). Used for post-Check answer feedback.
  final String? semanticsValue;
  final bool liveRegion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        inMutuallyExclusiveGroup: true,
        selected: selected,
        enabled: onTap != null,
        label: semanticsLabel,
        value: semanticsValue,
        liveRegion: liveRegion,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: borderRadius,
            child: child,
          ),
        ),
      ),
    );
  }
}

// ─── Mode Card ────────────────────────────────────────────────────────────────

class _ModeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return _SelectableControl(
      selected: selected,
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? colors.primaryAction.withValues(alpha: 0.14)
              : colors.cardSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? colors.accent : colors.divider,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: selected
                    ? colors.primaryAction.withValues(alpha: 0.22)
                    : colors.divider,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: selected ? colors.accent : colors.secondaryText,
                size: 32,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: colors.primaryText,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: colors.secondaryText, fontSize: 13),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.chevron_right,
              color: selected ? colors.accent : colors.tertiaryText,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Session View ─────────────────────────────────────────────────────────────

class _SessionView extends StatelessWidget {
  final List<QuestionItem> questions;
  final Map<String, GraphQuestion> graphsByQuestionId;
  final Map<String, String> topicIdsByQuestionId;
  final String? sessionTopicId;
  final int currentIndex;
  final int? selectedOption;
  final bool checked;
  final ValueChanged<int> onOptionSelected;
  final Future<void> Function() onCheck;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final int? secondsRemaining;

  const _SessionView({
    required this.questions,
    required this.graphsByQuestionId,
    required this.topicIdsByQuestionId,
    required this.sessionTopicId,
    required this.currentIndex,
    required this.selectedOption,
    required this.checked,
    required this.onOptionSelected,
    required this.onCheck,
    required this.onNext,
    required this.onBack,
    this.secondsRemaining,
  });

  static String _formatSeconds(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }

  static const List<String> _labels = ['A', 'B', 'C', 'D'];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final question = questions[currentIndex];
    final graph = graphsByQuestionId[question.id];
    final isLast = currentIndex == questions.length - 1;
    final isCorrectAnswer = checked && selectedOption == question.correctIndex;
    final compactLandscape = AppResponsive.isCompactLandscapePhone(context);

    // Practice Accessibility Closure (F-5a): Exit is one merged button node
    // named by its visible label (the arrow icon has no semantics of its
    // own). InkWell rather than GestureDetector gives keyboard focus and
    // Enter/Space activation; onBack still opens the same confirmation.
    final exitControl = MergeSemantics(
      key: const Key('practiceExitControl'),
      child: Semantics(
        button: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_back, color: colors.primaryText, size: 20),
                const SizedBox(width: 6),
                Text(
                  l10n.practiceExit,
                  style: TextStyle(
                    color: colors.primaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final Widget? timerBadge = secondsRemaining == null
        ? null
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            // Critical countdown (<=30s) stays a fixed dark-red
            // badge regardless of theme, same treatment as other
            // fixed status badges in this sprint.
            decoration: BoxDecoration(
              color: secondsRemaining! <= 30
                  ? const Color(0xFF3A0E0C)
                  : colors.primaryAction.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.timer,
                  size: 14,
                  color: secondsRemaining! <= 30
                      ? const Color(0xFFFF3B30)
                      : colors.accent,
                ),
                const SizedBox(width: 4),
                Text(
                  _formatSeconds(secondsRemaining!),
                  style: TextStyle(
                    color: secondsRemaining! <= 30
                        ? const Color(0xFFFF3B30)
                        : colors.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );

    final questionCounter = Text(
      l10n.practiceQuestionOf(currentIndex + 1),
      textAlign: TextAlign.end,
      style: TextStyle(color: colors.secondaryText, fontSize: 14),
    );

    // Top bar: Exit + optional countdown + question number. The trailing
    // group is end-aligned in the remaining width and the counter may wrap,
    // so very large system text never overflows the row; when everything
    // fits, the layout is the same as the old Spacer-based row.
    final topBar = Row(
      children: [
        exitControl,
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (timerBadge != null) ...[
                timerBadge,
                const SizedBox(width: 10),
              ],
              Flexible(child: questionCounter),
            ],
          ),
        ),
      ],
    );

    final topicPill = _TopicPill(
      questionTopicId: topicIdsByQuestionId[question.id],
      sessionTopicId: sessionTopicId,
      rawTopic: question.topic,
    );

    final questionCard = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        MathNotationFormatter.format(question.question),
        style: TextStyle(
          color: colors.primaryText,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
      ),
    );

    final options = List.generate(question.options.length, (i) {
      final label = i < _labels.length ? _labels[i] : '${i + 1}';
      final isSelected = selectedOption == i;
      final isCorrectOption = checked && i == question.correctIndex;
      final isWrongOption = checked && isSelected && i != question.correctIndex;

      final Color borderColor;
      final Color bgColor;
      final Color labelBgColor;
      final Color labelTextColor;
      final double borderWidth;

      if (isCorrectOption) {
        borderColor = colors.success;
        bgColor = colors.success.withValues(alpha: 0.12);
        labelBgColor = colors.success.withValues(alpha: 0.22);
        labelTextColor = colors.success;
        borderWidth = 2;
      } else if (isWrongOption) {
        borderColor = colors.error;
        bgColor = colors.error.withValues(alpha: 0.12);
        labelBgColor = colors.error.withValues(alpha: 0.22);
        labelTextColor = colors.error;
        borderWidth = 2;
      } else if (isSelected) {
        borderColor = colors.accent;
        bgColor = colors.primaryAction.withValues(alpha: 0.12);
        labelBgColor = colors.primaryAction.withValues(alpha: 0.22);
        labelTextColor = colors.accent;
        borderWidth = 2;
      } else {
        borderColor = colors.divider;
        bgColor = colors.cardSurface;
        labelBgColor = colors.divider;
        labelTextColor = colors.secondaryText;
        borderWidth = 1;
      }

      // Accessible correctness feedback: only after Check, and only on the
      // learner's own choice, the node gains the same localised feedback
      // the mascot card shows (success / encouragement), so the result is
      // not carried by colour and icons alone. It is a live region at that
      // moment, so the change is announced once; before Check no option
      // carries any correctness information.
      final String? feedback = checked && isSelected
          ? (isCorrectOption ? l10n.mascotSuccess : l10n.mascotEncouragement)
          : null;

      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        // F-3: one node per option — "A, <option text>", button, selected
        // only for the learner's current choice.
        child: _SelectableControl(
          key: Key('practiceOption$i'),
          selected: isSelected,
          semanticsValue: feedback,
          liveRegion: feedback != null,
          onTap: checked ? null : () => onOptionSelected(i),
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: labelBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: labelTextColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    MathNotationFormatter.format(question.options[i]),
                    style: TextStyle(color: colors.primaryText, fontSize: 15),
                  ),
                ),
                if (isCorrectOption)
                  Icon(Icons.check_circle, color: colors.success, size: 20),
                if (isWrongOption)
                  Icon(Icons.cancel, color: colors.error, size: 20),
              ],
            ),
          ),
        ),
      );
    });

    // Explanation (shown after checking)
    final Widget? explanation =
        checked && question.explanation.trim().isNotEmpty
            ? Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.elevatedSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.practiceExplanation,
                      style: TextStyle(
                        color: colors.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      MathNotationFormatter.format(question.explanation),
                      style: TextStyle(
                        color: colors.secondaryText,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              )
            : null;

    // Check Answer / Next Question button
    final actionButton = FilledButton(
      onPressed:
          checked ? onNext : (selectedOption != null ? () => onCheck() : null),
      style: FilledButton.styleFrom(
        backgroundColor: checked
            ? colors.success
            : (selectedOption != null ? colors.primaryAction : colors.divider),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(
        checked
            ? (isLast ? l10n.practiceFinishSession : l10n.practiceNextQuestion)
            : l10n.practiceCheckAnswer,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );

    return Stack(
      children: [
        if (compactLandscape)
          // Practice Accessibility Closure (L-1): at Pixel 6a-class compact
          // landscape with large system text (Android 2.0x), the stacked
          // layout below left a ~30 px answer band, and the question
          // scrolled away whenever the options were scrolled. Here the
          // same pieces are arranged differently — no text is shrunk:
          //  * one single-line header (Exit, timer, question number);
          //  * the topic, question, graph, explanation and correct-answer
          //    badge scroll in their own left pane, so the question stays
          //    readable while the options move;
          //  * the options scroll in the right pane, directly above Check /
          //    Next, which is pinned and grows with the text;
          //  * both panes are rebuilt per question, so question 2 starts at
          //    its question and first option instead of inheriting question
          //    1's scroll offset (the "no option visible" symptom).
          // The two scroll views sit side by side, never nested. Portrait,
          // tablet and desktop keep the original stacked layout.
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              topBar,
              const SizedBox(height: 8),
              Expanded(
                child: Row(
                  key: ValueKey<int>(currentIndex),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        key: const Key('practiceQuestionPane'),
                        primary: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: topicPill,
                            ),
                            const SizedBox(height: 8),
                            // D2.1: a correct answer still gets visible
                            // recognition at this viewport — the small
                            // inline badge, never the fixed-height
                            // MascotCard, never an overlay.
                            if (isCorrectAnswer) ...[
                              const _CompactCorrectBadge(),
                              const SizedBox(height: 10),
                            ],
                            questionCard,
                            if (graph != null) ...[
                              const SizedBox(height: 14),
                              SimpleGraphCard(graph: graph),
                            ],
                            if (explanation != null) ...[
                              const SizedBox(height: 14),
                              explanation,
                            ],
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              key: const Key('practiceOptionsPane'),
                              primary: false,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: options,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 54),
                            child: actionButton,
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              topBar,
              const SizedBox(height: 14),
              // Topic pill
              Align(alignment: Alignment.centerLeft, child: topicPill),
              const SizedBox(height: 12),
              // D2.1 corrective pass: the mascot/progress card is decorative
              // (progress/encouragement), not required to answer a
              // question, so compact landscape (above) drops it to give the
              // question and options their space back; portrait, tablet
              // and desktop keep it. The confetti overlay paints over
              // everything, not in this column, so it's unaffected.
              const MascotCard(compact: true),
              const SizedBox(height: 12),
              // Scrollable question + options. Keyed per question so each
              // new question starts at its top; selecting an answer or
              // checking it (which reveals the explanation) keeps the
              // position, since neither changes currentIndex.
              Expanded(
                child: SingleChildScrollView(
                  key: ValueKey<String>('practicePortraitScroll-$currentIndex'),
                  primary: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      questionCard,
                      const SizedBox(height: 14),
                      if (graph != null) ...[
                        SimpleGraphCard(graph: graph),
                        const SizedBox(height: 14),
                      ],
                      ...options,
                      if (explanation != null) explanation,
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(height: 54, child: actionButton),
              const SizedBox(height: 8),
            ],
          ),
        // D2.1 rewards-integrity fix: this used to fire on every correct
        // answer via a local per-question counter — confetti belongs to a
        // genuine milestone, not routine progress. It's now driven by
        // MascotFuelService's own celebrationSerial, which only advances
        // when the daily mission target is actually reached (see
        // MascotFuelService.incrementDailyMission) — the same signal
        // Home's daily-mission card already celebrates on. RewardConfetti
        // itself already gates on the Rewards preference, Reduce Motion,
        // and the platform's reduced-animations setting.
        Positioned.fill(
          child: IgnorePointer(
            child: ValueListenableBuilder<int>(
              valueListenable: MascotFuelService.instance.celebrationSerial,
              // No per-value Key: RewardConfetti's State must stay mounted
              // across serial changes so it can tell a genuine new
              // milestone (didUpdateWidget) apart from a fresh mount —
              // see reward_confetti.dart. resetSignal: currentIndex means
              // Next Question immediately clears any in-progress
              // celebration rather than waiting out its auto-hide timer;
              // Finish/Exit replace _SessionView entirely (summary/setup/
              // unavailable view), which disposes this widget outright.
              builder: (context, serial, _) => RewardConfetti(
                serial: serial,
                resetSignal: currentIndex,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Practice Accessibility Closure (F-5b): the session's topic heading.
///
/// Resolved deterministically from the topic catalog, first match wins:
///  1. the current question's canonical `topicId` tag;
///  2. the topic the session was filtered to (Topic Drill, or a Topic-Hub
///     Quick Start), when the question carries no usable tag;
///  3. the question's stored skill/topic label, only when the catalog maps
///     it explicitly (an id or alias, e.g. "Fractions multiply/divide");
///  4. otherwise the existing localised "Mixed Review" label.
/// A candidate counts only when the catalog has a real display entry for
/// it, so a missing, blank or unknown id simply falls through. The heading
/// never shows a raw internal id (e.g. `fractions_of_amount`) and never an
/// id reformatted into a made-up title. Nothing here is written back: the
/// question's stored topic and the session's topic id are unchanged, so
/// progress and analytics keep their stable ids.
///
/// The lookup is created once per (inputs, locale) in State rather than in
/// build, so rebuilds (e.g. the Timed Challenge countdown) neither repeat
/// the catalog lookup nor make the heading flicker; it re-resolves only
/// when the question (or locale) actually changes.
class _TopicPill extends StatefulWidget {
  const _TopicPill({
    required this.questionTopicId,
    required this.sessionTopicId,
    required this.rawTopic,
  });

  final String? questionTopicId;
  final String? sessionTopicId;
  final String rawTopic;

  @override
  State<_TopicPill> createState() => _TopicPillState();
}

/// Number of topic-heading catalog lookups started — lets tests prove that
/// rebuilds such as the countdown tick do not repeat the lookup.
@visibleForTesting
int debugPracticeTopicHeadingLookups = 0;

class _TopicPillState extends State<_TopicPill> {
  Future<String?>? _title;
  (String?, String?, String)? _forInputs;
  Locale? _forLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _refresh();
  }

  @override
  void didUpdateWidget(_TopicPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    _refresh();
  }

  void _refresh() {
    final locale = Localizations.localeOf(context);
    final inputs = (
      widget.questionTopicId,
      widget.sessionTopicId,
      widget.rawTopic,
    );
    if (_title != null && _forInputs == inputs && _forLocale == locale) {
      return;
    }
    _forInputs = inputs;
    _forLocale = locale;
    debugPracticeTopicHeadingLookups++;
    _title = _resolve(inputs, locale);
  }

  static Future<String?> _resolve(
    (String?, String?, String) inputs,
    Locale locale,
  ) async {
    final (questionTopicId, sessionTopicId, rawTopic) = inputs;
    final catalog = TopicCatalogService.instance;
    await catalog.load();
    final candidates = <String?>[
      questionTopicId,
      sessionTopicId,
      rawTopic.isEmpty ? 'mixed_review' : catalog.idForRawLabel(rawTopic),
    ];
    for (final id in candidates) {
      if (id == null || id.trim().isEmpty) continue;
      final display = await catalog.byId(id, locale);
      // byId echoes the id itself as the title when there is no entry.
      if (display.title != id) return display.title;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return FutureBuilder<String?>(
      future: _title,
      builder: (context, snapshot) {
        // Nothing (rather than a placeholder) for the moment the lookup
        // takes, so no wrong title ever flashes.
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        return Container(
          key: const Key('practiceTopicPill'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: colors.primaryAction.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            snapshot.data ?? l10n.practiceMixedReview,
            style: TextStyle(
              color: colors.accent,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      },
    );
  }
}

/// D2.1 — the compact-landscape replacement for MascotCard's correct-
/// answer recognition: a small, inline, non-blocking badge (icon + the
/// same `mascotSuccess` message the full card already shows), never an
/// overlay, so it can never sit over the question, options, or the
/// Check/Next/Finish button — it just takes its own modest row height in
/// the same Column those controls are in. Deliberately separate from
/// [RewardConfetti]: this shows on every correct answer (routine positive
/// feedback), confetti stays reserved for a genuine milestone.
class _CompactCorrectBadge extends StatelessWidget {
  const _CompactCorrectBadge();

  bool get _reduceMotion => LocalPreferencesService.instance.reduceMotion.value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    // Visual only: the same message is carried, once, by the learner's
    // chosen option after Check (see _SessionView options).
    return ExcludeSemantics(
      child: AnimatedSwitcher(
        duration: _reduceMotion || MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        child: Container(
          key: const Key('compactCorrectBadge'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: colors.success.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.success.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.sentiment_satisfied_alt,
                color: colors.success,
                size: 20,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  // Wraps rather than ellipsizing: the badge now sits at the
                  // top of the scrollable question pane (half the width), so
                  // large system text gets extra lines, never a cut message.
                  l10n.mascotSuccess,
                  style: TextStyle(
                    color: colors.success,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Summary View ─────────────────────────────────────────────────────────────

/// D2 — the truthful, non-blank, non-dead-end outcome for
/// [_ScreenState.unavailable]. Deliberately minimal: one plain-language
/// statement of the truth, no fabricated "coming soon" promise, one
/// existing-pattern recovery action (back to setup, where a different mode
/// or topic can be chosen) — reuses the same visual language as
/// [_SummaryView] rather than introducing a new app-wide error framework.
class _UnavailableView extends StatelessWidget {
  final _UnavailableReason reason;
  final VoidCallback onBack;

  const _UnavailableView({required this.reason, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final detail = reason == _UnavailableReason.topic
        ? l10n.practiceTopicDrillEmpty
        : l10n.practiceNoQuestions;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colors.cardSurface,
                borderRadius: BorderRadius.circular(36),
                border: Border.all(color: colors.divider),
              ),
              child: Icon(
                Icons.search_off,
                color: colors.secondaryText,
                size: 36,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.practiceUnavailableTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.secondaryText, fontSize: 14),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onBack,
              child: Text(l10n.practiceUnavailableAction),
            ),
          ],
        ),
      ),
    );
  }
}

/// MI-PRODUCT-23A: which feedback line the practice summary shows. `full`
/// only when every answer was correct; `low` when fewer than half were
/// (including none), so a 0% session is never praised; `partial` otherwise.
enum PracticeSummaryBand { low, partial, full }

@visibleForTesting
PracticeSummaryBand practiceSummaryBand(int correctCount, int totalCount) {
  if (totalCount > 0 && correctCount >= totalCount) {
    return PracticeSummaryBand.full;
  }
  if (correctCount * 2 < totalCount) return PracticeSummaryBand.low;
  return PracticeSummaryBand.partial;
}

class _SummaryView extends StatelessWidget {
  final int correctCount;
  final int totalCount;
  final VoidCallback onClose;
  final Future<AliRecommendation>? recommendation;
  final void Function(AliRecommendation) onStartRecommendation;

  const _SummaryView({
    required this.correctCount,
    required this.totalCount,
    required this.onClose,
    required this.recommendation,
    required this.onStartRecommendation,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom +
        kBottomNavigationBarHeight +
        AppSpacing.xl;
    final percent =
        totalCount == 0 ? 0 : ((correctCount / totalCount) * 100).round();

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A2015),
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(color: colors.success, width: 2),
                  ),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: colors.success,
                    size: 44,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.practiceSummaryTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.primaryText,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              // MI-PRODUCT-23A: at large text sizes the 44 pt headline broke
              // mid-word ("accurac/y"). Lay it out on one line and scale it
              // down only when it would not fit the width.
              FittedBox(
                key: const ValueKey('practiceSummaryAccuracyHeadline'),
                fit: BoxFit.scaleDown,
                child: Text(
                  l10n.practiceSummaryAccuracy(percent),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: TextStyle(
                    color: colors.success,
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.practiceSummaryCorrect(correctCount, totalCount),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.secondaryText,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.cardSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.divider),
                ),
                child: Text(
                  switch (practiceSummaryBand(correctCount, totalCount)) {
                    PracticeSummaryBand.low =>
                      l10n.practiceSummaryEncouragementLow,
                    PracticeSummaryBand.partial =>
                      l10n.practiceSummaryEncouragement,
                    PracticeSummaryBand.full =>
                      l10n.practiceSummaryEncouragementFull,
                  },
                  key: const ValueKey('practiceSummaryEncouragement'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.secondaryText,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ),
              if (recommendation != null) ...[
                const SizedBox(height: 16),
                _AliRecommendationCard(
                  recommendation: recommendation!,
                  onStart: onStartRecommendation,
                ),
              ],
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: onClose,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primaryAction,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    l10n.practiceSummaryClose,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            // Session-complete is itself the milestone this celebrates —
            // this screen is built fresh, once, exactly when a session
            // finishes, so it opts into autoplayOnMount rather than
            // waiting to observe a serial change (see reward_confetti.dart
            // class doc). serial is a fixed one-shot value here; the
            // widget's own bounded timer clears it shortly after, and
            // disposing this whole screen (Close) tears it down outright.
            child: RewardConfetti(
              serial: 1,
              autoplayOnMount: correctCount > 0,
            ),
          ),
        ),
      ],
    );
  }
}

/// MI-PRODUCT-23: the ALI next step on the practice summary. Shows only
/// what the deterministic rules in `ali_learning_recommendation.dart`
/// produced; renders nothing while loading or if the evaluation failed,
/// and offers an action only for a recommendation whose Topic Drill was
/// confirmed available.
class _AliRecommendationCard extends StatefulWidget {
  const _AliRecommendationCard({
    required this.recommendation,
    required this.onStart,
  });

  final Future<AliRecommendation> recommendation;
  final void Function(AliRecommendation) onStart;

  @override
  State<_AliRecommendationCard> createState() => _AliRecommendationCardState();
}

class _AliRecommendationCardState extends State<_AliRecommendationCard> {
  AliRecommendation? _value;
  String? _topicTitle;
  Locale? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_locale == locale) return;
    _locale = locale;
    _resolve(locale);
  }

  Future<void> _resolve(Locale locale) async {
    try {
      final value = await widget.recommendation;
      final topicId = value.topicId;
      final title = topicId == null
          ? null
          : (await TopicCatalogService.instance.byId(topicId, locale)).title;
      if (!mounted || _locale != locale) return;
      setState(() {
        _value = value;
        _topicTitle = title;
      });
    } catch (_) {
      // Fail closed: no recommendation rather than a guessed one.
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = _value;
    if (value == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final topic = _topicTitle ?? '';
    final evidence = value.evidence;

    final String? heading;
    final List<String> lines;
    switch (value.kind) {
      case AliRecommendationKind.practiseTopic:
        heading = l10n.aliRecommendationPractiseHeading(topic);
        lines = [
          l10n.aliRecommendationPractiseReason(
              evidence!.correct, evidence.answered, topic),
          if (evidence.mistakesRepeated) l10n.aliRecommendationRepeatedNote,
        ];
      case AliRecommendationKind.tryNewTopic:
        heading = l10n.aliRecommendationTryHeading(topic);
        lines = [l10n.aliRecommendationTryReason(topic, value.stage!)];
      case AliRecommendationKind.needMoreEvidence:
        heading = null;
        lines = [l10n.aliRecommendationNeedMoreEvidence];
      case AliRecommendationKind.onTrack:
        heading = null;
        lines = [l10n.aliRecommendationOnTrack];
    }

    return Container(
      key: const Key('aliRecommendationCard'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.aliRecommendationTitle,
              style: TextStyle(
                color: colors.secondaryText,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (heading != null) ...[
            const SizedBox(height: 6),
            Text(
              heading,
              style: TextStyle(
                color: colors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          for (final line in lines) ...[
            const SizedBox(height: 6),
            Text(
              line,
              style: TextStyle(
                color: colors.primaryText,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
          if (value.hasAction) ...[
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: OutlinedButton(
                key: const Key('aliRecommendationStart'),
                onPressed: () => widget.onStart(value),
                child: Text(
                  l10n.aliRecommendationStartAction(topic),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            l10n.aliRecommendationBasis,
            style: TextStyle(
              color: colors.secondaryText,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
