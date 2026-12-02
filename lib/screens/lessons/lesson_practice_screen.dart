import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';

import '../../models/lesson/lesson.dart';
import '../../models/lesson/lesson_assessment.dart';
import '../../services/evidence/lesson_evidence_policy.dart';
import '../../services/evidence/lesson_evidence_v3.dart';
import '../../services/evidence/lesson_session_composer.dart';
import '../../services/lesson_practice_resolver.dart';
import '../../services/lesson_progress_service.dart';
import '../../services/ratio_foundations_progress_service.dart';
import '../../shared/theme/app_spacing.dart';
import '../../shared/theme/app_theme.dart';
import 'lesson_widgets.dart';

/// Practice and Results steps of the lesson journey.
///
/// Under evidence policy 3 (LC-2R.A) each session is composed from fresh,
/// eligible items by `composeLessonSession`, or, when nothing fresh is left,
/// is a legacy-bank session labelled as practice that does not count. A
/// session that was started and not finished is resumed (relaunching or
/// leaving never buys a fresh opportunity). Every question's exposure is
/// recorded before it can be answered.
///
/// Packs on older policies keep the fixed rotation through
/// `Lesson.practiceSessions` (LC-2: the pack's sessions, then the bank's).
/// The lesson's own step-by-step explanation is shown after every Check.
/// It does not use or change the main practice engine. Back, and "Back to
/// lesson" on the results, return to the lesson.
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
  String _setId = '';
  int _setSessionIndex = 0;

  /// Policy 3: the session instance, whether it is practice only, and the
  /// index whose exposure has been recorded (the question is not shown, so
  /// cannot be answered, before that).
  String? _sessionInstanceId;
  bool _practiceOnly = false;
  int? _presentedIndex;
  int _index = 0;
  int? _selected;
  final TextEditingController _typed = TextEditingController();

  /// Why the typed input was not marked (unreadable, a unit the question
  /// does not accept, or a letter that is not the question's), or null.
  LessonTypedMark? _typedProblem;
  LessonAnswerOutcome? _outcome;
  bool _attemptRecorded = false;
  bool _showResults = false;
  final List<bool> _results = [];

  Lesson get _lesson => widget.lesson;
  bool get _checked => _outcome != null;
  bool get _usesPolicy3 => _lesson.evidencePolicyVersion >= 3;
  bool get _questionReady => !_usesPolicy3 || _presentedIndex == _index;

  @override
  void initState() {
    super.initState();
    _typed.addListener(_onTypedChanged);
    // LC-3.1: a lesson without questions never starts or records a
    // session; the direct practice route says so and offers the way back.
    if (!_lesson.hasQuestions) {
      _entries = const [];
      return;
    }
    _startSession();
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _onTypedChanged() {
    if (_typedProblem != null) setState(() => _typedProblem = null);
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
    if (_usesPolicy3) return _startPolicy3Session(progress);
    final sessions = _lesson.practiceSessions;
    final sessionIndex =
        progress.nextSessionIndex(_lesson.lessonId, sessions.length);
    final entries =
        await LessonPracticeResolver.resolveEntries(_lesson, sessionIndex);
    if (!mounted) return;
    setState(() {
      _setId = sessions[sessionIndex].setId;
      _setSessionIndex = sessions[sessionIndex].setSessionIndex;
      _entries = entries;
      _index = 0;
      _resetQuestion();
      _attemptRecorded = false;
      _showResults = false;
      _results.clear();
    });
  }

  /// Resumes the open session, or composes and starts a new one.
  Future<void> _startPolicy3Session(LessonProgressService progress) async {
    final lessonId = _lesson.lessonId;
    final records = progress.recordsFor(lessonId);
    final open = findOpenLessonSession(lessonId, records);
    late final String sessionId;
    late final ComposedSessionKind kind;
    late final String setId;
    late final int setSessionIndex;
    late final List<String> refs;
    var answered = const <String, bool>{};
    if (open != null) {
      sessionId = open.sessionInstanceId;
      kind = open.kind;
      setId = open.setId;
      setSessionIndex = open.setSessionIndex;
      refs = open.refs;
      answered = open.answered;
    } else {
      final composed = composeLessonSession(
        lesson: _lesson,
        ledger: EvidenceLedger.build(_lesson, records),
        completedBankSessions: completedBankSessionCount(_lesson, records),
      );
      kind = composed.kind;
      setId = composed.setId;
      setSessionIndex = composed.setSessionIndex;
      refs = composed.refs;
      sessionId = refs.isEmpty
          ? ''
          : await progress.recordAssessmentSessionStarted(
              lessonId: lessonId,
              contentVersion: _lesson.contentVersion,
              sessionKind: kind.wireValue,
              setId: setId,
              setSessionIndex: setSessionIndex,
              refs: refs,
              evidencePolicyVersion: _lesson.evidencePolicyVersion,
            );
    }
    final List<LessonPracticeEntry> entries;
    if (kind == ComposedSessionKind.assessment) {
      final pack = _lesson.assessment!;
      entries = [
        for (final ref in refs)
          if (pack.item(ref) case final item?)
            LessonPracticeEntry.assessment(item),
      ];
    } else if (refs.isEmpty) {
      entries = const [];
    } else {
      final questions =
          await LessonPracticeResolver.resolveSession(_lesson, setSessionIndex);
      entries = [
        for (final q in questions)
          if (refs.contains(q.item.contentRef))
            LessonPracticeEntry.bank(q, _lesson.practice!.objectiveId),
      ];
    }
    // Resume at the first unanswered question, with the answers so far.
    var index = 0;
    while (index < entries.length &&
        answered.containsKey(entries[index].contentRef)) {
      index++;
    }
    if (!mounted) return;
    setState(() {
      _setId = setId;
      _setSessionIndex = setSessionIndex;
      _sessionInstanceId = sessionId;
      _practiceOnly = kind == ComposedSessionKind.practiceOnly;
      _entries = entries;
      _index = index < entries.length ? index : 0;
      _presentedIndex = null;
      _resetQuestion();
      _attemptRecorded = answered.isNotEmpty;
      _showResults = false;
      _results
        ..clear()
        ..addAll([
          for (final e in entries.take(index)) answered[e.contentRef]!,
        ]);
    });
    await _present();
  }

  /// Records the current question's exposure, then lets it be shown and
  /// answered (LC-2R decision D-5).
  Future<void> _present() async {
    final entries = _entries;
    final sessionId = _sessionInstanceId;
    if (!_usesPolicy3 ||
        entries == null ||
        entries.isEmpty ||
        sessionId == null ||
        sessionId.isEmpty) {
      return;
    }
    final index = _index;
    final entry = entries[index];
    final item = entry.assessmentItem;
    await LessonProgressService.instance.recordItemPresented(
      lessonId: _lesson.lessonId,
      contentVersion: _lesson.contentVersion,
      sessionInstanceId: sessionId,
      contentRef: entry.contentRef,
      objectiveId: entry.objectiveId,
      itemContentVersion: item?.contentVersion,
      exposureKey: item?.exposureKey,
      structureId: item?.structureId,
      evidencePolicyVersion: _lesson.evidencePolicyVersion,
    );
    if (!mounted || _index != index) return;
    setState(() => _presentedIndex = index);
  }

  void _resetQuestion() {
    _selected = null;
    _outcome = null;
    _typedProblem = null;
    _typed.removeListener(_onTypedChanged);
    _typed.clear();
    _typed.addListener(_onTypedChanged);
  }

  bool get _canCheck {
    if (_checked || !_questionReady) return false;
    final entry = _entries![_index];
    return entry.isTyped ? _typed.text.trim().isNotEmpty : _selected != null;
  }

  Future<void> _check() async {
    if (!_canCheck) return;
    final entry = _entries![_index];
    final mark = entry.isTyped
        ? entry.markTypedDetailed(_typed.text)
        : LessonTypedMark(entry.markChoice(_selected!));
    final outcome = mark.outcome;
    if (!outcome.isMarked) {
      // Input contract 2 (C-4): only unreadable input and a unit the
      // question does not accept are explained without marking. Any
      // readable number, decimals and fractions included, is marked.
      if (outcome != LessonAnswerOutcome.empty) {
        setState(() => _typedProblem = mark);
      }
      return;
    }
    setState(() {
      _outcome = outcome;
      _results.add(outcome.isCorrect);
    });
    final progress = LessonProgressService.instance;
    final sessionId = _usesPolicy3 ? _sessionInstanceId : null;
    final item = entry.assessmentItem;
    if (!_attemptRecorded) {
      _attemptRecorded = true;
      await progress.recordPracticeAttempted(
        lessonId: _lesson.lessonId,
        contentVersion: _lesson.contentVersion,
        setId: _setId,
        sessionIndex: _setSessionIndex,
        sessionInstanceId: sessionId,
      );
    }
    await progress.recordQuestionAnswered(
      lessonId: _lesson.lessonId,
      contentVersion: _lesson.contentVersion,
      objectiveId: entry.objectiveId,
      contentRef: entry.contentRef,
      sourceQuestionId: entry.sourceQuestionId,
      correct: outcome.isCorrect,
      itemContentVersion: item?.contentVersion,
      answerFormat: item?.format.wireValue,
      detail: outcome == LessonAnswerOutcome.equivalentNotSimplest
          ? 'equivalent_not_simplest'
          : mark.detail,
      inputContractVersion:
          entry.isTyped && item != null ? lessonInputContractVersion : null,
      sessionInstanceId: sessionId,
      exposureKey: sessionId == null ? null : item?.exposureKey,
      structureId: sessionId == null ? null : item?.structureId,
      // The lesson practice screen offers no help before Check.
      assistance: sessionId == null ? null : 'none',
      evidencePolicyVersion:
          sessionId == null ? null : _lesson.evidencePolicyVersion,
    );
  }

  Future<void> _next() async {
    final entries = _entries!;
    if (_index + 1 < entries.length) {
      setState(() {
        _index++;
        _resetQuestion();
      });
      await _present();
      return;
    }
    await LessonProgressService.instance.recordPracticeSessionCompleted(
      lessonId: _lesson.lessonId,
      contentVersion: _lesson.contentVersion,
      setId: _setId,
      sessionIndex: _setSessionIndex,
      correctCount: _results.where((r) => r).length,
      questionCount: entries.length,
      sessionInstanceId: _usesPolicy3 ? _sessionInstanceId : null,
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
              _lesson.hasQuestions
                  ? l10n.lessonPracticeUnavailable
                  : l10n.lessonNoQuestionsYet,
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
    } else if (!_questionReady) {
      body = const Center(child: CircularProgressIndicator());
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
          typedProblem: _typedProblem,
          outcome: _outcome,
          canCheck: _canCheck,
          practiceOnly: _practiceOnly,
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
    required this.typedProblem,
    required this.outcome,
    required this.canCheck,
    required this.practiceOnly,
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
  final LessonTypedMark? typedProblem;
  final LessonAnswerOutcome? outcome;
  final bool canCheck;

  /// Policy 3: nothing fresh is left, so this session cannot count.
  final bool practiceOnly;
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
        if (practiceOnly) ...[
          Text(
            l10n.lessonPracticeOnlySession,
            key: const Key('lessonPracticeOnlySession'),
            style: TextStyle(
              color: colors.primaryText,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
        ],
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
            problem: typedProblem,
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
/// Check. Unreadable input, or a unit the question does not accept, shows
/// an error and is not marked (input contract 2, C-4).
class _TypedAnswerField extends StatelessWidget {
  const _TypedAnswerField({
    required this.entry,
    required this.controller,
    required this.problem,
    required this.enabled,
    required this.onSubmit,
  });

  final LessonPracticeEntry entry;
  final TextEditingController controller;
  final LessonTypedMark? problem;
  final bool enabled;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final isRatio = entry.format == LessonAnswerFormat.ratio;
    final isSigned = entry.format == LessonAnswerFormat.signedInteger;
    final field = TextField(
      key: const Key('lessonPracticeTypedAnswer'),
      controller: controller,
      enabled: enabled,
      // A ratio needs ':', and a unit or £ needs letters or symbols, which
      // numeric keypads do not offer. Otherwise a keypad with a decimal
      // point, so a decimal answer can be typed and marked (C-4); a signed
      // answer also asks for a minus key (LC-3.1, D-1). Keyboards that
      // still show none are covered by the sign button below.
      keyboardType: isRatio || entry.acceptsUnitOrCurrency
          ? TextInputType.text
          : TextInputType.numberWithOptions(decimal: true, signed: isSigned),
      textInputAction: TextInputAction.done,
      autocorrect: false,
      enableSuggestions: false,
      onSubmitted: (_) => onSubmit(),
      style: TextStyle(color: colors.primaryText, fontSize: 18),
      decoration: InputDecoration(
        labelText: entry.inputLabel,
        helperText: entry.inputHint ??
            (isRatio
                ? l10n.lessonTypedRatioHint
                : isSigned
                    ? l10n.lessonTypedSignedIntegerHint
                    : l10n.lessonTypedIntegerHint),
        helperMaxLines: 4,
        // Announced by TalkBack with the field. A wrong or unexpected
        // letter gets its own correction (LC-3.2 preparation, E-2).
        errorText: switch (problem) {
          null => null,
          LessonTypedMark(guidance: LessonInputGuidance.wrongVariable) =>
            l10n.lessonTypedWrongVariable(entry.variable ?? 'x'),
          LessonTypedMark(guidance: LessonInputGuidance.noVariableExpected) =>
            l10n.lessonTypedNoLetterNeeded,
          LessonTypedMark(outcome: LessonAnswerOutcome.unitMismatch) =>
            entry.invalidAnswerHint ?? l10n.lessonTypedUnitNotAccepted,
          _ => entry.invalidAnswerHint ??
              (isRatio
                  ? l10n.lessonTypedInvalidRatio
                  : isSigned
                      ? l10n.lessonTypedInvalidSignedInteger
                      : l10n.lessonTypedInvalidInteger),
        },
        errorMaxLines: 4,
        border: const OutlineInputBorder(),
      ),
    );
    if (!isSigned) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field,
        const SizedBox(height: 8),
        LessonSignToggleButton(controller: controller, enabled: enabled),
      ],
    );
  }
}

/// Adds or removes the leading minus sign of a signed typed answer
/// (LC-3.1, D-1): an entry path for negative numbers that never depends on
/// the keyboard having a minus key. Inserts the mathematical minus
/// (U+2212), which screen readers announce as "minus". The label says what
/// the next press does, so it is announced correctly whatever the text.
class LessonSignToggleButton extends StatelessWidget {
  const LessonSignToggleButton({
    super.key,
    required this.controller,
    required this.enabled,
  });

  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final negative = hasLeadingMinus(value.text);
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: OutlinedButton.icon(
            key: const Key('lessonPracticeSignToggle'),
            onPressed: enabled
                ? () {
                    final text = toggleLeadingMinus(controller.text);
                    controller.value = TextEditingValue(
                      text: text,
                      selection: TextSelection.collapsed(offset: text.length),
                    );
                  }
                : null,
            icon: Icon(negative ? Icons.add : Icons.remove),
            label: Text(negative
                ? l10n.lessonTypedMakePositive
                : l10n.lessonTypedMakeNegative),
          ),
        );
      },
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

class _ResultsView extends StatefulWidget {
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
  State<_ResultsView> createState() => _ResultsViewState();
}

class _ResultsViewState extends State<_ResultsView> {
  /// The one-time recalculation notice (LC-2R section 5), decided once when
  /// Results opens; the acknowledgement is written straight away so the
  /// notice is shown once per lesson and policy version.
  PolicyAcknowledgement? _notice;

  Lesson get _lesson => widget.lesson;

  Iterable<Map<String, dynamic>> get _rfRecords {
    final rf = RatioFoundationsProgressService.instance;
    return rf.isInitialized ? rf.evidenceForCurrentScope : const [];
  }

  @override
  void initState() {
    super.initState();
    final progress = LessonProgressService.instance;
    final ack = pendingPolicyAcknowledgement(
      lesson: _lesson,
      records: progress.recordsFor(_lesson.lessonId),
      ratioFoundationsRecords: _rfRecords,
    );
    if (ack == null) return;
    if (ack.showNotice) _notice = ack;
    unawaited(progress.recordEvidencePolicySeen(
      lessonId: _lesson.lessonId,
      contentVersion: _lesson.contentVersion,
      policyVersion: ack.toVersion,
      changed: ack.showNotice,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final policy3 = _lesson.evidencePolicyVersion >= 3;
    final ledger = policy3
        ? EvidenceLedger.build(_lesson,
            LessonProgressService.instance.recordsFor(_lesson.lessonId))
        : null;
    return Column(
      key: const Key('lessonPracticeResults'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_notice case final notice?) ...[
          _RecalculationNotice(
            lesson: _lesson,
            notice: notice,
            onDismiss: () => setState(() => _notice = null),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        LessonHeading(l10n.lessonResultsTitle, size: 22),
        const SizedBox(height: 8),
        Text(
          l10n.lessonResultsScore(widget.correct, widget.total),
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
              for (final objective in _lesson.objectives)
                if (ledger != null)
                  _ObjectiveEvidenceRowV3(
                    lesson: _lesson,
                    objective: objective,
                    ledger: ledger,
                    ratioFoundationsRecords: _rfRecords,
                  )
                else
                  _ObjectiveEvidenceRow(lesson: _lesson, objective: objective),
              const SizedBox(height: 12),
              Text(
                ledger != null
                    ? l10n.lessonEvidenceThresholdRuleV3(
                        LessonEvidencePolicy3.minStructures,
                        LessonEvidencePolicy3.minTypedStructures,
                        LessonEvidencePolicy3.minSessions,
                        LessonEvidencePolicy3.minRecentCorrect,
                        LessonEvidencePolicy3.recentWindow,
                      )
                    : l10n.lessonEvidenceThreshold(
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
          onPressed: widget.onBack,
        ),
        const SizedBox(height: AppSpacing.md),
        LessonSecondaryButton(
          key: const Key('lessonPractiseAgainButton'),
          label: l10n.lessonPractiseAgain,
          icon: Icons.refresh,
          onPressed: widget.onAgain,
        ),
      ],
    );
  }
}

String _stateText(AppLocalizations l10n, ObjectiveEvidenceState state) =>
    switch (state) {
      ObjectiveEvidenceState.notAssessed => l10n.lessonEvidenceNotAssessed,
      ObjectiveEvidenceState.attempted => l10n.lessonEvidenceAttempted,
      ObjectiveEvidenceState.developing => l10n.lessonEvidenceDeveloping,
      ObjectiveEvidenceState.thresholdMet => l10n.lessonEvidenceThresholdMet,
      ObjectiveEvidenceState.reassessmentRequired =>
        l10n.lessonEvidenceReassessment,
    };

/// Dismissible, focusable card announced politely to screen readers. It
/// names each objective whose state was recalculated and never says the
/// learner did something wrong. "What changed?" expands a fixed change log.
class _RecalculationNotice extends StatefulWidget {
  const _RecalculationNotice({
    required this.lesson,
    required this.notice,
    required this.onDismiss,
  });

  final Lesson lesson;
  final PolicyAcknowledgement notice;
  final VoidCallback onDismiss;

  @override
  State<_RecalculationNotice> createState() => _RecalculationNoticeState();
}

class _RecalculationNoticeState extends State<_RecalculationNotice> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final text =
        TextStyle(color: colors.primaryText, fontSize: 14, height: 1.4);
    String label(String objectiveId) =>
        widget.lesson.assessment?.objectiveLabels[objectiveId] ??
        widget.lesson.objectives.firstWhere((o) => o.id == objectiveId).text;
    return Semantics(
      container: true,
      liveRegion: true,
      child: LessonCard(
        key: const Key('lessonEvidenceNotice'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LessonHeading(l10n.lessonEvidenceNoticeTitle, size: 16),
            const SizedBox(height: 8),
            Text(l10n.lessonEvidenceNoticeBody, style: text),
            for (final c in widget.notice.changes)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l10n.lessonEvidenceNoticeChange(
                    label(c.objectiveId),
                    _stateText(l10n, c.before),
                    _stateText(l10n, c.after),
                  ),
                  key: ValueKey('lessonEvidenceNoticeChange-${c.objectiveId}'),
                  style: text,
                ),
              ),
            const SizedBox(height: 8),
            Text(l10n.lessonEvidenceNoticeWhy, style: text),
            if (_expanded)
              for (final line in l10n.lessonEvidenceNoticeChangeLogV3
                  .split('\n')
                  .where((l) => l.trim().isNotEmpty))
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(line, style: text),
                ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!_expanded)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: TextButton(
                      key: const Key('lessonEvidenceNoticeWhatChanged'),
                      onPressed: () => setState(() => _expanded = true),
                      child: Text(l10n.lessonEvidenceNoticeWhatChanged),
                    ),
                  ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: TextButton(
                    key: const Key('lessonEvidenceNoticeDismiss'),
                    onPressed: widget.onDismiss,
                    child: Text(l10n.lessonEvidenceNoticeDismiss),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One objective under policy 3: its state, a detail line, how many
/// structures are shown, whether new questions exist (never suggesting
/// practice will help when none do), neutral history lines for answers
/// that no longer count, and the pack's scope text.
class _ObjectiveEvidenceRowV3 extends StatelessWidget {
  const _ObjectiveEvidenceRowV3({
    required this.lesson,
    required this.objective,
    required this.ledger,
    required this.ratioFoundationsRecords,
  });

  final Lesson lesson;
  final LessonObjective objective;
  final EvidenceLedger ledger;
  final Iterable<Map<String, dynamic>> ratioFoundationsRecords;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final id = objective.id;
    final result =
        evaluateObjectiveV3(lesson: lesson, ledger: ledger, objectiveId: id);
    final check = result.check;
    final state = result.state;
    final detail = switch (state) {
      ObjectiveEvidenceState.notAssessed =>
        l10n.lessonEvidenceDetailNotAssessed,
      ObjectiveEvidenceState.attempted => l10n.lessonEvidenceDetailAttempted(
          check.structuresAttempted, LessonEvidencePolicy3.minStructures),
      ObjectiveEvidenceState.developing => l10n.lessonEvidenceDetailDeveloping,
      ObjectiveEvidenceState.thresholdMet =>
        l10n.lessonEvidenceDetailThresholdMet(
            check.demonstrated.length, check.sessions),
      ObjectiveEvidenceState.reassessmentRequired =>
        l10n.lessonEvidenceDetailReassessment,
    };
    final availability = result.availability;
    final availabilityText = switch (availability) {
      ObjectiveAvailability.availableNow => l10n.lessonEvidenceAvailableNow,
      ObjectiveAvailability.availableNextSession =>
        l10n.lessonEvidenceAvailableNextSession,
      ObjectiveAvailability.noneRemaining => l10n.lessonEvidenceNoneRemaining,
      null => null,
    };
    final bankHistory =
        id == lesson.practice?.objectiveId && ledger.bankAnswers > 0;
    final excludedMappings = [
      for (final m in lesson.assessment?.externalEvidence ??
          const <LessonExternalEvidenceMapping>[])
        if (m.objectiveId == id &&
            m.status == LessonExternalEvidenceStatus.excluded)
          m,
    ];
    final hasExcludedActivity = excludedMappings.any((m) =>
        ratioFoundationsRecords
            .any((r) => r['taskFamilyId'] == m.taskFamilyId));
    final scope = lesson.assessment?.objectiveEvidenceScopes[id] ??
        (id == lesson.practice?.objectiveId
            ? lesson.practice!.evidenceScopeText
            : null);
    final secondary = TextStyle(color: colors.secondaryText, fontSize: 13);
    return Padding(
      key: ValueKey('lessonObjectiveEvidence-$id'),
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
              _stateText(l10n, state),
              key: ValueKey('lessonEvidence-$id-${state.name}'),
              style: TextStyle(
                color: colors.primaryText,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(detail,
                key: ValueKey('lessonEvidenceDetail-$id'), style: secondary),
            if (check.structuresAttempted > 0) ...[
              const SizedBox(height: 4),
              Text(
                l10n.lessonEvidenceStructureCounts(
                    check.demonstrated.length, check.structuresAttempted),
                key: ValueKey('lessonEvidenceStructureCounts-$id'),
                style: secondary,
              ),
            ],
            if (availabilityText != null) ...[
              const SizedBox(height: 4),
              Text(
                availabilityText,
                key: ValueKey('lessonEvidenceAvailability-$id-'
                    '${availability!.name}'),
                style: secondary,
              ),
            ],
            if (bankHistory) ...[
              const SizedBox(height: 4),
              Text(
                l10n.lessonEvidenceBankHistory(ledger.bankAnswers),
                key: ValueKey('lessonEvidenceBankHistory-$id'),
                style: secondary,
              ),
            ],
            if (hasExcludedActivity) ...[
              const SizedBox(height: 4),
              Text(
                l10n.lessonEvidenceRatioFoundationsExcluded,
                key: ValueKey('lessonEvidenceRatioFoundationsExcluded-$id'),
                style: secondary,
              ),
            ],
            if (scope != null && lesson.objectiveHasPractice(id)) ...[
              const SizedBox(height: 4),
              Text(
                scope,
                key: ValueKey('lessonEvidenceScope-$id'),
                style: secondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One lesson objective and its actual evidence state under policy 2 (a
/// pack without a policy-3 declaration). Every objective is listed, so an
/// objective without counted evidence is visibly "Not assessed yet" rather
/// than silently missing. The pack's scope text says exactly what the
/// objective's evidence comes from.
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
    final scope = lesson.assessment?.objectiveEvidenceScopes[objective.id] ??
        (objective.id == lesson.practice?.objectiveId
            ? lesson.practice!.evidenceScopeText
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
              _stateText(l10n, state),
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
