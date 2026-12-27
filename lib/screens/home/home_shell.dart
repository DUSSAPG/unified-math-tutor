import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import '../../models/continue_learning_summary.dart';
import '../../models/continue_learning_resume_outcome.dart';
import '../../services/continue_learning_destination_resolver.dart';
import '../../services/topic_catalog_service.dart';
import '../../shared/continue_learning_progress.dart';
import '../../shared/responsive/app_breakpoints.dart';
import '../../shared/subtitle_fields.dart';
import '../../shared/theme/app_spacing.dart';
import '../../shared/theme/app_theme.dart';
import '../../services/canonical_identity_resolver.dart';
import '../../services/compact_landscape_nav_preference_service.dart';
import '../../services/continue_learning_service.dart';
import '../../services/greeting_service.dart';
import '../../services/learner_profiles_service.dart';
import '../../services/local_preferences_service.dart';
import '../../services/mascot_fuel_service.dart';
import '../../services/mental_math_vault_service.dart';
import '../../services/nav_visibility_service.dart';
import '../../services/onboarding_profile_service.dart';
import '../../services/streak_service.dart';
import '../../widgets/mascot_card.dart';
import '../../widgets/navigation/compact_landscape_nav_bar.dart';
import '../../widgets/onboarding/who_is_learning_sheet.dart';
import '../../widgets/shared/fade_in.dart';
import '../../widgets/shared/reward_confetti.dart';
import '../../widgets/shared/section_label.dart';

class HomeTabContent extends StatelessWidget {
  const HomeTabContent({super.key});

  @override
  Widget build(BuildContext context) => const _HomeContent();
}

// Branch indices, matching the StatefulShellRoute order in app/router.dart.
const _branchJourney = 3;
const _branchFormulas = 4;
const _branchProfile = 5;
const _branchTutor = 6;
const _branchHelp = 7;
const _branchCount = 8;

// On phone/tablet width the bottom bar only has room for 5 slots; anything
// past Journey collapses behind a "More" sheet instead of its own tab.
const _mobileMoreSlot = 4;

// Above this text scale, a translated label (e.g. German compound words) in
// one of 5 fixed ~64px-wide bottom-nav slots risks overflowing into a
// neighbouring tab — Flutter's default BottomNavigationBarType.fixed layout
// gives labels no built-in overflow protection. Rather than clip or remove
// labels at ordinary scale, switch to icon-only above this threshold, with
// the name preserved via Tooltip (visual long-press hint + screen-reader
// semantics) so no information is lost, just its always-visible rendering.
const _navLabelHideTextScaleThreshold = 1.3;

enum _MoreSheetAction {
  explore,
  interactiveStudios,
  formulas,
  tutor,
  profile,
  help,
  learningAnalytics,
  settings,
}

class AppShell extends StatelessWidget {
  final StatefulNavigationShell shell;

  const AppShell({super.key, required this.shell});

  void _goBranch(int index) {
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  Future<void> _openMoreSheet(BuildContext context) async {
    final router = GoRouter.of(context);
    final action = await showModalBottomSheet<_MoreSheetAction>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: context.appColors.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => _MoreSheet(
        onSelected: (action) =>
            Navigator.of(sheetContext, rootNavigator: true).pop(action),
      ),
    );
    if (action == null) return;

    switch (action) {
      case _MoreSheetAction.explore:
        router.push('/explore');
        break;
      case _MoreSheetAction.interactiveStudios:
        router.push('/interactive-studios');
        break;
      case _MoreSheetAction.formulas:
        _goBranch(_branchFormulas);
        break;
      case _MoreSheetAction.tutor:
        _goBranch(_branchTutor);
        break;
      case _MoreSheetAction.profile:
        _goBranch(_branchProfile);
        break;
      case _MoreSheetAction.help:
        _goBranch(_branchHelp);
        break;
      case _MoreSheetAction.learningAnalytics:
        router.push('/help/parent-teacher-tools');
        break;
      case _MoreSheetAction.settings:
        router.push('/profile/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final useRail = AppResponsive.isDesktop(context);
    final isCompactLandscape = AppResponsive.isCompactLandscapePhone(context);
    final isPhone = AppResponsive.isPhone(context);
    final contentPadding = isPhone ? AppSpacing.md : AppSpacing.lg;
    final l10n = AppLocalizations.of(context);

    final titles = <String>[
      l10n.navHome,
      l10n.navTopics,
      l10n.navPractice,
      l10n.navJourney,
      l10n.homeFormulaLibraryTitle,
      l10n.navProfile,
      l10n.availabilityNavTutor,
      l10n.navHelp,
    ];
    final currentIndex =
        shell.currentIndex >= 0 && shell.currentIndex < _branchCount
            ? shell.currentIndex
            : 0;

    // Rail labels have more room than the bottom bar's fixed slots, but no
    // built-in overflow protection either — cap at 2 lines with ellipsis,
    // matching _RailExploreButton's existing defensive pattern below.
    Widget railLabel(String text) => Text(
          text,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        );

    final railDestinations = [
      NavigationRailDestination(
        icon: const Icon(LucideIcons.home, size: 24),
        selectedIcon: const Icon(LucideIcons.home, size: 24),
        label: railLabel(l10n.navHome),
      ),
      NavigationRailDestination(
        icon: const Icon(LucideIcons.bookOpen, size: 24),
        selectedIcon: const Icon(LucideIcons.bookOpen, size: 24),
        label: railLabel(l10n.navTopics),
      ),
      NavigationRailDestination(
        icon: const Icon(LucideIcons.calculator, size: 24),
        selectedIcon: const Icon(LucideIcons.calculator, size: 24),
        label: railLabel(l10n.navPractice),
      ),
      NavigationRailDestination(
        icon: const Icon(LucideIcons.flame, size: 24),
        selectedIcon: const Icon(LucideIcons.flame, size: 24),
        label: railLabel(l10n.navJourney),
      ),
      NavigationRailDestination(
        icon: const Icon(LucideIcons.functionSquare, size: 24),
        selectedIcon: const Icon(LucideIcons.functionSquare, size: 24),
        label: railLabel(l10n.homeFormulaLibraryTitle),
      ),
      NavigationRailDestination(
        icon: const Icon(LucideIcons.settings, size: 24),
        selectedIcon: const Icon(LucideIcons.settings, size: 24),
        label: railLabel(l10n.navProfile),
      ),
      NavigationRailDestination(
        icon: const Icon(LucideIcons.brain, size: 24),
        selectedIcon: const Icon(LucideIcons.brain, size: 24),
        label: railLabel(l10n.availabilityNavTutor),
      ),
      NavigationRailDestination(
        icon: const Icon(LucideIcons.helpCircle, size: 24),
        selectedIcon: const Icon(LucideIcons.helpCircle, size: 24),
        label: railLabel(l10n.navHelp),
      ),
    ];

    // Active practice/timed-challenge/exam-sim sessions hide all shell chrome
    // (bottom nav / rail) so the focused flow owns the whole screen.
    return ValueListenableBuilder<bool>(
      valueListenable: NavVisibilityService.instance.hidden,
      builder: (context, navHidden, _) {
        final showChrome = !navHidden;
        return Scaffold(
          appBar: AppBar(title: Text(titles[currentIndex])),
          body: SafeArea(
            top: false,
            child: Row(
              children: [
                if (useRail && showChrome)
                  // NavigationRail's own destinations + trailing button can
                  // exceed the available height on short viewports (small
                  // landscape phones, resized browser windows). Wrapping in
                  // SingleChildScrollView + a min-height ConstrainedBox +
                  // IntrinsicHeight is Flutter's own documented fix for this
                  // (see NavigationRail's API docs "Usage" section) — it
                  // scrolls only when content genuinely doesn't fit, and
                  // still fills/centers normally otherwise.
                  LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints:
                              BoxConstraints(minHeight: constraints.maxHeight),
                          child: IntrinsicHeight(
                            child: NavigationRail(
                              selectedIndex: currentIndex,
                              onDestinationSelected: _goBranch,
                              labelType: NavigationRailLabelType.all,
                              destinations: railDestinations,
                              trailing: Expanded(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _RailExploreButton(
                                      label: l10n.exploreMathIntelligenceTitle,
                                      onTap: () => context.push('/explore'),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final maxWidth = AppResponsive.contentMaxWidth(context);

                      return Align(
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          width: maxWidth,
                          height: constraints.maxHeight,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              contentPadding,
                              contentPadding,
                              contentPadding,
                              0,
                            ),
                            child: shell,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: (useRail || !showChrome)
              ? null
              : isCompactLandscape
                  ? ValueListenableBuilder<bool>(
                      valueListenable: CompactLandscapeNavPreferenceService
                          .instance.collapsed,
                      builder: (context, navCollapsed, _) => navCollapsed
                          ? CompactLandscapeNavHandle(
                              onShow: () => CompactLandscapeNavPreferenceService
                                  .instance
                                  .setCollapsed(false),
                            )
                          : CompactLandscapeNavBar(
                              currentIndex: currentIndex <= _branchJourney
                                  ? currentIndex
                                  : _mobileMoreSlot,
                              onDestinationSelected: (index) {
                                if (index == _mobileMoreSlot) {
                                  _openMoreSheet(context);
                                  return;
                                }
                                _goBranch(index);
                              },
                              onHide: () => CompactLandscapeNavPreferenceService
                                  .instance
                                  .setCollapsed(true),
                            ),
                    )
                  : Builder(
                      builder: (context) {
                        final hideLabels =
                            MediaQuery.textScalerOf(context).scale(1.0) >
                                _navLabelHideTextScaleThreshold;
                        Widget navIcon(IconData icon, String label,
                            {required bool active}) {
                          final child = active
                              ? _NavGlowIcon(icon: icon)
                              : Icon(icon, size: 24);
                          // Tooltip carries the name via long-press + screen-reader
                          // semantics even when the visual label is hidden at large
                          // text scale, so no information is lost — only its
                          // always-visible rendering is.
                          return hideLabels
                              ? Tooltip(message: label, child: child)
                              : child;
                        }

                        return BottomNavigationBar(
                          type: BottomNavigationBarType.fixed,
                          showSelectedLabels: !hideLabels,
                          showUnselectedLabels: !hideLabels,
                          currentIndex: currentIndex <= _branchJourney
                              ? currentIndex
                              : _mobileMoreSlot,
                          onTap: (index) {
                            if (index == _mobileMoreSlot) {
                              _openMoreSheet(context);
                              return;
                            }
                            _goBranch(index);
                          },
                          items: [
                            BottomNavigationBarItem(
                              icon: navIcon(LucideIcons.home, l10n.navHome,
                                  active: false),
                              activeIcon: navIcon(
                                  LucideIcons.home, l10n.navHome,
                                  active: true),
                              label: l10n.navHome,
                            ),
                            BottomNavigationBarItem(
                              icon: navIcon(
                                  LucideIcons.bookOpen, l10n.navTopics,
                                  active: false),
                              activeIcon: navIcon(
                                  LucideIcons.bookOpen, l10n.navTopics,
                                  active: true),
                              label: l10n.navTopics,
                            ),
                            BottomNavigationBarItem(
                              icon: navIcon(
                                  LucideIcons.calculator, l10n.navPractice,
                                  active: false),
                              activeIcon: navIcon(
                                  LucideIcons.calculator, l10n.navPractice,
                                  active: true),
                              label: l10n.navPractice,
                            ),
                            BottomNavigationBarItem(
                              icon: navIcon(LucideIcons.flame, l10n.navJourney,
                                  active: false),
                              activeIcon: navIcon(
                                  LucideIcons.flame, l10n.navJourney,
                                  active: true),
                              label: l10n.navJourney,
                            ),
                            BottomNavigationBarItem(
                              icon: navIcon(
                                  LucideIcons.moreHorizontal, l10n.navMore,
                                  active: false),
                              activeIcon: navIcon(
                                  LucideIcons.moreHorizontal, l10n.navMore,
                                  active: true),
                              label: l10n.navMore,
                            ),
                          ],
                        );
                      },
                    ),
        );
      },
    );
  }
}

// ─── Rail-only Explore entry (desktop/tablet width) ───────────────────────────

class _RailExploreButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _RailExploreButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.compass, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── "More" sheet (mobile only) ───────────────────────────────────────────────

class _MoreSheet extends StatelessWidget {
  final ValueChanged<_MoreSheetAction> onSelected;

  const _MoreSheet({
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final media = MediaQuery.of(context);
        final maxHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : media.size.height;
        final sheetMaxHeight =
            (maxHeight - media.padding.top - 8).clamp(160.0, maxHeight);

        return AnimatedPadding(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: sheetMaxHeight),
              child: SingleChildScrollView(
                key: const Key('homeMoreSheetScrollView'),
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: colors.divider,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        child: Text(
                          l10n.navMore,
                          style: TextStyle(
                            color: colors.secondaryText,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                    _MoreSheetTile(
                      icon: LucideIcons.compass,
                      label: l10n.exploreMathIntelligenceTitle,
                      onTap: () => onSelected(_MoreSheetAction.explore),
                    ),
                    _MoreSheetTile(
                      icon: Icons.sports_soccer_outlined,
                      label: l10n.interactiveStudiosTitle,
                      onTap: () =>
                          onSelected(_MoreSheetAction.interactiveStudios),
                    ),
                    _MoreSheetTile(
                      icon: LucideIcons.functionSquare,
                      label: l10n.homeFormulaLibraryTitle,
                      onTap: () => onSelected(_MoreSheetAction.formulas),
                    ),
                    _MoreSheetTile(
                      icon: LucideIcons.brain,
                      label: l10n.availabilityNavTutor,
                      onTap: () => onSelected(_MoreSheetAction.tutor),
                    ),
                    _MoreSheetTile(
                      icon: LucideIcons.settings,
                      label: l10n.navProfile,
                      onTap: () => onSelected(_MoreSheetAction.profile),
                    ),
                    _MoreSheetTile(
                      icon: LucideIcons.helpCircle,
                      label: l10n.navHelp,
                      onTap: () => onSelected(_MoreSheetAction.help),
                    ),
                    _MoreSheetTile(
                      icon: Icons.insights_outlined,
                      label: l10n.parentTeacherTools,
                      onTap: () =>
                          onSelected(_MoreSheetAction.learningAnalytics),
                    ),
                    _MoreSheetTile(
                      icon: LucideIcons.settings,
                      label: l10n.settingsTitle,
                      onTap: () => onSelected(_MoreSheetAction.settings),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MoreSheetTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MoreSheetTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ListTile(
      leading: Icon(icon, color: colors.accent),
      title: Text(label, style: TextStyle(color: colors.primaryText)),
      onTap: onTap,
    );
  }
}

// ─── Dashboard ───────────────────────────────────────────────────────────────

class _HomeContent extends StatefulWidget {
  const _HomeContent();

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  bool _whatsNewDismissed = false;

  @override
  void initState() {
    super.initState();
    MascotFuelService.instance.init();
  }

  @override
  Widget build(BuildContext context) {
    // viewPaddingOf is not zeroed out by SafeArea, so it reliably captures
    // the home indicator height even inside nested SafeArea wrappers.
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom +
        kBottomNavigationBarHeight +
        AppSpacing.xl;
    final l10n = AppLocalizations.of(context);

    return FadeIn(
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('home'),
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Header
            const _HeroGreeting(),
            const SizedBox(height: 10),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _StreakBadge(),
                _RewardsChip(),
                _ThemeQuickToggle(),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            // 1c. What's New card (dismissable, no persistence)
            if (!_whatsNewDismissed) ...[
              _WhatsNewCard(
                onDismiss: () => setState(() => _whatsNewDismissed = true),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.sm),

            const MascotCard(),
            const SizedBox(height: AppSpacing.sm),
            const _DailyMissionCard(),
            const SizedBox(height: AppSpacing.sm),
            const _MathStudioCard(),
            const SizedBox(height: AppSpacing.sm),
            const _MentalMathVaultCard(),
            const SizedBox(height: AppSpacing.sm),
            const _DailyBrainTeaserCard(),
            const SizedBox(height: AppSpacing.sm),
            const _FormulaLibraryCard(),
            const SizedBox(height: AppSpacing.lg),

            // 2. Continue Learning
            SectionLabel(text: l10n.homeSectionContinueLearning),
            const SizedBox(height: AppSpacing.sm),
            const ContinueLearningCard(),
            const SizedBox(height: AppSpacing.sm),

            // 3. Primary CTA
            const _StartPracticeButton(),
            const SizedBox(height: AppSpacing.lg),

            // 4. Topics
            SectionLabel(
              text: l10n.navTopics,
              actionLabel: l10n.homeViewAll,
              onAction: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            _TopicRowCard(
              title: l10n.homeTopicFractionsTitle,
              subtitle: l10n.homeTopicFractionsSubtitle,
              icon: Icons.percent,
              iconColor: Color(0xFF3D7EFF),
              iconBg: Color(0x1A3D7EFF),
              progress: 0.55,
            ),
            const SizedBox(height: 10),
            _TopicRowCard(
              title: l10n.homeTopicAlgebraTitle,
              subtitle: l10n.homeTopicAlgebraSubtitle,
              icon: Icons.functions,
              iconColor: Color(0xFF7C5FFF),
              iconBg: Color(0x1A7C5FFF),
              progress: 0.28,
            ),
            const SizedBox(height: 10),
            _TopicRowCard(
              title: l10n.homeTopicStatisticsTitle,
              subtitle: l10n.homeTopicStatisticsSubtitle,
              icon: Icons.bar_chart,
              iconColor: Color(0xFF00BCD4),
              iconBg: Color(0x1A00BCD4),
              progress: 0.12,
            ),
            const SizedBox(height: AppSpacing.lg),

            // 5. Journey teaser (full progress/achievements live on the
            // dedicated Journey tab)
            SectionLabel(text: l10n.homeSectionProgress),
            const SizedBox(height: AppSpacing.sm),
            const _JourneyTeaserCard(),
            const SizedBox(height: AppSpacing.lg),

            // 7. Oxford Track
            SectionLabel(text: l10n.homeSectionOxfordTrack),
            const SizedBox(height: AppSpacing.sm),
            const _OxfordTrackCard(),
            const SizedBox(height: AppSpacing.lg),

            // 8. Learning Paths
            SectionLabel(text: l10n.homeSectionLearningPaths),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _LearningPathCard(
                    icon: Icons.percent,
                    iconColor: Color(0xFF3D7EFF),
                    iconBg: Color(0x1A3D7EFF),
                    title: l10n.homeLearningFractionsTitle,
                    subtitle: l10n.homeLearningFractionsSubtitle,
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _LearningPathCard(
                    icon: Icons.bar_chart,
                    iconColor: Color(0xFF00BCD4),
                    iconBg: Color(0x1A00BCD4),
                    title: l10n.homeLearningStatisticsTitle,
                    subtitle: l10n.homeLearningStatisticsSubtitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // 9. Exam Packs
            SectionLabel(text: l10n.homeSectionExamPacks),
            const SizedBox(height: AppSpacing.sm),
            const _ExamPacksCard(),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

class _MathStudioCard extends StatelessWidget {
  const _MathStudioCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: const Icon(
          LucideIcons.sparkles,
          color: Color(0xFFFFBD00),
          size: 32,
        ),
        title: Text(
          l10n.mathStudioNavCardTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(l10n.mathStudioNavCardSubtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/math-studio'),
      ),
    );
  }
}

class _MentalMathVaultCard extends StatelessWidget {
  const _MentalMathVaultCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: const Icon(
          Icons.calculate_outlined,
          color: Color(0xFF5B8EFF),
          size: 32,
        ),
        title: Text(
          l10n.mentalMathVaultTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(l10n.mentalMathVaultSubtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/mental-math'),
      ),
    );
  }
}

class _FormulaLibraryCard extends StatelessWidget {
  const _FormulaLibraryCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: const Icon(
          Icons.functions,
          color: Color(0xFF34C759),
          size: 32,
        ),
        title: Text(
          l10n.homeFormulaLibraryTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(l10n.homeFormulaLibrarySubtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go('/formulas'),
      ),
    );
  }
}

class _DailyBrainTeaserCard extends StatelessWidget {
  const _DailyBrainTeaserCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    return FutureBuilder<DailyBrainTeaser>(
      future: MentalMathVaultService.instance.getDailyTeaser(
        DateTime.now(),
        locale,
      ),
      builder: (context, snapshot) => Card(
        child: ListTile(
          contentPadding: const EdgeInsets.all(14),
          leading: const Icon(
            Icons.psychology_alt,
            color: Color(0xFF7C5FFF),
            size: 32,
          ),
          title: Text(
            l10n.dailyBrainTeaser,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            snapshot.data?.teaser ?? l10n.loading,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: snapshot.hasData ? () => context.push('/daily-teaser') : null,
        ),
      ),
    );
  }
}

class _DailyMissionCard extends StatelessWidget {
  const _DailyMissionCard();

  @override
  Widget build(BuildContext context) {
    final service = MascotFuelService.instance;
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return ValueListenableBuilder<int>(
      valueListenable: service.dailyMissionProgress,
      builder: (context, progress, _) => Stack(
        children: [
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => context.go(
                '/practice',
                extra: const {'autoStart': true},
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.rocket_launch_outlined,
                          color: Color(0xFFFFBD00),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.dailyMissionTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                l10n.dailyMissionSubtitle,
                                style: TextStyle(
                                  color: colors.secondaryText,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // MI-PRODUCT-06: spoken as "3 / 5 completed" after
                        // the title and subtitle; visible text unchanged.
                        Text(
                          '$progress/5',
                          semanticsLabel: l10n.homeDailyGoalProgress(
                              progress, MascotFuelService.missionTarget),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // The bar repeats the count as a bare percentage, which
                    // Android spoke first ("60, …"); the text above says it.
                    ExcludeSemantics(
                      child: LinearProgressIndicator(
                        value: progress / MascotFuelService.missionTarget,
                        minHeight: 7,
                        borderRadius: BorderRadius.circular(5),
                        backgroundColor: colors.divider,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: ValueListenableBuilder<int>(
                valueListenable: service.celebrationSerial,
                // No per-value Key here: the same RewardConfetti State
                // must stay mounted across serial changes so its
                // didUpdateWidget can tell "a new milestone just fired"
                // apart from "this widget just mounted" — see
                // reward_confetti.dart's class doc.
                builder: (context, serial, _) => RewardConfetti(
                  serial: serial,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Journey teaser card ──────────────────────────────────────────────────────

class _JourneyTeaserCard extends StatelessWidget {
  const _JourneyTeaserCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/journey'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_fire_department,
                  color: Color(0xFFFF6B35),
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ValueListenableBuilder<int>(
                      valueListenable: StreakService.instance.days,
                      builder: (context, days, _) => Text(
                        // MI-PRODUCT-03 O-1: the zero-day fallback used the
                        // placeholder "5 Day Streak"; show the real count.
                        l10n.homeStreakCount(days),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: colors.primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.journeyTeaserSubtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: colors.tertiaryText),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── 1. Header ────────────────────────────────────────────────────────────────

class _HeroGreeting extends StatelessWidget {
  const _HeroGreeting();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final onboarding = OnboardingProfileService.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([
        onboarding.userType,
        onboarding.preferredDisplayName,
        onboarding.childName,
        LearnerProfilesService.instance.profiles,
        LearnerProfilesService.instance.activeLearnerId,
      ]),
      builder: (context, _) {
        // Canonical identity precedence — see canonical_identity_resolver.dart.
        // Never reads LocalAccountService (account sign-in metadata is a
        // separate concept from this learner-facing name).
        final isLearnerRole = isLearnerFacingRole(onboarding.userType.value);
        final name = resolveLearnerFacingName(
          userType: onboarding.userType.value,
          preferredDisplayName: onboarding.preferredDisplayName.value,
          activeLearnerName:
              LearnerProfilesService.instance.activeLearner?.name,
          legacyChildName: onboarding.childName.value,
        );
        final greeting = greetingFor(
          l10n,
          greetingPeriodFor(DateTime.now()),
          name,
        );
        // MI-PRODUCT-06: separators only between non-empty fields (the
        // translated copy carries a stray leading "· ").
        final subtitle = joinSubtitleFields([l10n.homeStreakGoalMessage]);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                key: const ValueKey('homeHeroSubtitle'),
                style: TextStyle(color: colors.secondaryText, fontSize: 13),
              ),
            ],
            if (isLearnerRole) ...[
              const SizedBox(height: 10),
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => showWhoIsLearningSheet(context),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: colors.cardSurface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: colors.divider),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (LearnerProfilesService
                          .instance.profiles.value.isNotEmpty) ...[
                        Text(
                          l10n.homeLearningAsLabel(
                              onboarding.childName.value ?? ''),
                          style: TextStyle(
                            color: colors.secondaryText,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.homeSwitchLearnerAction,
                          style: TextStyle(
                            color: colors.accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ] else
                        Text(
                          l10n.whoIsLearningAddLearner,
                          style: TextStyle(
                            color: colors.accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => context.push('/family-studio'),
                icon: const Icon(Icons.family_restroom, size: 16),
                label: Text(l10n.familyStudioHubTitle),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ─── 1b. Streak Badge ────────────────────────────────────────────────────────

class _StreakBadge extends StatelessWidget {
  const _StreakBadge();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Stack(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B35).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: const Color(0xFFFF6B35).withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.local_fire_department,
                      color: Color(0xFFFF6B35), size: 16),
                  const SizedBox(width: 6),
                  ValueListenableBuilder<int>(
                    valueListenable: StreakService.instance.days,
                    builder: (context, days, _) => Text(
                      // MI-PRODUCT-03 O-1: never the "5 Day Streak"
                      // placeholder; a fresh learner sees 0.
                      AppLocalizations.of(context).homeStreakCount(days),
                      style: const TextStyle(
                        color: Color(0xFFFF6B35),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: ValueListenableBuilder<int>(
                  valueListenable: StreakService.instance.celebrationSerial,
                  // No per-value Key — see the note on the daily-mission
                  // confetti above; a stable State is required for
                  // didUpdateWidget to detect genuine new triggers.
                  builder: (context, serial, _) =>
                      RewardConfetti(serial: serial),
                ),
              ),
            ),
          ],
        ),
        ValueListenableBuilder<int?>(
          valueListenable: StreakService.instance.lastMilestone,
          builder: (context, milestone, _) {
            if (milestone == null) return const SizedBox.shrink();
            return Chip(
              label: Text(
                AppLocalizations.of(context).homeMilestone(milestone),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _RewardsChip extends StatelessWidget {
  const _RewardsChip();

  @override
  Widget build(BuildContext context) {
    final prefs = LocalPreferencesService.instance;
    final colors = context.appColors;
    return ValueListenableBuilder<bool>(
      valueListenable: prefs.rewardsEnabled,
      builder: (context, enabled, _) => FilterChip(
        selected: enabled,
        avatar: Icon(
          Icons.auto_awesome,
          size: 15,
          color: enabled ? colors.warning : colors.secondaryText,
        ),
        label: Text(
          enabled
              ? AppLocalizations.of(context).homeRewardsOn
              : AppLocalizations.of(context).homeRewardsOff,
        ),
        onSelected: prefs.setRewardsEnabled,
      ),
    );
  }
}

/// Home-screen quick toggle for the app's single theme authority
/// (LocalPreferencesService.instance.themeMode — the same ValueNotifier
/// AppearanceScreen reads and writes, so the two are always in sync with
/// no extra plumbing). Cycles Light → Dark → System on tap, applies and
/// persists immediately via setThemeMode.
class _ThemeQuickToggle extends StatelessWidget {
  const _ThemeQuickToggle();

  static const List<ThemeMode> _cycle = [
    ThemeMode.light,
    ThemeMode.dark,
    ThemeMode.system,
  ];

  static IconData _iconFor(ThemeMode mode) => switch (mode) {
        ThemeMode.light => Icons.light_mode,
        ThemeMode.dark => Icons.dark_mode,
        ThemeMode.system => Icons.brightness_auto,
      };

  static String _labelFor(AppLocalizations l10n, ThemeMode mode) =>
      switch (mode) {
        ThemeMode.light => l10n.appearanceThemeLight,
        ThemeMode.dark => l10n.appearanceThemeDark,
        ThemeMode.system => l10n.appearanceThemeSystem,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: LocalPreferencesService.instance.themeMode,
      builder: (context, mode, _) {
        final label = _labelFor(l10n, mode);
        void cycle() {
          final next = _cycle[(_cycle.indexOf(mode) + 1) % _cycle.length];
          LocalPreferencesService.instance.setThemeMode(next);
        }

        // A precise, stateful announcement ("Theme: Dark. Change theme")
        // rather than just the visible word. Built by hand instead of
        // ActionChip: an ActionChip is its own semantics container, so an
        // ancestor Semantics(label:) sits beside it as a second node
        // instead of describing it — MergeSemantics only folds the two
        // together correctly when the descendant's own label is silenced
        // (ExcludeSemantics) first, which needs a Material/InkWell of our
        // own to still expose the real tap + keyboard-focus actions.
        return MergeSemantics(
          child: Semantics(
            button: true,
            label: l10n.homeThemeToggleSemanticLabel(label),
            child: Material(
              color: colors.elevatedSurface,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: cycle,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.divider),
                  ),
                  child: ExcludeSemantics(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _iconFor(mode),
                          size: 15,
                          color: colors.secondaryText,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          style: TextStyle(
                            color: colors.primaryText,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── 2. Continue Learning card ────────────────────────────────────────────────

class ContinueLearningCard extends StatefulWidget {
  const ContinueLearningCard({super.key});
  @override
  State<ContinueLearningCard> createState() => _ContinueLearningCardState();
}

class _ContinueLearningCardState extends State<ContinueLearningCard> {
  Object? _checkpoint;
  int _serial = -1;
  Locale? _locale;
  Future<ResolvedPracticeResume?>? _validation;
  Future<TopicDisplay>? _topic;
  bool _busy = false;

  Future<void> _resume() async {
    if (_busy) return;
    setState(() => _busy = true);
    final service = ContinueLearningService.instance;
    final outcome = await service.attemptResumePracticeSession();
    if (!mounted) return;
    setState(() => _busy = false);
    if (outcome is ContinueLearningResumeAvailable &&
        outcome.resume.learnerScopeId == service.currentLearnerScopeId &&
        outcome.resume.checkpointId ==
            service.currentCheckpoint?.checkpointId) {
      context.go('/practice', extra: outcome.resume);
    } else {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(outcome is ContinueLearningResumeOnHold
              ? l10n.homeResumeOnHold
              : l10n.homeResumeUnavailable)));
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: ContinueLearningService.instance.updateSerial,
        builder: (context, serial, _) {
          final service = ContinueLearningService.instance;
          final checkpoint = service.currentCheckpoint;
          final locale = Localizations.localeOf(context);
          if (!identical(_checkpoint, checkpoint) ||
              _serial != serial ||
              _locale != locale) {
            _checkpoint = checkpoint;
            _serial = serial;
            _locale = locale;
            _validation =
                checkpoint == null ? null : service.previewPracticeResume();
            _topic = checkpoint?.topicId == null
                ? null
                : TopicCatalogService().byId(checkpoint!.topicId!, locale);
          }
          final colors = context.appColors;
          final l10n = AppLocalizations.of(context);
          return Container(
            decoration: BoxDecoration(
                color: colors.cardSurface,
                borderRadius: BorderRadius.circular(16)),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (checkpoint != null)
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: FutureBuilder<TopicDisplay>(
                          key: ValueKey(
                              '${checkpoint.learnerScopeId}:${checkpoint.topicId}:$locale'),
                          future: _topic,
                          builder: (context, topic) => Text(
                              '${checkpoint.curriculumLevel.toUpperCase()} · ${topic.data?.title ?? l10n.navPractice}',
                              key: const ValueKey('homeContinueTopicStage'),
                              style: Theme.of(context).textTheme.titleLarge)),
                    ),
                  _ContinueLearningProgressRow(colors: colors),
                  if (checkpoint != null)
                    FutureBuilder<ResolvedPracticeResume?>(
                      future: _validation,
                      builder: (context, result) {
                        if (result.connectionState != ConnectionState.done) {
                          return Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Text(l10n.loading));
                        }
                        if (result.data == null) {
                          // MI-CURR-20B: a session paused on a held question
                          // is kept; say so rather than the generic copy.
                          final onHold =
                              service.currentCheckpointReferencesIntegrityHold;
                          return Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Text(
                                  onHold
                                      ? l10n.homeResumeOnHold
                                      : l10n.homeResumeUnavailable,
                                  key: ValueKey(onHold
                                      ? 'homeResumeOnHold'
                                      : 'homeResumeUnavailable')));
                        }
                        return Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: FilledButton(
                                key: const ValueKey('homeResumeAction'),
                                onPressed: _busy ? null : _resume,
                                child: Text(_busy
                                    ? l10n.loading
                                    : l10n.homeResumeAction)));
                      },
                    ),
                ]),
          );
        },
      );
}

/// MI-PRODUCT-09 (OB-4). Shows the current learner's in-progress Practice
/// session as "answered of total" with a matching bar, a "no session"
/// message when the service has loaded and found none, and nothing at all
/// before it has loaded. See [ContinueLearningProgress] for the definition.
class _ContinueLearningProgressRow extends StatelessWidget {
  const _ContinueLearningProgressRow({required this.colors});

  final AppSemanticColors colors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final service = ContinueLearningService.instance;
    final progress =
        ContinueLearningProgress.fromSummary(service.currentSummary);
    final textStyle = TextStyle(color: colors.secondaryText, fontSize: 13);
    const textPadding =
        EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm);

    if (progress != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: textPadding,
            child: Text(
              l10n.homeContinueSessionProgress(
                  progress.stage, progress.answered, progress.total),
              key: const ValueKey('homeContinueProgressLabel'),
              style: textStyle,
            ),
          ),
          // The label above already speaks the numbers; the bar would only
          // add a bare percentage to the spoken description.
          ExcludeSemantics(
            child: LinearProgressIndicator(
              key: const ValueKey('homeContinueProgressBar'),
              value: progress.fraction,
              minHeight: 4,
              backgroundColor: colors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
            ),
          ),
        ],
      );
    }
    if (service.status == ContinueLearningEvidenceStatus.noCheckpoint) {
      return Padding(
        padding: textPadding,
        child: Text(
          l10n.homeContinueNoSession,
          key: const ValueKey('homeContinueNoSession'),
          style: textStyle,
        ),
      );
    }
    // Not loaded yet, or a checkpoint without usable counts: no claim.
    return const SizedBox.shrink();
  }
}

// ─── 3. Start Practice Session button ────────────────────────────────────────

class _StartPracticeButton extends StatelessWidget {
  const _StartPracticeButton();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      // A minimum rather than a fixed height: at ordinary text scale the
      // button is the same 52px it always was, but at large accessibility
      // text scales a 2-line label can grow past that instead of being
      // clipped by the ClipRRect above (a fixed height would crop the
      // second line on this — the single most prominent CTA on Home).
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF7B3FFF), Color(0xFF5B8EFF)],
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => context.go('/practice'),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    const Icon(
                      LucideIcons.sparkles,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context).homeStartPracticeSession,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── 4. Topic row card ────────────────────────────────────────────────────────

class _TopicRowCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final double progress;

  const _TopicRowCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          debugPrint('Topic tapped: $title');
          context.go('/practice');
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          iconBg,
                          Color.lerp(iconBg, iconColor, 0.2)!,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: iconColor.withValues(alpha: 0.22),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: iconColor, size: 22),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: colors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: colors.tertiaryText),
                ],
              ),
            ),
            LinearProgressIndicator(
              value: progress,
              minHeight: 3,
              backgroundColor: colors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(iconColor),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── 7. Oxford Track ──────────────────────────────────────────────────────────

class _OxfordTrackCard extends StatelessWidget {
  const _OxfordTrackCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/upgrade'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF003040),
                      Color.lerp(const Color(0xFF003040),
                          const Color(0xFF00BCD4), 0.18)!,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00BCD4).withValues(alpha: 0.22),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  LucideIcons.graduationCap,
                  color: Color(0xFF00BCD4),
                  size: 32,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Builder(
                  builder: (context) {
                    final l10n = AppLocalizations.of(context);
                    final colors = context.appColors;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n.homeSectionOxfordTrack,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: colors.primaryText,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF9500),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                l10n.availabilityHomePremiumRequired,
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.availabilityHomeOxfordTrackSubtitle,
                          style: TextStyle(
                              fontSize: 13, color: colors.secondaryText),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── 8. Learning Paths ────────────────────────────────────────────────────────

class _LearningPathCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;

  const _LearningPathCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          debugPrint('Learning path tapped: $title');
          context.go('/topics');
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      iconBg,
                      Color.lerp(iconBg, iconColor, 0.2)!,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: iconColor.withValues(alpha: 0.22),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: colors.primaryText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: colors.secondaryText,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Nav Glow Icon ───────────────────────────────────────────────────────────

class _NavGlowIcon extends StatelessWidget {
  final IconData icon;
  const _NavGlowIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    final accent = context.appColors.accent;
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accent.withValues(alpha: 0.12),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.35),
                blurRadius: 12,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
        Icon(icon, color: accent),
      ],
    );
  }
}

// ─── 9. Exam Packs ───────────────────────────────────────────────────────────

class _ExamPacksCard extends StatelessWidget {
  const _ExamPacksCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF002244),
                        Color.lerp(const Color(0xFF002244),
                            const Color(0xFF3D7EFF), 0.18)!,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF3D7EFF).withValues(alpha: 0.22),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    LucideIcons.bookOpen,
                    color: Color(0xFF3D7EFF),
                    size: 32,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final l10n = AppLocalizations.of(context);
                      final colors = context.appColors;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.homeSectionExamPacks,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: colors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.homeExamPacksSubtitle,
                            style: TextStyle(
                              fontSize: 13,
                              color: colors.secondaryText,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Builder(builder: (context) {
              final accent = context.appColors.accent;
              return OutlinedButton(
                onPressed: () => context.push('/packs'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: accent,
                  side: BorderSide(color: accent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  minimumSize: const Size(double.infinity, 44),
                ),
                child: Text(AppLocalizations.of(context).homeViewExamPacks),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// ─── 1c. What's New Card ─────────────────────────────────────────────────────

class _WhatsNewCard extends StatelessWidget {
  final VoidCallback onDismiss;
  const _WhatsNewCard({required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.elevatedSurface, colors.cardSurface],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.new_releases_outlined,
              color: colors.accent,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeWhatsNewTitle,
                  style: TextStyle(
                    color: colors.primaryText,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.availabilityHomeWhatsNewBody,
                  style: TextStyle(
                    color: colors.secondaryText,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDismiss,
            child: Icon(Icons.close, color: colors.tertiaryText, size: 18),
          ),
        ],
      ),
    );
  }
}
