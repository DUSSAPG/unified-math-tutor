import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';

import '../../app/safe_navigation.dart';
import '../../shared/responsive/app_breakpoints.dart';
import '../../models/visual_maths_tool.dart';
import '../../shared/theme/app_spacing.dart';
import '../../shared/theme/app_theme.dart';
import '../../widgets/shared/route_link_card.dart';
import '../../widgets/shared/section_label.dart';

/// Lists the available Visual Maths tools. The registry owns each tool's
/// Interactive/Preview status and route identity.
class VisualMathsHubScreen extends StatelessWidget {
  const VisualMathsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: Icon(Icons.arrow_back, color: colors.primaryText),
          onPressed: () => popOrGo(context, '/math-studio'),
        ),
        title: Text(
          l10n.mathStudioVisualMathsTitle,
          style:
              TextStyle(color: colors.primaryText, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxWidth: AppResponsive.contentMaxWidth(context)),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                for (final meta in VisualMathsToolMeta.registry.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _ToolCard(meta: meta),
                  ),
                const SizedBox(height: AppSpacing.md),
                SectionLabel(text: l10n.mathStudioFeaturedFormatsSectionLabel),
                const SizedBox(height: AppSpacing.sm),
                RouteLinkCard(
                  icon: LucideIcons.zap,
                  iconColor: const Color(0xFF34C759),
                  title: l10n.mathStudioRecallCardsTitle,
                  subtitle: l10n.mathStudioRecallCardsSubtitle,
                  onTap: () => context.push('/math-studio/recall-cards'),
                ),
                const SizedBox(height: AppSpacing.sm),
                RouteLinkCard(
                  icon: LucideIcons.flaskConical,
                  iconColor: const Color(0xFF00BCD4),
                  title: l10n.mathStudioInteractiveLabsTitle,
                  subtitle: l10n.mathStudioInteractiveLabsSubtitle,
                  onTap: () => context.push('/math-studio/interactive-labs'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  final VisualMathsToolMeta meta;
  const _ToolCard({required this.meta});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, subtitle) = switch (meta.id) {
      VisualMathsToolId.numberSenseLab ||
      VisualMathsToolId.numberLine ||
      VisualMathsToolId.fractionBars =>
        (
          l10n.numberSenseLabTitle,
          l10n.numberSenseLabDescription,
        ),
      VisualMathsToolId.abacus => (
          l10n.visualMathsAbacusTitle,
          l10n.visualMathsAbacusSubtitle
        ),
      VisualMathsToolId.placeValueExplorer => (
          l10n.visualMathsPlaceValueTitle,
          l10n.visualMathsPlaceValueSubtitle,
        ),
    };
    final badge = meta.hasInteractiveImplementation
        ? l10n.visualMathsInteractiveBadge
        : l10n.visualMathsPreviewBadge;
    final badgeColor = meta.hasInteractiveImplementation
        ? const Color(0xFF34C759)
        : const Color(0xFFFF9500);

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: Icon(meta.icon, color: const Color(0xFF7C5FFF), size: 28),
        title: Row(
          children: [
            Expanded(
              child: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                  color: badgeColor, borderRadius: BorderRadius.circular(20)),
              child: Text(
                badge,
                style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
          ],
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () =>
            context.push('/math-studio/visual-maths/${meta.routeSuffix}'),
      ),
    );
  }
}
