// Developer-only entry to the Flight Path Lab 3D prototype (MI-INT-02C).
//
// Renders a card only in a debug or profile build made with
// --dart-define=FLIGHT_PATH_3D_PROTOTYPE=true (BuildFlags.flightPath3dDevEntry).
// In every other build it renders nothing, and AOT tree-shakes the card. It
// gates only itself: the hub that places it keeps no build-flag logic, so no
// learner entry can be hidden by configuration. English only, like the
// prototype.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/config/build_flags.dart';
import '../../widgets/shared/route_link_card.dart';
import 'flight_path_lab_3d_screen.dart';

class FlightPath3dDevEntry extends StatelessWidget {
  const FlightPath3dDevEntry({super.key});

  @override
  Widget build(BuildContext context) {
    if (!BuildFlags.flightPath3dDevEntry) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: RouteLinkCard(
        key: const Key('flightPath3dDevEntryCard'),
        icon: LucideIcons.plane,
        iconColor: const Color(0xFF8E8E93),
        title: 'Developer preview: Flight Path Lab 3D',
        subtitle: 'Prototype for device testing only. Not learner content.',
        onTap: () => context.push(flightPathLab3dLocation),
      ),
    );
  }
}
