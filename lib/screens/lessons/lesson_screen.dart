import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';

import '../../models/lesson/lesson.dart';
import '../../services/lesson_progress_service.dart';
import '../../shared/theme/app_spacing.dart';
import '../../shared/theme/app_theme.dart';
import 'lesson_widgets.dart';

/// Learn step of the LC-1 lesson journey: objectives, prerequisites and
/// the explanatory sections, then Worked examples / Practise.
///
/// Records "lesson viewed" once per screen entry, after the lesson has
/// loaded. Viewing is never treated as completion or mastery.
class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  Widget build(BuildContext context) => LessonLoader(
        lessonId: lessonId,
        builder: (context, lesson) => _LessonView(lesson: lesson),
      );
}

class _LessonView extends StatefulWidget {
  const _LessonView({required this.lesson});

  final Lesson lesson;

  @override
  State<_LessonView> createState() => _LessonViewState();
}

class _LessonViewState extends State<_LessonView> {
  @override
  void initState() {
    super.initState();
    _recordViewed();
  }

  Future<void> _recordViewed() async {
    final progress = LessonProgressService.instance;
    await progress.init();
    await progress.refreshForScopeChange();
    await progress.recordLessonViewed(
        widget.lesson.lessonId, widget.lesson.contentVersion);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final lesson = widget.lesson;
    final bottom = MediaQuery.viewPaddingOf(context).bottom + 24;

    return LessonScaffold(
      title: lesson.title,
      body: SingleChildScrollView(
        key: PageStorageKey<String>('lesson-${lesson.lessonId}'),
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LessonStatusNotes(lesson: lesson),
            ValueListenableBuilder<int>(
              valueListenable: LessonProgressService.instance.updateSerial,
              builder: (context, _, __) =>
                  LessonProgressService.instance.isCompleted(lesson.lessonId)
                      ? Padding(
                          key: const Key('lessonCompletedLabel'),
                          padding: const EdgeInsets.only(bottom: 8),
                          child: LessonNote(
                            icon: Icons.check_circle_outline,
                            text: l10n.lessonCompletedLabel,
                          ),
                        )
                      : const SizedBox.shrink(),
            ),
            Text(
              lesson.summary,
              style: TextStyle(color: colors.primaryText, fontSize: 15),
            ),
            const SizedBox(height: AppSpacing.lg),
            LessonCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LessonHeading(l10n.lessonObjectivesHeading, size: 16),
                  const SizedBox(height: 8),
                  for (final o in lesson.objectives) ...[
                    _Bullet(key: ValueKey('lessonObjective-${o.id}'), o.text),
                    if (o.role == LessonObjectiveRole.supporting)
                      Padding(
                        padding: const EdgeInsets.only(left: 18, bottom: 6),
                        child: Text(
                          l10n.lessonObjectiveSupporting,
                          key: ValueKey('lessonObjectiveSupporting-${o.id}'),
                          style: TextStyle(
                            color: context.appColors.secondaryText,
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            LessonCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LessonHeading(l10n.lessonPrerequisitesHeading, size: 16),
                  const SizedBox(height: 8),
                  for (final p in lesson.prerequisites) _Bullet(p.text),
                ],
              ),
            ),
            for (final section in lesson.sections) ...[
              const SizedBox(height: AppSpacing.xl),
              _SectionView(lesson: lesson, section: section),
            ],
            const SizedBox(height: AppSpacing.xl),
            LessonPrimaryButton(
              key: const Key('lessonWorkedExamplesButton'),
              label: l10n.lessonWorkedExamplesButton,
              icon: Icons.menu_book_outlined,
              onPressed: () =>
                  context.push(lessonExamplesPath(lesson.lessonId)),
            ),
            const SizedBox(height: AppSpacing.md),
            if (lesson.hasQuestions)
              LessonSecondaryButton(
                key: const Key('lessonPracticeButton'),
                label: l10n.lessonPracticeButton,
                icon: Icons.edit_note,
                onPressed: () =>
                    context.push(lessonPracticePath(lesson.lessonId)),
              )
            else
              // Teaching only: no questions, so no enabled assessment or
              // practice call to action, and nothing is assessed.
              LessonCard(
                child: Text(
                  l10n.lessonNoQuestionsYet,
                  key: const Key('lessonNoQuestionsNote'),
                  style: TextStyle(
                    color: context.appColors.primaryText,
                    fontSize: 15,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionView extends StatelessWidget {
  const _SectionView({required this.lesson, required this.section});

  final Lesson lesson;
  final LessonSection section;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return Column(
      key: ValueKey('lessonSection-${section.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LessonHeading(section.heading),
        const SizedBox(height: 8),
        for (final paragraph in section.paragraphs)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              paragraph,
              style: TextStyle(
                color: colors.primaryText,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.accent.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colors.accent.withValues(alpha: 0.5)),
          ),
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.lessonKeyPointLabel,
                  style: TextStyle(
                    color: colors.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  section.keyPoint,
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
        for (final linkId in section.studioLinkIds)
          if (lesson.studioLink(linkId) case final link?) ...[
            const SizedBox(height: 10),
            Text(
              link.text,
              style: TextStyle(color: colors.secondaryText, fontSize: 14),
            ),
            const SizedBox(height: 6),
            LessonSecondaryButton(
              key: ValueKey('lessonStudioLink-${link.id}'),
              label: l10n.lessonStudioLinkButton,
              icon: Icons.trending_up,
              onPressed: () => context.push(link.route),
            ),
          ],
      ],
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Text('•  ',
                style: TextStyle(color: colors.accent, fontSize: 15)),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: colors.primaryText, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
