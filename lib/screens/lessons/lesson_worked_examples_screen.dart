import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';

import '../../models/lesson/lesson.dart';
import '../../services/lesson_progress_service.dart';
import '../../shared/theme/app_spacing.dart';
import '../../shared/theme/app_theme.dart';
import 'lesson_diagrams.dart';
import 'lesson_math_text.dart';
import 'lesson_widgets.dart';

/// Worked Examples step of the LC-1 journey. Every step is shown in full
/// (nothing animates in), so it reads the same with Reduce Motion on.
///
/// "Finish lesson and practise" is the only place "lesson completed" is
/// recorded. It replaces this screen with practice, so Back from practice
/// returns to the lesson. A lesson without questions (LC-3.1) shows
/// "Finish lesson" instead, which records completion and returns to the
/// lesson; completion is never evidence for an objective.
///
/// A worked example may give screen-reader forms of its maths
/// (`problemSpoken`, `workingSpoken`, `answerSpoken`); they replace what is
/// announced for that text only.
class LessonWorkedExamplesScreen extends StatelessWidget {
  const LessonWorkedExamplesScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  Widget build(BuildContext context) => LessonLoader(
        lessonId: lessonId,
        builder: (context, lesson) => _ExamplesView(lesson: lesson),
      );
}

class _ExamplesView extends StatelessWidget {
  const _ExamplesView({required this.lesson});

  final Lesson lesson;

  Future<void> _finish(BuildContext context) async {
    // GCSE-C1C: a teaching-only lesson with a recap goes there first; the
    // recap's own Finish lesson button records completion.
    if (lesson.usesRecap) {
      context.push(lessonRecapPath(lesson.lessonId));
      return;
    }
    final progress = LessonProgressService.instance;
    await progress.init();
    await progress.recordLessonCompleted(
        lesson.lessonId, lesson.contentVersion);
    if (!context.mounted) return;
    if (!lesson.hasQuestions) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(lessonPath(lesson.lessonId));
      }
      return;
    }
    context.pushReplacement(lessonPracticePath(lesson.lessonId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottom = MediaQuery.viewPaddingOf(context).bottom + 24;
    return LessonScaffold(
      title: l10n.lessonWorkedExamplesButton,
      fallbackLocation: lessonPath(lesson.lessonId),
      body: SingleChildScrollView(
        key: PageStorageKey<String>('lessonExamples-${lesson.lessonId}'),
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LessonStatusNotes(lesson: lesson),
            for (final example in lesson.workedExamples) ...[
              _ExampleCard(example: example),
              const SizedBox(height: AppSpacing.lg),
            ],
            LessonPrimaryButton(
              key: Key(lesson.hasQuestions
                  ? 'lessonFinishAndPractiseButton'
                  : lesson.usesRecap
                      ? 'lessonContinueToRecapButton'
                      : 'lessonFinishButton'),
              label: lesson.hasQuestions
                  ? l10n.lessonFinishAndPractise
                  : lesson.recap?.continueLabel ?? l10n.lessonFinishLesson,
              icon: lesson.usesRecap ? Icons.arrow_forward : Icons.check,
              onPressed: () => _finish(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({required this.example});

  final WorkedExample example;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return LessonCard(
      key: ValueKey('lessonWorkedExample-${example.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LessonHeading(example.title, size: 16),
          const SizedBox(height: 8),
          LessonSpoken(
            spoken: example.problemSpoken,
            child: LessonMathText(
              example.problem,
              key: ValueKey('lessonWorkedExampleProblem-${example.id}'),
              style: TextStyle(
                color: colors.primaryText,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < example.steps.length; i++) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.lessonStepLabel(i + 1),
                      style: TextStyle(
                        color: colors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    LessonSpoken(
                      spoken: example.steps[i].explanationSpoken,
                      child: LessonMathText(
                        example.steps[i].explanation,
                        style: TextStyle(
                          color: colors.primaryText,
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    LessonSpoken(
                      spoken: example.steps[i].workingSpoken,
                      child: LessonMathText(
                        example.steps[i].working,
                        style: TextStyle(
                          color: colors.primaryText,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            for (final (d, diagram) in example.diagrams.indexed)
              if (diagram.afterStep == i + 1) ...[
                LessonDiagramView(
                  key: ValueKey('lessonDiagram-${example.id}-${d + 1}'),
                  diagram: diagram,
                ),
                const SizedBox(height: 12),
              ],
          ],
          MergeSemantics(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.success.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.lessonAnswerLabel,
                    style: TextStyle(
                      color: colors.primaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  LessonSpoken(
                    spoken: example.answerSpoken,
                    child: LessonMathText(
                      example.answer,
                      style: TextStyle(
                        color: colors.primaryText,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
