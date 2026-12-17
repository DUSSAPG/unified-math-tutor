import 'package:flutter/material.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';

import '../../app/safe_navigation.dart';
import '../../models/lesson/lesson.dart';
import '../../services/lesson_availability_service.dart';
import '../../services/lesson_catalog_service.dart';
import '../../shared/theme/app_theme.dart';

/// Route helpers for the LC-1 lesson journey, nested under the Topic
/// Learning Hub (`/topics/hub`) on the Topics shell branch.
String lessonPath(String lessonId) => '/topics/hub/lesson/$lessonId';
String lessonExamplesPath(String lessonId) =>
    '${lessonPath(lessonId)}/examples';
String lessonPracticePath(String lessonId) =>
    '${lessonPath(lessonId)}/practice';

/// The teaching-only recap Finish screen (GCSE-C1C).
String lessonRecapPath(String lessonId) => '${lessonPath(lessonId)}/recap';

/// Shared page frame for lesson screens: back button with a tooltip,
/// centred reading width, no animation of its own.
class LessonScaffold extends StatelessWidget {
  const LessonScaffold({
    super.key,
    required this.title,
    required this.body,
    this.fallbackLocation = '/topics',
  });

  final String title;
  final Widget body;
  final String fallbackLocation;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: Icon(Icons.arrow_back, color: colors.primaryText),
          onPressed: () => popOrGo(context, fallbackLocation),
        ),
        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: colors.primaryText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: body,
          ),
        ),
      ),
    );
  }
}

/// Loads a lesson for the current UI locale and builds [builder] with it.
///
/// Every lesson route (lesson, worked examples, practice) builds through
/// this loader, so the lesson-availability policy is checked here before any
/// content loads: a lesson this build may not show (for example pending
/// educational review in production) shows the "not available" state, and
/// no lesson content or learner record is touched.
class LessonLoader extends StatefulWidget {
  const LessonLoader({
    super.key,
    required this.lessonId,
    required this.builder,
  });

  final String lessonId;
  final Widget Function(BuildContext context, Lesson lesson) builder;

  @override
  State<LessonLoader> createState() => _LessonLoaderState();
}

class _LessonLoaderState extends State<LessonLoader> {
  Future<Lesson>? _future;
  Locale? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_future == null || locale != _locale) {
      _locale = locale;
      _future = _loadIfAvailable(widget.lessonId, locale);
    }
  }

  static Future<Lesson> _loadIfAvailable(String lessonId, Locale locale) async {
    final decision =
        await LessonAvailabilityService.instance.decisionFor(lessonId);
    if (!decision.available) {
      throw LessonNotAvailableException(lessonId, decision);
    }
    return LessonCatalogService.instance.load(lessonId, locale);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<Lesson>(
      future: _future,
      builder: (context, snapshot) {
        final lesson = snapshot.data;
        if (lesson != null) return widget.builder(context, lesson);
        if (snapshot.hasError) {
          return LessonScaffold(
            title: l10n.lessonHubSectionTitle,
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l10n.lessonUnavailable,
                key: const Key('lessonUnavailableNotice'),
                style: TextStyle(color: colors.secondaryText),
              ),
            ),
          );
        }
        return LessonScaffold(
          title: l10n.lessonHubSectionTitle,
          body: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}

/// Truthful status notes shown at the top of lesson screens: draft review
/// status, and that the text is English when the UI language is not.
class LessonStatusNotes extends StatelessWidget {
  const LessonStatusNotes({super.key, required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final uiLanguage = Localizations.localeOf(context).languageCode;
    final textLanguage = lesson.locale.split('-').first;
    final notes = <(Key, IconData, String)>[
      if (lesson.reviewStatus == LessonReviewStatus.pendingEducationalReview)
        (
          const Key('lessonReviewPendingNote'),
          Icons.rate_review_outlined,
          l10n.lessonReviewPendingLabel
        ),
      if (uiLanguage != textLanguage)
        (
          const Key('lessonEnglishContentNotice'),
          Icons.info_outline,
          l10n.lessonEnglishContentNotice
        ),
    ];
    if (notes.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (final (key, icon, text) in notes)
          Padding(
            key: key,
            padding: const EdgeInsets.only(bottom: 8),
            child: LessonNote(icon: icon, text: text),
          ),
      ],
    );
  }
}

class LessonNote extends StatelessWidget {
  const LessonNote({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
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
          ExcludeSemantics(
            child: Icon(icon, size: 18, color: colors.secondaryText),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: colors.secondaryText, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

/// A heading that screen readers announce as a heading.
class LessonHeading extends StatelessWidget {
  const LessonHeading(this.text, {super.key, this.size = 18});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      header: true,
      child: Text(
        text,
        style: TextStyle(
          color: colors.primaryText,
          fontSize: size,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class LessonCard extends StatelessWidget {
  const LessonCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.divider),
      ),
      child: child,
    );
  }
}

/// Full-width primary action with a 48 dp minimum height that grows with
/// the text instead of clipping it at large text sizes.
class LessonPrimaryButton extends StatelessWidget {
  const LessonPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onPressed: onPressed,
        icon: Icon(icon ?? Icons.arrow_forward, size: 18),
        label: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

class LessonSecondaryButton extends StatelessWidget {
  const LessonSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onPressed: onPressed,
        icon: Icon(icon ?? Icons.arrow_forward, size: 18),
        label: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
