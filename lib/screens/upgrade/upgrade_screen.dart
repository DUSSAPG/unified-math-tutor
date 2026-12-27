import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/safe_navigation.dart';
import '../../l10n/app_localizations.dart';

/// Availability information, not an offer to buy missing features.
class UpgradeScreen extends StatelessWidget {
  const UpgradeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.availabilityUpgradeTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => popOrGo(context, '/home'),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l10n.availabilityUpgradeBody),
            const SizedBox(height: 16),
            Text(l10n.availabilitySharedPoolNotice),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => context.go('/packs'),
              child: Text(l10n.upgradeViewPacks),
            ),
          ],
        ),
      ),
    );
  }
}
