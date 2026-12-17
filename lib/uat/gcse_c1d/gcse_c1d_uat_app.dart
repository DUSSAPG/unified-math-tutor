import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../../app/reading_size_text_scaler.dart';
import '../../l10n/app_localizations.dart';
import '../../screens/lessons/lesson_recap_screen.dart';
import '../../screens/lessons/lesson_screen.dart';
import '../../screens/lessons/lesson_widgets.dart';
import '../../screens/lessons/lesson_worked_examples_screen.dart';
import '../../screens/lessons/lesson_practice_screen.dart';
import '../../services/lesson_availability_service.dart';
import '../../services/lesson_progress_service.dart';
import '../../services/local_preferences_service.dart';
import '../../services/locale_service.dart';
import '../../shared/theme/app_theme.dart';
import 'gcse_c1d_assembly.dart';

// GCSE-C1D isolated UAT shell. English-only, on purpose: it is a review
// tool, never shown to learners, so it adds no ARB keys (no translation
// backlog). The lesson screens themselves are the real ones.

/// Routes of the UAT shell. The launcher stands at `/topics/hub`, so the
/// real lesson routes and their `go`/`push` targets are unchanged.
GoRouter gcseC1dUatRouter({
  required GcseC1dProfileCatalog catalog,
  required LessonAvailabilityService availability,
}) =>
    GoRouter(
      initialLocation: '/topics/hub',
      routes: [
        GoRoute(path: '/', redirect: (_, __) => '/topics/hub'),
        GoRoute(
          path: '/topics/hub',
          builder: (_, __) => GcseC1dUatLauncher(
              catalog: catalog, availability: availability),
          routes: [
            GoRoute(
              path: 'lesson/:lessonId',
              builder: (_, s) =>
                  LessonScreen(lessonId: s.pathParameters['lessonId']!),
              routes: [
                GoRoute(
                  path: 'examples',
                  builder: (_, s) => LessonWorkedExamplesScreen(
                      lessonId: s.pathParameters['lessonId']!),
                ),
                GoRoute(
                  path: 'practice',
                  builder: (_, s) => LessonPracticeScreen(
                      lessonId: s.pathParameters['lessonId']!),
                ),
                GoRoute(
                  path: 'recap',
                  builder: (_, s) => LessonRecapScreen(
                      lessonId: s.pathParameters['lessonId']!),
                ),
              ],
            ),
          ],
        ),
        // LessonScaffold's Back falls back to /topics.
        GoRoute(path: '/topics', redirect: (_, __) => '/topics/hub'),
      ],
    );

class GcseC1dUatApp extends StatelessWidget {
  const GcseC1dUatApp({super.key, required this.router, this.ready});

  final GoRouter router;

  /// Completes when app services are initialised (AppBootstrap).
  final Future<void>? ready;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: LocaleService.instance.notifier,
      builder: (context, locale, _) => ValueListenableBuilder<ThemeMode>(
        valueListenable: LocalPreferencesService.instance.themeMode,
        builder: (context, themeMode, _) => MaterialApp.router(
          title: 'GCSE Counting UAT',
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeMode,
          locale: locale,
          supportedLocales: LocaleService.supported,
          localeResolutionCallback: LocaleService.resolveDeviceLocale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => FutureBuilder<void>(
            future: ready,
            builder: (context, snap) => snap.connectionState ==
                        ConnectionState.done ||
                    ready == null
                ? readingSizeAppBuilder(context, child)
                : const ColoredBox(
                    color: Colors.black,
                    child: Center(child: CircularProgressIndicator())),
          ),
        ),
      ),
    );
  }
}

/// The isolated UAT entry: draft status, the two review alternatives (no
/// default), theme, and the lesson records stored on this device.
class GcseC1dUatLauncher extends StatefulWidget {
  const GcseC1dUatLauncher({
    super.key,
    required this.catalog,
    required this.availability,
  });

  final GcseC1dProfileCatalog catalog;
  final LessonAvailabilityService availability;

  @override
  State<GcseC1dUatLauncher> createState() => _GcseC1dUatLauncherState();
}

class _GcseC1dUatLauncherState extends State<GcseC1dUatLauncher> {
  late final Future<LessonAvailabilityDecision> _decision =
      widget.availability.decisionFor(gcseC1dLessonId);
  late final Future<void> _progress = () async {
    final p = LessonProgressService.instance;
    await p.init();
    await p.refreshForScopeChange();
  }();

  static const _profileLabels = {
    'c1a_five_slots': 'Alternative A: five examples (C1A slots)',
    'c1b_seven_examples': 'Alternative B: seven examples (C1B draft)',
  };

  void _open(String profile) {
    widget.catalog.profile = profile;
    context.push(lessonPath(gcseC1dLessonId));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final text = TextStyle(color: colors.primaryText, fontSize: 15);
    final muted = TextStyle(color: colors.secondaryText, fontSize: 14);
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        automaticallyImplyLeading: false,
        title: Text('GCSE Counting: isolated UAT',
            style: TextStyle(
                color: colors.primaryText, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Review build only. Draft teaching content, not reviewed '
                  'or approved by an educator. Not available in the '
                  'production app. Educational acceptance: NO-GO.',
                  key: const Key('gcseC1dUatStatus'),
                  style: text,
                ),
                const SizedBox(height: 8),
                FutureBuilder<LessonAvailabilityDecision>(
                  future: _decision,
                  builder: (context, snap) => Text(
                    'Lesson availability in this build: '
                    '${snap.data?.reason.name ?? '…'}',
                    key: const Key('gcseC1dUatAvailability'),
                    style: muted,
                  ),
                ),
                const SizedBox(height: 20),
                LessonHeading('Choose a review alternative'),
                const SizedBox(height: 4),
                Text(
                  'Both alternatives are kept for educator review (R-3). '
                  'Neither is selected for learners.',
                  style: muted,
                ),
                const SizedBox(height: 12),
                for (final p in gcseC1dProfiles) ...[
                  LessonPrimaryButton(
                    key: ValueKey('gcseC1dUatOpen-$p'),
                    icon: Icons.play_arrow,
                    label: '${_profileLabels[p]}, '
                        '${widget.catalog.contract.profiles[p]!.length} '
                        'worked examples',
                    onPressed: () => _open(p),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 8),
                LessonHeading('Theme'),
                const SizedBox(height: 8),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: LocalPreferencesService.instance.themeMode,
                  builder: (context, mode, _) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final m in ThemeMode.values)
                        ChoiceChip(
                          key: ValueKey('gcseC1dUatTheme-${m.name}'),
                          label: Text(m.name),
                          selected: mode == m,
                          onSelected: (_) => LocalPreferencesService.instance
                              .setThemeMode(m),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                LessonHeading('Lesson records on this device'),
                const SizedBox(height: 8),
                FutureBuilder<void>(
                  future: _progress,
                  builder: (context, snap) => ValueListenableBuilder<int>(
                    valueListenable:
                        LessonProgressService.instance.updateSerial,
                    builder: (context, _, __) {
                      final records = LessonProgressService.instance
                          .recordsFor(gcseC1dLessonId);
                      final viewed = records
                          .where((r) => r['type'] == 'lesson_viewed')
                          .length;
                      final completed = records
                          .where((r) => r['type'] == 'lesson_completed')
                          .length;
                      final other = records.length - viewed - completed;
                      return Text(
                        'Viewed: $viewed. Completed: $completed. '
                        'Other records: $other.',
                        key: const Key('gcseC1dUatRecords'),
                        style: text,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
