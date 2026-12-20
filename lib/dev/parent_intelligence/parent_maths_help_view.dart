import 'package:flutter/material.dart';
import '../../core/config/build_flags.dart';
import '../../services/local_preferences_service.dart';
import '../../services/onboarding_profile_service.dart';
import 'parent_maths_help.dart';
import 'parent_maths_help_catalog.dart';

/// A fourth area in the existing gated workspace, not another dashboard.
class ParentMathsHelpView extends StatefulWidget {
  const ParentMathsHelpView({super.key, this.initialId, this.onSelected});
  final String? initialId;
  final ValueChanged<String>? onSelected;
  @override
  State<ParentMathsHelpView> createState() => _ParentMathsHelpViewState();
}

class _ParentMathsHelpViewState extends State<ParentMathsHelpView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  ParentMathsHelp? _selected;
  @override
  void initState() {
    super.initState();
    for (final guide in parentMathsHelp) {
      if (guide.id == widget.initialId) _selected = guide;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final role = OnboardingProfileService.instance.userType.value;
    if (!BuildFlags.parentIntelligencePilot ||
        !LocalPreferencesService.instance.parentAccessGranted ||
        !LocalPreferencesService.instance.parentToolsEnabled.value ||
        (role != 'parent' && role != 'teacher')) {
      return const SizedBox.shrink();
    }
    final guide = _selected;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Maths Help', style: Theme.of(context).textTheme.headlineSmall),
      const Text(
          'Choose a topic to refresh together. Browsing a guide does not say your child needs help. English draft · Educator review pending.'),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        key: ValueKey('parentHelpTopic:${guide?.id}'),
        initialValue: guide?.id,
        isExpanded: true,
        itemHeight: null,
        isDense: false,
        decoration: const InputDecoration(labelText: 'Choose a maths topic'),
        hint: const Text('Select a topic'),
        items: [
          for (final g in parentMathsHelp)
            DropdownMenuItem(value: g.id, child: Text(g.title))
        ],
        onChanged: (id) {
          if (id == null) {
            return;
          }
          setState(
              () => _selected = parentMathsHelp.firstWhere((g) => g.id == id));
          widget.onSelected?.call(id);
        },
      ),
      if (guide != null) ...[
        const SizedBox(height: 16),
        Semantics(
            header: true,
            child: Text(guide.title,
                key: const Key('parentHelpTitle'),
                style: Theme.of(context).textTheme.titleLarge)),
        Text(
            'Proposed refresher audience: ${parentStageLabel(guide.stageId)}. Stage suitability pending review; no curriculum objective has been assigned.'),
        Text(guide.requiresMathematicalReview
            ? 'Independent arithmetic checks passed. This geometry candidate still requires mathematical review.'
            : 'Exact worked-example checks passed. Teaching, activities and explanations still need educator review.'),
        Text('Prerequisites: ${guide.prerequisites.join('; ')}.'),
        _section('Understand This Topic', [guide.explanation], expanded: true),
        _section('Worked Example', [
          guide.example.problem,
          for (var i = 0; i < guide.example.steps.length; i++)
            '${i + 1}. ${guide.example.steps[i]}',
          'Answer: ${guide.example.answer}',
          'Check method: ${_methodLabel(guide.example.method)}. These checks apply to this example, not the whole topic.',
        ]),
        _section('How to Explain It', [
          for (var i = 0; i < guide.howToExplain.length; i++)
            '${i + 1}. ${guide.howToExplain[i]}'
        ]),
        _section('Questions to Ask', guide.coaching),
        _section('Common Mistakes', [
          'These are possible ideas to discuss, not diagnoses of a child.',
          ...guide.misconceptions,
        ]),
        _section('Try It Together', [
          'Materials: ${(guide.activity['materials'] as List).join('; ')}.',
          for (var i = 0; i < (guide.activity['steps'] as List).length; i++)
            '${i + 1}. ${(guide.activity['steps'] as List)[i]}',
          guide.activity['prompt'] as String,
          guide.activity['boundary'] as String,
        ]),
        _section('Parent Refresher', [guide.refresher]),
        const Text(
            'Original MI-PARENT-05 draft. No private book text is included. This guide records no learner answers or completion.'),
      ],
    ]);
  }

  Widget _section(String title, List<String> lines, {bool expanded = false}) =>
      Card(
          child: ExpansionTile(
        key: ValueKey('parentHelpSection:${_selected?.id}:$title'),
        initiallyExpanded: expanded,
        title: Text(title),
        subtitle: const Text('Draft · Educator review pending'),
        childrenPadding: const EdgeInsets.all(16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in lines)
            Padding(
                padding: const EdgeInsets.only(bottom: 12), child: Text(line))
        ],
      ));
}

String _methodLabel(String id) => switch (id) {
      'existing_exact_fraction_and_equal_group_check' =>
        'Exact fractions and equal groups',
      'existing_exact_fraction_and_cross_product' =>
        'Exact fractions and proportion check',
      'existing_simplest_ratio_and_total_check' =>
        'Ratio simplification and total check',
      'existing_algebra_form_and_independent_substitution' =>
        'Exact equation solution and substitution',
      'independent_unit_grid_and_boundary_enumeration' =>
        'Independent unit-square and boundary counts',
      _ => 'Unavailable',
    };
