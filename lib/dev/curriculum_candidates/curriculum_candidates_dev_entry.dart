// MI-CURR-04: developer-only entry to the curriculum candidate viewer.
//
// Renders a card only when BuildFlags.curriculumCandidateViewer is true (a
// debug or profile build made with --dart-define=MI_CURR_CANDIDATE_VIEWER=true).
// In every other build it renders nothing and AOT tree-shakes the card. It
// gates only itself, so the screen that places it keeps no build-flag logic.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/build_flags.dart';
import '../../widgets/shared/route_link_card.dart';
import 'curriculum_candidates_screen.dart';

class CurriculumCandidatesDevEntry extends StatelessWidget {
  const CurriculumCandidatesDevEntry({super.key});

  @override
  Widget build(BuildContext context) {
    if (!BuildFlags.curriculumCandidateViewer) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: RouteLinkCard(
        key: const Key('curriculumCandidatesDevEntryCard'),
        icon: Icons.fact_check_outlined,
        iconColor: const Color(0xFF8E8E93),
        title: 'Developer preview: curriculum candidates',
        subtitle: 'MI-CURR-03 package. Educator review pending. '
            'Not learner content.',
        onTap: () => context.push(curriculumCandidatesLocation),
      ),
    );
  }
}
