import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/safe_navigation.dart';
import '../../core/config/build_flags.dart';
import '../../services/learner_profiles_service.dart';
import '../../services/local_account_service.dart';
import '../../services/local_preferences_service.dart';
import '../../services/onboarding_profile_service.dart';
import '../../shared/theme/app_theme.dart';
import '../../widgets/settings/parent_gate.dart';
import '../../widgets/shared/route_link_card.dart';
import 'parent_content.dart';
import 'parent_progress.dart';
import 'parent_guide_mapping.dart';
import 'parent_maths_help.dart' show parentStageLabel;
import 'parent_maths_help_catalog.dart';
import 'parent_maths_help_view.dart';
import 'parent_support_view.dart';

const parentIntelligenceLocation = '/dev/parent-intelligence';

class ParentIntelligenceDevEntry extends StatelessWidget {
  const ParentIntelligenceDevEntry({super.key});

  @override
  Widget build(BuildContext context) {
    if (!BuildFlags.parentIntelligencePilot) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: RouteLinkCard(
        key: const Key('parentIntelligenceDevEntry'),
        icon: Icons.family_restroom_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        title: 'Developer preview: Parent Intelligence',
        subtitle:
            'Local evidence and original drafts. Educator review pending.',
        onTap: () => context.push(parentIntelligenceLocation),
      ),
    );
  }
}

/// Reuses the actual PIN gate, without Family Studio grace access. Roles are
/// self-declared locally, not verified parental authority: developer use only.
class ParentIntelligenceScreen extends StatelessWidget {
  const ParentIntelligenceScreen({super.key, this.source});
  final ParentProgressSource? source;

  @override
  Widget build(BuildContext context) {
    if (!BuildFlags.parentIntelligencePilot) {
      return const _Unavailable(message: 'Developer preview is unavailable.');
    }
    return ListenableBuilder(
      listenable: Listenable.merge([
        OnboardingProfileService.instance.userType,
        LocalPreferencesService.instance.parentToolsEnabled,
        LocalAccountService.instance.notifier,
      ]),
      builder: (context, _) {
        final role = OnboardingProfileService.instance.userType.value;
        if (role != 'parent' && role != 'teacher') {
          return const _Unavailable(
              message: 'A Parent or Teacher role is required. '
                  'Use the existing profile settings.');
        }
        return ParentGate(
          builder: (_) =>
              _Workspace(source: source ?? LocalParentProgressSource()),
        );
      },
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => popOrGo(context, '/profile')),
          title: const Text('Parent Intelligence'),
        ),
        body: SafeArea(
            child: ListView(
                padding: const EdgeInsets.all(20), children: [Text(message)])),
      );
}

class _Workspace extends StatefulWidget {
  const _Workspace({required this.source});
  final ParentProgressSource source;
  @override
  State<_Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<_Workspace> with WidgetsBindingObserver {
  late final ParentProgressController controller;
  final profiles = LearnerProfilesService.instance;
  int section = 0;
  String? _helpId;

  /// MI-PARENT-07: how the open guide was reached. Transient UI state only.
  _GuideOrigin _origin = _GuideOrigin.browse;
  final _journeyKey = GlobalKey();
  final _scroll = ScrollController();

  static const _sections = [
    (0, "My Child’s Progress"),
    (1, 'Coach My Child'),
    (2, 'Maths at Home'),
    (3, 'Maths Help')
  ];

  /// The overview is the workspace home: Back from any other area returns
  /// here first, and only Back from here (or Close) leaves the workspace.
  void _returnToOverview() => setState(() {
        section = 0;
        _origin = _GuideOrigin.browse;
      });

  void _openGuide(String id, _GuideOrigin origin) {
    setState(() {
      section = 3;
      _helpId = id;
      _origin = origin;
    });
    _revealJourney();
  }

  /// Brings the journey context to the top of the list. At large text sizes
  /// it may be beyond the lazily built range, so step down until it exists.
  void _revealJourney([int attempt = 0]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || section != 3) return;
      final target = _journeyKey.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(target);
        return;
      }
      if (attempt >= 20 || !_scroll.hasClients) return;
      final position = _scroll.position;
      if (position.pixels >= position.maxScrollExtent) return;
      _scroll.jumpTo(math.min(position.maxScrollExtent,
          position.pixels + position.viewportDimension / 2));
      WidgetsBinding.instance.scheduleFrame();
      _revealJourney(attempt + 1);
    });
  }

  @override
  void initState() {
    super.initState();
    controller = ParentProgressController(widget.source);
    profiles.profiles.addListener(_rosterChanged);
    profiles.activeLearnerId.addListener(_identityChanged);
    LocalAccountService.instance.notifier.addListener(_identityChanged);
    WidgetsBinding.instance.addObserver(this);
  }

  void _rosterChanged() {
    if (!profiles.profiles.value.any((p) => p.id == controller.learnerId)) {
      _identityChanged();
    }
    setState(() {});
  }

  void _identityChanged() {
    section = 0;
    _helpId = null;
    _origin = _GuideOrigin.browse;
    unawaited(controller.select(null));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _identityChanged();
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    profiles.profiles.removeListener(_rosterChanged);
    profiles.activeLearnerId.removeListener(_identityChanged);
    LocalAccountService.instance.notifier.removeListener(_identityChanged);
    controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final prefs = LocalPreferencesService.instance;
          if (!prefs.parentAccessGranted || !prefs.parentToolsEnabled.value) {
            return ParentGate(builder: (_) => const SizedBox.shrink());
          }
          final colors = context.appColors;
          final choices = {
            for (final p in profiles.profiles.value)
              if (p.id.trim().isNotEmpty) p.id: p
          };
          final selected = choices[controller.learnerId];
          final width = MediaQuery.sizeOf(context).width;
          final side = math.max(20.0, (width - 840) / 2);
          return PopScope(
            canPop: section == 0,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _returnToOverview();
            },
            child: Scaffold(
              backgroundColor: colors.background,
              appBar: AppBar(
                toolbarHeight:
                    MediaQuery.textScalerOf(context).scale(18) > 27 ? 112 : 72,
                leading: BackButton(
                    onPressed: () => section == 0
                        ? popOrGo(context, '/profile')
                        : _returnToOverview()),
                title: Text('Parent Intelligence',
                    maxLines: 2, style: Theme.of(context).textTheme.titleLarge),
                actions: [
                  IconButton(
                    tooltip: 'Close Parent Intelligence',
                    onPressed: () => popOrGo(context, '/profile'),
                    icon: const Icon(Icons.close),
                  )
                ],
              ),
              body: SafeArea(
                  child: ListView(
                key: ValueKey('${controller.learnerId}:$section'),
                controller: _scroll,
                padding: EdgeInsets.symmetric(horizontal: side, vertical: 20),
                children: [
                  _card(context, [
                    if (BuildFlags.parentAndroidLab)
                      const Text('Synthetic data only · MI Parent Lab 03'),
                    Text('Developer preview · English draft',
                        style: Theme.of(context).textTheme.titleMedium),
                    const Text(
                        'Educator review pending. Not approved for learner distribution.'),
                    const Text(
                        'Local role and PIN checks are not proof of parental authority.'),
                  ]),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    key: ValueKey('learner:${controller.learnerId}'),
                    initialValue: selected?.id,
                    isExpanded: true,
                    decoration: const InputDecoration(
                        labelText: 'Select learner explicitly'),
                    hint: const Text('Choose a learner'),
                    items: [
                      for (final p in choices.values)
                        DropdownMenuItem(
                            value: p.id,
                            child:
                                Text(p.name, overflow: TextOverflow.ellipsis))
                    ],
                    onChanged: (id) {
                      section = 0;
                      _helpId = null;
                      _origin = _GuideOrigin.browse;
                      unawaited(controller.select(id));
                    },
                  ),
                  if (choices.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text(
                          'No learner profiles available. Add one using the existing Profile tools.'),
                    ),
                  const SizedBox(height: 16),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final entry in _sections)
                      MergeSemantics(
                          child: Semantics(
                        selected: section == entry.$1,
                        child: OutlinedButton(
                          key: ValueKey('parentSection:${entry.$1}'),
                          style: section == entry.$1
                              ? OutlinedButton.styleFrom(
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .secondaryContainer,
                                  foregroundColor: Theme.of(context)
                                      .colorScheme
                                      .onSecondaryContainer,
                                  side: BorderSide(
                                      width: 2,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary))
                              : null,
                          onPressed: () => setState(() {
                            section = entry.$1;
                            _origin = _GuideOrigin.browse;
                          }),
                          child: Text(entry.$2),
                        ),
                      )),
                  ]),
                  const SizedBox(height: 20),
                  if (selected != null)
                    Semantics(
                        header: true,
                        child: Text('Selected learner: ${selected.name}',
                            key: const Key('selectedParentLearner'),
                            style: Theme.of(context).textTheme.titleLarge)),
                  const SizedBox(height: 12),
                  if (section == 0)
                    ..._progress(context)
                  else if (section == 1)
                    ..._coaching(context)
                  else if (section == 2)
                    ..._activities(context)
                  else ...[
                    if (_origin != _GuideOrigin.browse && selected != null)
                      _journeyContext(context, selected.name),
                    ParentMathsHelpView(
                      key: ValueKey('help:${controller.learnerId}:$_helpId'),
                      initialId: _helpId,
                      onSelected: (id) => setState(() {
                        _helpId = id;
                        _origin = _GuideOrigin.browse;
                      }),
                    ),
                  ],
                  if (section != 0) ...[
                    const SizedBox(height: 20),
                    _returnButton(selected?.name,
                        key: const Key('parentJourneyReturn')),
                  ],
                ],
              )),
            ),
          );
        },
      );

  Widget _returnButton(String? name, {required Key key}) => Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          key: key,
          onPressed: _returnToOverview,
          icon: const Icon(Icons.arrow_back),
          label: Text(name == null
              ? 'Back to My Child’s Progress'
              : 'Back to $name’s progress'),
        ),
      );

  Widget _journeyContext(BuildContext context, String name) => Padding(
        key: _journeyKey,
        padding: const EdgeInsets.only(bottom: 16),
        child: _card(context, [
          Semantics(
              header: true,
              child: Text(
                  _origin == _GuideOrigin.recommendation
                      ? 'Guide opened from $name’s recorded practice'
                      : 'Optional refresher from $name’s recorded lesson topics',
                  key: const Key('parentJourneyContext'),
                  style: Theme.of(context).textTheme.titleMedium)),
          Text(_origin == _GuideOrigin.recommendation
              ? 'This guide matches the topic and key stage of a recorded '
                  'practice session. It is not a diagnosis, and reading it '
                  'records nothing for $name.'
              : 'Browsing a refresher does not mean $name needs help, and '
                  'reading it records nothing for $name.'),
          const Text('Suggested route: Understand This Topic → Worked Example '
              '→ Questions to Ask → Try It Together.'),
          _returnButton(name, key: const Key('parentJourneyReturnTop')),
        ]),
      );

  List<Widget> _progress(BuildContext context) {
    if (controller.learnerId == null) {
      return [
        const Text(
            'Choose a learner to see only their recorded lesson practice. '
            'No profile is selected automatically.')
      ];
    }
    if (controller.loading) {
      return [
        const LinearProgressIndicator(),
        const Text('Loading this learner’s records…')
      ];
    }
    if (controller.failed) {
      return [
        const Text('Records unavailable. No other learner’s data is shown.'),
        TextButton(
            onPressed: () => controller.select(controller.learnerId),
            child: const Text('Retry'))
      ];
    }
    final data = controller.snapshot;
    if (data == null) return [const Text('No records available.')];
    return [
      ParentSupportView(
        key: ValueKey('support:${controller.learnerId}'),
        learnerId: controller.learnerId!,
        recommendation: data.support,
        onOpenGuide: (id) => _openGuide(id, _GuideOrigin.recommendation),
      ),
      const SizedBox(height: 16),
      Semantics(
          header: true,
          child: Text('Recorded learner progress (read-only)',
              key: const Key('parentRecordedProgressHeading'),
              style: Theme.of(context).textTheme.titleMedium)),
      const Text('These are the learner’s own practice records. Parent '
          'Intelligence reads them and never changes them.'),
      const SizedBox(height: 8),
      if (data.completedSessions == 0 && data.answered == 0)
        const Text(
            'No usable lesson practice records yet. Choose a suitable reviewed activity '
            'together, or return after a practice session.'),
      _card(context, [
        Text('Completed practice sessions: ${data.completedSessions}'),
        Text('Questions attempted (recorded answers): ${data.answered}'),
        Text('Correct recorded answers: ${data.correct}'),
        const Text('Counts cover profile-scoped lesson records only. '
            'Older device-wide history is excluded; recorded answers may be partial.'),
      ]),
      const SizedBox(height: 16),
      _card(context, [
        Text('Recently practised topics',
            style: Theme.of(context).textTheme.titleMedium),
        Text(data.topics.isEmpty
            ? 'No recognised topic recorded.'
            : data.topics.join(', ')),
        if (data.unfinished case final checkpoint?)
          Text('Unfinished practice checkpoint: ${checkpoint.currentStep} of '
              '${checkpoint.totalSteps} steps recorded.')
        else
          const Text('No usable unfinished practice checkpoint recorded.'),
      ]),
      if (data.incompleteRecords)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child:
              Text('Some records are unavailable, conflicting or unsupported. '
                  'They were not counted or changed.'),
        ),
      const SizedBox(height: 16),
      _card(context, [
        Text('Recorded activity over time (UTC)',
            style: Theme.of(context).textTheme.titleMedium),
        if (data.days.length < 2)
          const Text(
              'More dated answer records are needed to show activity over time.'),
        if (data.days.length >= 2)
          for (final day in data.days.keys.toList()..sort())
            Text('$day: ${data.days[day]![0]} recorded answers; '
                '${data.days[day]![1]} correct.'),
        const Text(
            'These are observations, not a mastery score, curriculum coverage '
            'or a diagnosis. Different questions and assistance are not comparable attainment measures.'),
      ]),
      for (final guide in parentMathsHelp.where(
          // MI-PARENT-08: browse-only guides never get a record-derived link.
          (g) =>
              parentGuideMappingFor(g.id) != null &&
              (data.topicStages[g.topicId]?.contains(g.stageId) ?? false)))
        OutlinedButton(
          key: ValueKey('parentHelpLink:${guide.topicId}'),
          onPressed: () => _openGuide(guide.id, _GuideOrigin.refresher),
          child: Text('Optional refresher: ${guide.title} '
              '(${parentStageLabel(guide.stageId)})'),
        ),
      const Text(
          'A topic link reflects a scoped, current-version lesson record only. '
          'It does not establish mastery, a weakness or the need for this refresher.'),
      TextButton.icon(
          onPressed: () => controller.select(controller.learnerId),
          icon: const Icon(Icons.refresh),
          label: const Text('Refresh selected learner')),
    ];
  }

  List<Widget> _coaching(BuildContext context) => [
        const Text(
            'Original coaching drafts. Optional prompts, not a judgement about your child.'),
        for (final card in parentGuidance)
          Card(
              child: ExpansionTile(
            title: Text(card.title),
            subtitle: const Text('Draft · Educator review pending'),
            childrenPadding: const EdgeInsets.all(16),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(card.prompt),
              const SizedBox(height: 12),
              Text(card.boundary)
            ],
          )),
      ];

  List<Widget> _activities(BuildContext context) => [
        const Text(
            'Original family activity candidates. Optional: pause, skip or stop whenever you choose.'),
        for (final activity in parentHomeActivities)
          Card(
              child: ExpansionTile(
            title: Text(activity.title),
            subtitle: const Text('Draft · Educator review pending'),
            childrenPadding: const EdgeInsets.all(16),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Concept: ${activity.concept}'),
              const Text('Proposed audience: upper KS2 transition / KS3. '
                  'Stage suitability pending review; no objective binding.'),
              Text('Materials: ${activity.materials}'),
              const SizedBox(height: 12),
              for (var i = 0; i < activity.steps.length; i++)
                Text('${i + 1}. ${activity.steps[i]}'),
              const SizedBox(height: 12),
              Text('Conversation: ${activity.prompt}'),
              Text('Mathematics checks for review: ${activity.verification}'),
              const Text(
                  'Not educator-approved. Completing this activity writes no learner progress.'),
            ],
          )),
      ];
}

enum _GuideOrigin { browse, recommendation, refresher }

Widget _card(BuildContext context, List<Widget> children) => Card(
      child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final child in children)
                Padding(padding: const EdgeInsets.only(bottom: 8), child: child)
            ],
          )),
    );
