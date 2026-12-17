import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';

import '../../models/lesson/lesson.dart';
import '../../services/lesson_progress_service.dart';
import '../../shared/theme/app_spacing.dart';
import '../../shared/theme/app_theme.dart';
import 'lesson_math_text.dart';
import 'lesson_widgets.dart';

/// Teaching-only Finish screen (GCSE-C1C): the lesson's key points
/// restated in section order, with no score, no "objective met" state and
/// no evidence. "Finish lesson" records `lesson_completed`, exactly what
/// the plain Finish button records, and returns to the lesson. Opening the
/// screen writes nothing.
///
/// Only a lesson that opts in (`finish: {"kind": "recap"}`) and has no
/// questions uses it. For any other lesson the route says the recap is not
/// available and offers a way back, without writing anything.
class LessonRecapScreen extends StatelessWidget {
  const LessonRecapScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  Widget build(BuildContext context) => LessonLoader(
        lessonId: lessonId,
        builder: (context, lesson) => lesson.usesRecap
            ? _RecapView(lesson: lesson, recap: lesson.recap!)
            : _NoRecap(lesson: lesson),
      );
}

class _RecapView extends StatelessWidget {
  const _RecapView({required this.lesson, required this.recap});

  final Lesson lesson;
  final LessonRecap recap;

  Future<void> _finish(BuildContext context) async {
    final progress = LessonProgressService.instance;
    await progress.init();
    await progress.recordLessonCompleted(
        lesson.lessonId, lesson.contentVersion);
    if (!context.mounted) return;
    context.go(lessonPath(lesson.lessonId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final bottom = MediaQuery.viewPaddingOf(context).bottom + 24;
    return LessonScaffold(
      title: recap.heading,
      fallbackLocation: lessonExamplesPath(lesson.lessonId),
      body: SingleChildScrollView(
        key: PageStorageKey<String>('lessonRecap-${lesson.lessonId}'),
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LessonStatusNotes(lesson: lesson),
            LessonHeading(recap.heading, key: const Key('lessonRecapHeading')),
            const SizedBox(height: 8),
            Text(
              recap.intro,
              style: TextStyle(
                  color: colors.primaryText, fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: AppSpacing.lg),
            for (final section in lesson.sections) ...[
              LessonCard(
                key: ValueKey('lessonRecapPoint-${section.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LessonHeading(section.heading, size: 16),
                    const SizedBox(height: 6),
                    LessonSpoken(
                      spoken: section.keyPointSpoken,
                      child: LessonMathText(
                        section.keyPoint,
                        style: TextStyle(
                          color: colors.primaryText,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 8),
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

class _NoRecap extends StatelessWidget {
  const _NoRecap({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return LessonScaffold(
      title: lesson.title,
      fallbackLocation: lessonPath(lesson.lessonId),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.lessonUnavailable,
              key: const Key('lessonRecapUnavailable'),
              style: TextStyle(color: colors.secondaryText),
            ),
            const SizedBox(height: 16),
            LessonSecondaryButton(
              key: const Key('lessonRecapBackButton'),
              label: l10n.lessonBackToLesson,
              icon: Icons.arrow_back,
              onPressed: () => context.go(lessonPath(lesson.lessonId)),
            ),
          ],
        ),
      ),
    );
  }
}
