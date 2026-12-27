import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../l10n/app_localizations.dart';

/// Keeps the route but refuses preset-response and paid-credit interaction.
class TutorScreen extends StatelessWidget {
  const TutorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(LucideIcons.bot),
            const SizedBox(height: 16),
            Text(l10n.availabilityTutorTitle,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Text(l10n.availabilityTutorBody),
          ],
        ),
      ),
    );
  }
}
