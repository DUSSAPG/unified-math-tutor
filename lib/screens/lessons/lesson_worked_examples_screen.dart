import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';

import '../../models/lesson/lesson.dart';
import '../../services/lesson_progress_service.dart';
import '../../shared/theme/app_spacing.dart';
import '../../shared/theme/app_theme.dart';
import 'lesson_widgets.dart';

/// Worked Examples step of the LC-1 journey. Every step is shown in full
/// (nothing animates in), so it reads the same with Reduce Motion on.
///
/// "Finish lesson and practise" is the only place "lesson completed" is
/// recorded. It replaces this screen with practice, so Back from practice
/// returns to the lesson. A teaching-only lesson (no questions) offers
/// "Finish lesson" instead, which records completion and returns to the
/// lesson; completion is never objective evidence.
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
    final progress = LessonProgressService.instance;
    await progress.init();
    await progress.recordLessonCompleted(
        lesson.lessonId, lesson.contentVersion);
    if (!context.mounted) return;
    if (lesson.hasQuestions) {
      context.pushReplacement(lessonPracticePath(lesson.lessonId));
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(lessonPath(lesson.lessonId));
    }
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
            if (lesson.hasQuestions)
              LessonPrimaryButton(
                key: const Key('lessonFinishAndPractiseButton'),
                label: l10n.lessonFinishAndPractise,
                icon: Icons.check,
                onPressed: () => _finish(context),
              )
            else
              LessonPrimaryButton(
                key: const Key('lessonFinishButton'),
                label: l10n.lessonFinishLesson,
                icon: Icons.check,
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
          _Spoken(
            key: ValueKey('lessonWorkedExampleProblem-${example.id}'),
            spoken: example.problemSpoken,
            text: example.problem,
            style: TextStyle(
              color: colors.primaryText,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < example.steps.length; i++)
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
                    Text(
                      example.steps[i].explanation,
                      style: TextStyle(
                        color: colors.primaryText,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _Spoken(
                      spoken: example.steps[i].workingSpoken,
                      text: example.steps[i].working,
                      style: TextStyle(
                        color: colors.primaryText,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
                  _Spoken(
                    spoken: example.answerSpoken,
                    text: example.answer,
                    style: TextStyle(
                      color: colors.primaryText,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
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

/// Shows [text] but, when [spoken] is given, gives screen readers [spoken]
/// instead, so maths such as "(−4, 3)" is read as "negative 4, 3".
class _Spoken extends StatelessWidget {
  const _Spoken({
    super.key,
    required this.text,
    required this.spoken,
    required this.style,
  });

  final String text;
  final String? spoken;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final visible = Text(text, style: style);
    final spoken = this.spoken;
    if (spoken == null) return visible;
    return Semantics(label: spoken, excludeSemantics: true, child: visible);
  }
}
