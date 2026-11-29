import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';

import '../../models/lesson/lesson.dart';
import '../../models/lesson/lesson_assessment.dart';
import '../../services/lesson_practice_resolver.dart';
import '../../services/lesson_progress_service.dart';
import '../../services/ratio_foundations_progress_service.dart';
import '../../shared/theme/app_spacing.dart';
import '../../shared/theme/app_theme.dart';
import 'lesson_widgets.dart';

/// Practice and Results steps of the lesson journey.
///
/// Plays one fixed session, rotating through `Lesson.practiceSessions`:
/// the original assessment pack's sessions (LC-2; multiple choice and typed
/// answers across every objective), then the referenced bank sessions
/// (LC-1; marked with the same rule as `PracticeScreen`). The lesson's own
/// step-by-step explanation is shown after every Check. It does not use or
/// change the main practice engine. Back, and "Back to lesson" on the
/// results, return to the lesson.
class LessonPracticeScreen extends StatelessWidget {
  const LessonPracticeScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  Widget build(BuildContext context) => LessonLoader(
        lessonId: lessonId,
        builder: (context, lesson) => _PracticeView(lesson: lesson),
      );
}

class _PracticeView extends StatefulWidget {
  const _PracticeView({required this.lesson});

  final Lesson lesson;

  @override
  State<_PracticeView> createState() => _PracticeViewState();
}

class _PracticeViewState extends State<_PracticeView> {
  List<LessonPracticeEntry>? _entries;
  LessonPracticeSessionRef? _session;
  int _index = 0;
  int? _selected;
  final TextEditingController _typed = TextEditingController();
  bool _typedInvalid = false;
  LessonAnswerOutcome? _outcome;
  bool _attemptRecorded = false;
  bool _showResults = false;
  final List<bool> _results = [];

  Lesson get _lesson => widget.lesson;
  bool get _checked => _outcome != null;

  @override
  void initState() {
    super.initState();
    _typed.addListener(_onTypedChanged);
    _startSession();
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _onTypedChanged() {
    if (_typedInvalid) setState(() => _typedInvalid = false);
    // Rebuild so Check enables as soon as there is something to check.
    setState(() {});
  }

  Future<void> _startSession() async {
    final progress = LessonProgressService.instance;
    await progress.init();
    await progress.refreshForScopeChange();
    // Ratio Foundations evidence is read (never written) for objectives
    // the assessment pack maps it to.
    final rf = RatioFoundationsProgressService.instance;
    await rf.init();
    await rf.refreshForScopeChange();
    final sessions = _lesson.practiceSessions;
    final sessionIndex =
        progress.nextSessionIndex(_lesson.lessonId, sessions.length);
    final entries =
        await LessonPracticeResolver.resolveEntries(_lesson, sessionIndex);
    if (!mounted) return;
    setState(() {
      _session = sessions[sessionIndex];
      _entries = entries;
      _index = 0;
      _resetQuestion();
      _attemptRecorded = false;
      _showResults = false;
      _results.clear();
    });
  }

  void _resetQuestion() {
    _selected = null;
    _outcome = null;
    _typedInvalid = false;
    _typed.removeListener(_onTypedChanged);
    _typed.clear();
    _typed.addListener(_onTypedChanged);
  }

  bool get _canCheck {
    if (_checked) return false;
    final entry = _entries![_index];
    return entry.isTyped ? _typed.text.trim().isNotEmpty : _selected != null;
  }

  Future<void> _check() async {
    if (!_canCheck) return;
    final entry = _entries![_index];
    final outcome = entry.isTyped
        ? entry.markTyped(_typed.text)
        : entry.markChoice(_selected!);
    if (!outcome.isMarked) {
      // Unreadable input is explained, not marked and not recorded.
      setState(() => _typedInvalid = true);
      return;
    }
    setState(() {
      _outcome = outcome;
      _results.add(outcome.isCorrect);
    });
    final progress = LessonProgressService.instance;
    final session = _session!;
    if (!_attemptRecorded) {
      _attemptRecorded = true;
      await progress.recordPracticeAttempted(
        lessonId: _lesson.lessonId,
        contentVersion: _lesson.contentVersion,
        setId: session.setId,
        sessionIndex: session.setSessionIndex,
      );
    }
    await progress.recordQuestionAnswered(
      lessonId: _lesson.lessonId,
      contentVersion: _lesson.contentVersion,
      objectiveId: entry.objectiveId,
      contentRef: entry.contentRef,
      sourceQuestionId: entry.sourceQuestionId,
      correct: outcome.isCorrect,
      itemContentVersion: entry.assessmentItem?.contentVersion,
      answerFormat: entry.assessmentItem?.format.wireValue,
      detail: outcome == LessonAnswerOutcome.equivalentNotSimplest
          ? 'equivalent_not_simplest'
          : null,
    );
  }

  Future<void> _next() async {
    final entries = _entries!;
    if (_index + 1 < entries.length) {
      setState(() {
        _index++;
        _resetQuestion();
      });
      return;
    }
    final session = _session!;
    await LessonProgressService.instance.recordPracticeSessionCompleted(
      lessonId: _lesson.lessonId,
      contentVersion: _lesson.contentVersion,
      setId: session.setId,
      sessionIndex: session.setSessionIndex,
      correctCount: _results.where((r) => r).length,
      questionCount: entries.length,
    );
    if (!mounted) return;
    setState(() => _showResults = true);
  }

  void _backToLesson() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(lessonPath(_lesson.lessonId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final entries = _entries;
    final bottom = MediaQuery.viewPaddingOf(context).bottom + 24;

    Widget body;
    if (entries == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (entries.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.lessonPracticeUnavailable,
              key: const Key('lessonPracticeUnavailable'),
              style: TextStyle(color: colors.secondaryText),
            ),
            const SizedBox(height: 16),
            LessonSecondaryButton(
              label: l10n.lessonBackToLesson,
              icon: Icons.arrow_back,
              onPressed: _backToLesson,
            ),
          ],
        ),
      );
    } else if (_showResults) {
      body = SingleChildScrollView(
        key: const PageStorageKey<String>('lessonPracticeResults'),
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottom),
        child: _ResultsView(
          lesson: _lesson,
          correct: _results.where((r) => r).length,
          total: entries.length,
          onAgain: () {
            setState(() => _entries = null);
            _startSession();
          },
          onBack: _backToLesson,
        ),
      );
    } else {
      body = SingleChildScrollView(
        // Keyed per question so each new question starts at the top.
        key: ValueKey('lessonPracticeQuestion-$_index'),
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottom),
        child: _QuestionView(
          lesson: _lesson,
          entry: entries[_index],
          index: _index,
          total: entries.length,
          selected: _selected,
          typed: _typed,
          typedInvalid: _typedInvalid,
          outcome: _outcome,
          canCheck: _canCheck,
          onSelect: (i) => setState(() => _selected = i),
          onCheck: _check,
          onNext: _next,
        ),
      );
    }

    return LessonScaffold(
      title: l10n.lessonPracticeTitle,
      fallbackLocation: lessonPath(_lesson.lessonId),
      body: body,
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.lesson,
    required this.entry,
    required this.index,
    required this.total,
    required this.selected,
    required this.typed,
    required this.typedInvalid,
    required this.outcome,
    required this.canCheck,
    required this.onSelect,
    required this.onCheck,
    required this.onNext,
  });

  final Lesson lesson;
  final LessonPracticeEntry entry;
  final int index;
  final int total;
  final int? selected;
  final TextEditingController typed;
  final bool typedInvalid;
  final LessonAnswerOutcome? outcome;
  final bool canCheck;
  final ValueChanged<int> onSelect;
  final VoidCallback onCheck;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final checked = outcome != null;
    final isLast = index + 1 == total;
    final objectiveLabel =
        lesson.assessment?.objectiveLabels[entry.objectiveId];

    final String feedback = switch (outcome) {
      LessonAnswerOutcome.correct => l10n.lessonAnswerCorrect,
      LessonAnswerOutcome.equivalentNotSimplest =>
        l10n.lessonAnswerNotSimplest(entry.answerText),
      _ => l10n.lessonAnswerIncorrect(entry.answerText),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LessonStatusNotes(lesson: lesson),
        if (objectiveLabel != null) ...[
          Text(
            l10n.lessonPracticeObjective(objectiveLabel),
            key: const Key('lessonPracticeObjective'),
            style: TextStyle(
              color: colors.accent,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
        ],
        Text(
          l10n.lessonPracticeProgress(index + 1, total),
          key: const Key('lessonPracticeProgress'),
          style: TextStyle(color: colors.secondaryText, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            entry.prompt,
            key: const Key('lessonPracticeStem'),
            style: TextStyle(
              color: colors.primaryText,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (entry.isTyped)
          _TypedAnswerField(
            entry: entry,
            controller: typed,
            invalid: typedInvalid,
            enabled: !checked,
            onSubmit: onCheck,
          )
        else
          for (var i = 0; i < entry.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OptionTile(
                key: ValueKey('lessonPracticeOption-$i'),
                text: entry.options[i],
                selected: selected == i,
                checked: checked,
                isCorrectOption: i == entry.correctIndex,
                onTap: checked ? null : () => onSelect(i),
              ),
            ),
        const SizedBox(height: AppSpacing.md),
        if (!checked)
          LessonPrimaryButton(
            key: const Key('lessonPracticeCheckButton'),
            label: l10n.lessonPracticeCheck,
            icon: Icons.check,
            onPressed: canCheck ? onCheck : null,
          )
        else ...[
          Semantics(
            liveRegion: true,
            child: Container(
              key: const Key('lessonPracticeFeedback'),
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (outcome!.isCorrect ? colors.success : colors.warning)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                feedback,
                style: TextStyle(
                  color: colors.primaryText,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          LessonCard(
            key: const Key('lessonPracticeExplanation'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LessonHeading(l10n.lessonExplanationHeading, size: 16),
                const SizedBox(height: 8),
                for (var s = 0; s < entry.explanationSteps.length; s++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: MergeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.lessonStepLabel(s + 1),
                            style: TextStyle(
                              color: colors.accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            entry.explanationSteps[s],
                            style: TextStyle(
                              color: colors.primaryText,
                              fontSize: 15,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          LessonPrimaryButton(
            key: const Key('lessonPracticeNextButton'),
            label: isLast
                ? l10n.lessonPracticeSeeResults
                : l10n.lessonPracticeNext,
            onPressed: onNext,
          ),
        ],
      ],
    );
  }
}

/// Typed answer (LC-2). A labelled text field, so TalkBack announces the
/// label, the helper text and any error; the keyboard's Done action runs
/// Check. Unreadable input shows an error and is not marked.
class _TypedAnswerField extends StatelessWidget {
  const _TypedAnswerField({
    required this.entry,
    required this.controller,
    required this.invalid,
    required this.enabled,
    required this.onSubmit,
  });

  final LessonPracticeEntry entry;
  final TextEditingController controller;
  final bool invalid;
  final bool enabled;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final isRatio = entry.format == LessonAnswerFormat.ratio;
    return TextField(
      key: const Key('lessonPracticeTypedAnswer'),
      controller: controller,
      enabled: enabled,
      // A ratio needs ':', which numeric keypads do not offer.
      keyboardType: isRatio ? TextInputType.text : TextInputType.number,
      textInputAction: TextInputAction.done,
      autocorrect: false,
      enableSuggestions: false,
      onSubmitted: (_) => onSubmit(),
      style: TextStyle(color: colors.primaryText, fontSize: 18),
      decoration: InputDecoration(
        labelText: entry.inputLabel,
        helperText:
            isRatio ? l10n.lessonTypedRatioHint : l10n.lessonTypedIntegerHint,
        helperMaxLines: 3,
        errorText: invalid
            ? (isRatio
                ? l10n.lessonTypedInvalidRatio
                : l10n.lessonTypedInvalidInteger)
            : null,
        errorMaxLines: 3,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

/// One answer option. Exposes selected state in a mutually exclusive group
/// (the F-3 convention) and, after Check, states which option is correct
/// and which was the learner's wrong choice, without relying on colour.
class _OptionTile extends StatelessWidget {
  const _OptionTile({
    super.key,
    required this.text,
    required this.selected,
    required this.checked,
    required this.isCorrectOption,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final bool checked;
  final bool isCorrectOption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    String? value;
    IconData? icon;
    Color border = selected ? colors.accent : colors.divider;
    if (checked && isCorrectOption) {
      value = l10n.lessonOptionCorrect;
      icon = Icons.check_circle;
      border = colors.success;
    } else if (checked && selected) {
      value = l10n.lessonOptionYourAnswer;
      icon = Icons.cancel_outlined;
      border = colors.error;
    }
    return MergeSemantics(
      child: Semantics(
        button: true,
        inMutuallyExclusiveGroup: true,
        selected: selected,
        enabled: onTap != null,
        value: value,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              decoration: BoxDecoration(
                color: selected
                    ? colors.accent.withValues(alpha: 0.10)
                    : colors.cardSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border, width: selected ? 2 : 1),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          text,
                          style: TextStyle(
                            color: colors.primaryText,
                            fontSize: 16,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
                      if (icon != null) ...[
                        const SizedBox(width: 8),
                        ExcludeSemantics(
                          child: Icon(icon, color: border, size: 22),
                        ),
                        const SizedBox(width: 4),
                        ExcludeSemantics(
                          child: Text(
                            value!,
                            style: TextStyle(
                              color: colors.primaryText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultsView extends StatelessWidget {
  const _ResultsView({
    required this.lesson,
    required this.correct,
    required this.total,
    required this.onAgain,
    required this.onBack,
  });

  final Lesson lesson;
  final int correct;
  final int total;
  final VoidCallback onAgain;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return Column(
      key: const Key('lessonPracticeResults'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LessonHeading(l10n.lessonResultsTitle, size: 22),
        const SizedBox(height: 8),
        Text(
          l10n.lessonResultsScore(correct, total),
          key: const Key('lessonPracticeScore'),
          style: TextStyle(
            color: colors.primaryText,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        LessonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LessonHeading(l10n.lessonEvidenceHeading, size: 16),
              for (final objective in lesson.objectives)
                _ObjectiveEvidenceRow(lesson: lesson, objective: objective),
              const SizedBox(height: 12),
              Text(
                l10n.lessonEvidenceThreshold(
                  LessonEvidenceThreshold.minCorrectGroups,
                  LessonEvidenceThreshold.minRecentCorrect,
                  LessonEvidenceThreshold.recentWindow,
                ),
                key: const Key('lessonEvidenceThresholdText'),
                style: TextStyle(color: colors.secondaryText, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.lessonEvidenceNote,
                style: TextStyle(color: colors.secondaryText, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        LessonPrimaryButton(
          key: const Key('lessonBackToLessonButton'),
          label: l10n.lessonBackToLesson,
          icon: Icons.arrow_back,
          onPressed: onBack,
        ),
        const SizedBox(height: AppSpacing.md),
        LessonSecondaryButton(
          key: const Key('lessonPractiseAgainButton'),
          label: l10n.lessonPractiseAgain,
          icon: Icons.refresh,
          onPressed: onAgain,
        ),
      ],
    );
  }
}

/// One lesson objective and its actual evidence state. Every objective is
/// listed, so an objective without counted evidence is visibly "Not
/// assessed yet" rather than silently missing. The pack's scope text says
/// exactly what the objective's evidence comes from.
class _ObjectiveEvidenceRow extends StatelessWidget {
  const _ObjectiveEvidenceRow({required this.lesson, required this.objective});

  final Lesson lesson;
  final LessonObjective objective;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final rf = RatioFoundationsProgressService.instance;
    final summary = LessonProgressService.instance.objectiveEvidence(
      lesson: lesson,
      objectiveId: objective.id,
      ratioFoundationsRecords:
          rf.isInitialized ? rf.evidenceForCurrentScope : const [],
    );
    final state = summary.state;
    final stateText = switch (state) {
      ObjectiveEvidenceState.notAssessed => l10n.lessonEvidenceNotAssessed,
      ObjectiveEvidenceState.attempted => l10n.lessonEvidenceAttempted,
      ObjectiveEvidenceState.developing => l10n.lessonEvidenceDeveloping,
      ObjectiveEvidenceState.thresholdMet => l10n.lessonEvidenceThresholdMet,
      ObjectiveEvidenceState.reassessmentRequired =>
        l10n.lessonEvidenceReassessment,
    };
    final scope = lesson.assessment?.objectiveEvidenceScopes[objective.id] ??
        (objective.id == lesson.practice.objectiveId
            ? lesson.practice.evidenceScopeText
            : null);
    return Padding(
      key: ValueKey('lessonObjectiveEvidence-${objective.id}'),
      padding: const EdgeInsets.only(top: 12),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              objective.text,
              style: TextStyle(color: colors.primaryText, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              stateText,
              key: ValueKey('lessonEvidence-${objective.id}-${state.name}'),
              style: TextStyle(
                color: colors.primaryText,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (summary.countedGroups > 0) ...[
              const SizedBox(height: 4),
              Text(
                l10n.lessonEvidenceCounts(
                    summary.correctGroups, summary.countedGroups),
                key: ValueKey('lessonEvidenceCounts-${objective.id}'),
                style: TextStyle(color: colors.secondaryText, fontSize: 13),
              ),
            ],
            if (scope != null && lesson.objectiveHasPractice(objective.id)) ...[
              const SizedBox(height: 4),
              Text(
                scope,
                key: ValueKey('lessonEvidenceScope-${objective.id}'),
                style: TextStyle(color: colors.secondaryText, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
