import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';

import '../../models/lesson/lesson.dart';
import '../../services/lesson_practice_resolver.dart';
import '../../services/lesson_progress_service.dart';
import '../../shared/theme/app_spacing.dart';
import '../../shared/theme/app_theme.dart';
import 'lesson_widgets.dart';

/// Practice and Results steps of the LC-1 journey.
///
/// Plays one fixed session of the lesson's curated questions (rotating
/// through the authored sessions), marks answers with the same rule as
/// `PracticeScreen`, and shows the lesson's original step-by-step
/// explanation after every Check. It does not use or change the main
/// practice engine. Back, and "Back to lesson" on the results, return to
/// the lesson.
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
  List<LessonPracticeQuestion>? _questions;
  int _sessionIndex = 0;
  int _index = 0;
  int? _selected;
  bool _checked = false;
  bool _attemptRecorded = false;
  bool _showResults = false;
  final List<bool> _results = [];

  Lesson get _lesson => widget.lesson;

  @override
  void initState() {
    super.initState();
    _startSession();
  }

  Future<void> _startSession() async {
    final progress = LessonProgressService.instance;
    await progress.init();
    await progress.refreshForScopeChange();
    final sessionIndex = progress.nextSessionIndex(
        _lesson.lessonId, _lesson.practice.sessions.length);
    final questions =
        await LessonPracticeResolver.resolveSession(_lesson, sessionIndex);
    if (!mounted) return;
    setState(() {
      _sessionIndex = sessionIndex;
      _questions = questions;
      _index = 0;
      _selected = null;
      _checked = false;
      _attemptRecorded = false;
      _showResults = false;
      _results.clear();
    });
  }

  Future<void> _check() async {
    final questions = _questions!;
    final current = questions[_index];
    final selected = _selected;
    if (selected == null || _checked) return;
    final correct = isLessonAnswerCorrect(current.question, selected);
    setState(() {
      _checked = true;
      _results.add(correct);
    });
    final progress = LessonProgressService.instance;
    if (!_attemptRecorded) {
      _attemptRecorded = true;
      await progress.recordPracticeAttempted(
        lessonId: _lesson.lessonId,
        contentVersion: _lesson.contentVersion,
        setId: _lesson.practice.setId,
        sessionIndex: _sessionIndex,
      );
    }
    await progress.recordQuestionAnswered(
      lessonId: _lesson.lessonId,
      contentVersion: _lesson.contentVersion,
      objectiveId: _lesson.practice.objectiveId,
      contentRef: current.item.contentRef,
      sourceQuestionId: current.item.sourceQuestionId,
      correct: correct,
    );
  }

  Future<void> _next() async {
    final questions = _questions!;
    if (_index + 1 < questions.length) {
      setState(() {
        _index++;
        _selected = null;
        _checked = false;
      });
      return;
    }
    await LessonProgressService.instance.recordPracticeSessionCompleted(
      lessonId: _lesson.lessonId,
      contentVersion: _lesson.contentVersion,
      setId: _lesson.practice.setId,
      sessionIndex: _sessionIndex,
      correctCount: _results.where((r) => r).length,
      questionCount: questions.length,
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
    final questions = _questions;
    final bottom = MediaQuery.viewPaddingOf(context).bottom + 24;

    Widget body;
    if (questions == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (questions.isEmpty) {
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
          total: questions.length,
          onAgain: () {
            setState(() => _questions = null);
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
          question: questions[_index],
          index: _index,
          total: questions.length,
          selected: _selected,
          checked: _checked,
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
    required this.question,
    required this.index,
    required this.total,
    required this.selected,
    required this.checked,
    required this.onSelect,
    required this.onCheck,
    required this.onNext,
  });

  final Lesson lesson;
  final LessonPracticeQuestion question;
  final int index;
  final int total;
  final int? selected;
  final bool checked;
  final ValueChanged<int> onSelect;
  final VoidCallback onCheck;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final q = question.question;
    final correct = selected != null && selected == q.correctIndex;
    final isLast = index + 1 == total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LessonStatusNotes(lesson: lesson),
        Text(
          l10n.lessonPracticeProgress(index + 1, total),
          key: const Key('lessonPracticeProgress'),
          style: TextStyle(color: colors.secondaryText, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            q.question,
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
        for (var i = 0; i < q.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OptionTile(
              key: ValueKey('lessonPracticeOption-$i'),
              text: q.options[i],
              selected: selected == i,
              checked: checked,
              isCorrectOption: i == q.correctIndex,
              onTap: checked ? null : () => onSelect(i),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        if (!checked)
          LessonPrimaryButton(
            key: const Key('lessonPracticeCheckButton'),
            label: l10n.lessonPracticeCheck,
            icon: Icons.check,
            onPressed: selected == null ? null : onCheck,
          )
        else ...[
          Semantics(
            liveRegion: true,
            child: Container(
              key: const Key('lessonPracticeFeedback'),
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (correct ? colors.success : colors.warning)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                correct
                    ? l10n.lessonAnswerCorrect
                    : l10n.lessonAnswerIncorrect(q.options[q.correctIndex]),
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
                for (var s = 0; s < question.item.explanationSteps.length; s++)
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
                            question.item.explanationSteps[s],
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
                  LessonProgressService.thresholdDistinctCorrect,
                  LessonProgressService.thresholdRecentCorrect,
                  LessonProgressService.thresholdRecentWindow,
                ),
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

/// One lesson objective and its actual evidence state (LC-1R). Every
/// objective is listed, so an objective without practice is visibly "Not
/// assessed" rather than silently missing. Where the lesson has practice,
/// the lesson's own scope text says exactly what that practice evidences.
class _ObjectiveEvidenceRow extends StatelessWidget {
  const _ObjectiveEvidenceRow({required this.lesson, required this.objective});

  final Lesson lesson;
  final LessonObjective objective;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final hasPractice = lesson.objectiveHasPractice(objective.id);
    final state = LessonProgressService.instance.objectiveEvidence(
      lessonId: lesson.lessonId,
      objectiveId: objective.id,
      objectiveHasPractice: hasPractice,
    );
    final stateText = switch (state) {
      ObjectiveEvidenceState.notAssessed => l10n.lessonEvidenceNotAssessed,
      ObjectiveEvidenceState.noEvidence => l10n.lessonEvidenceNoEvidence,
      ObjectiveEvidenceState.practiceAttempted =>
        l10n.lessonEvidencePracticeAttempted,
      ObjectiveEvidenceState.belowThreshold =>
        l10n.lessonEvidenceBelowThreshold,
      ObjectiveEvidenceState.thresholdMet => l10n.lessonEvidenceThresholdMet,
    };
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
            if (hasPractice) ...[
              const SizedBox(height: 4),
              Text(
                lesson.practice.evidenceScopeText,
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
