import 'package:flutter/material.dart';

import '../../services/session_history_service.dart';

/// Discards old FutureBuilder snapshots and callbacks immediately when identity
/// changes, including an in-flight family/PDF projection. No storage writes.
class SessionHistoryScope extends StatelessWidget {
  const SessionHistoryScope({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final history = SessionHistoryService.instance;
    return AnimatedBuilder(
      animation: history.identityChanges,
      builder: (context, _) => KeyedSubtree(
        key: ValueKey(history.identityKey),
        child: builder(context),
      ),
    );
  }
}
