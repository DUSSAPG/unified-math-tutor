import 'package:flutter/material.dart';

import '../../core/config/build_flags.dart';
import '../../services/local_preferences_service.dart';
import '../../services/onboarding_profile_service.dart';
import 'parent_maths_help.dart';
import 'parent_maths_help_catalog.dart';
import 'parent_progress.dart' show parentTopicLabel;
import 'parent_support.dart';

/// Uses only the immutable projection, never raw answers or restoration data.
class ParentSupportView extends StatelessWidget {
  const ParentSupportView(
      {super.key,
      required this.learnerId,
      required this.recommendation,
      required this.onOpenGuide});
  final String learnerId;
  final ParentSupportRecommendation? recommendation;
  final ValueChanged<String> onOpenGuide;

  @override
  Widget build(BuildContext context) {
    final access = LocalPreferencesService.instance;
    final role = OnboardingProfileService.instance.userType.value;
    if (!BuildFlags.parentIntelligencePilot ||
        !access.parentAccessGranted ||
        !access.parentToolsEnabled.value ||
        !['parent', 'teacher'].contains(role)) {
      return const SizedBox.shrink();
    }
    final supplied = recommendation;
    final data = supplied != null &&
            supplied.learnerId == learnerId &&
            isParentSupportSyntheticProfile(learnerId)
        ? supplied
        : ParentSupportRecommendation.unavailable(learnerId);
    final guides = parentMathsHelp.where((g) => g.id == data.guideId);
    final guide = guides.length == 1 ? guides.single : null;
    Widget heading(String text) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 8),
        child: Semantics(
            header: true,
            child: Text(text, style: Theme.of(context).textTheme.titleMedium)));
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              heading('What Your Child Is Learning'),
              Text(
                  guide == null
                      ? 'No personalised guide selected.'
                      : '${guide.title} · ${parentStageLabel(data.stageId!)}',
                  key: const Key('parentSupportTopic')),
              if (guide == null && data.topicId != null && data.stageId != null)
                Text(
                    'Recorded topic: ${parentTopicLabel(data.topicId)} · '
                    '${parentStageLabel(data.stageId!)}',
                    key: const Key('parentSupportRecordedTopic')),
              Text('Evidence state: ${data.state.name}',
                  key: const Key('parentSupportState')),
              Text(parentEvidenceStateMeaning(data.state),
                  key: const Key('parentSupportStateMeaning')),
              if (data.evidenceAtUtc != null)
                Text(
                    'Recorded: ${data.evidenceAtUtc!.toIso8601String()} (UTC)'),
              heading('Why This Topic Is Shown'),
              Text(data.explanation),
              const Text(
                  'A practice record is an observation. It does not establish '
                  'ability, mastery, a diagnosis or exam readiness.'),
              if (guide != null) ...[
                heading('How You Can Help Today'),
                Text(guide.howToExplain.first),
                OutlinedButton(
                    key: const Key('parentSupportOpenGuide'),
                    onPressed: () => onOpenGuide(guide.id),
                    child: const Text('Open Parent Maths Guide')),
                heading('Suggested Coaching Question'),
                Text(guide.coaching.first),
                ExpansionTile(
                    key: const Key('parentSupportActivity'),
                    title: const Text('Optional Home Maths Activity'),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          'Materials: ${(guide.activity['materials'] as List).join(', ')}'),
                      for (final step in guide.activity['steps'] as List)
                        Text('$step'),
                      Text('${guide.activity['prompt']}'),
                      Text('${guide.activity['boundary']}'),
                    ]),
                const Text(
                    'Original development-only draft. Educator and stage review '
                    'pending. Worked-example checks do not approve teaching quality.'),
                if (guide.requiresMathematicalReview)
                  const Text(
                      'Geometry: arithmetic checked only; broader mathematical review pending.'),
              ] else
                const Text(
                    'You can browse Maths Help manually. Browsing is not a '
                    'personalised recommendation.'),
              const Text(
                  'Synthetic developer evidence only. A local role or PIN '
                  'does not establish verified parental ownership.'),
            ])));
  }
}

/// MI-PARENT-07: plain-language meaning of each evidence state. Describes the
/// records only; never a judgement of the learner.
String parentEvidenceStateMeaning(ParentEvidenceState state) => switch (state) {
      ParentEvidenceState.active =>
        'An unfinished practice session on this topic is saved. '
            'Parent Intelligence does not open or change it.',
      ParentEvidenceState.completed =>
        'A completed lesson practice session on this topic is recorded.',
      ParentEvidenceState.stale =>
        'The most recent usable record is older than 30 days, so no topic is '
            'suggested now.',
      ParentEvidenceState.ambiguous =>
        'Records conflict or are equally recent, so no single topic can be chosen.',
      ParentEvidenceState.unavailable =>
        'Records for this profile cannot be used for personalised support. '
            'Nothing was counted or changed.',
      ParentEvidenceState.missing => 'No usable practice is recorded yet.',
      ParentEvidenceState.unsupported =>
        'The recorded topic and key stage do not have a matching parent guide '
            'yet. No other guide is substituted.',
    };
