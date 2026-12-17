import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unified_math_tutor/l10n/app_localizations.dart';

import '../../models/interactive_lab_id.dart';
import '../../services/discovery_card_catalog_service.dart';
import '../../services/interactive_labs_progress_service.dart';
import '../../services/recall_card_catalog_service.dart';
import '../../services/topic_catalog_service.dart';
import '../../shared/theme/app_spacing.dart';
import '../../shared/theme/app_theme.dart';

/// Connect-stage cross-links for an Interactive Lab: Recall Cards, Discovery
/// Cards and Practice topics. Mirrors [RecallCardBody]'s `_RelatedLinks`
/// widget (same chip pattern, same "record then navigate" behaviour),
/// generalised so both features share one visual language for "where does
/// this connect to" rather than inventing a second one.
///
/// Chips show learner-facing labels (O-2), never the internal ids: a Recall
/// Card's front prompt, a Discovery Card's title, a topic's catalog title, all
/// in the current locale. Until the catalogs answer (or if one fails), a chip
/// shows its id in plain words instead.
class LabRelatedLinks extends StatefulWidget {
  const LabRelatedLinks({
    super.key,
    required this.labId,
    required this.recallCardIds,
    required this.discoveryCardIds,
    required this.practiceTopicIds,
  });

  final InteractiveLabId labId;
  final List<String> recallCardIds;
  final List<String> discoveryCardIds;
  final List<String> practiceTopicIds;

  @override
  State<LabRelatedLinks> createState() => _LabRelatedLinksState();
}

class _LabRelatedLinksState extends State<LabRelatedLinks> {
  Locale? _locale;
  Future<Map<String, String>>? _labels;

  InteractiveLabId get labId => widget.labId;
  List<String> get recallCardIds => widget.recallCardIds;
  List<String> get discoveryCardIds => widget.discoveryCardIds;
  List<String> get practiceTopicIds => widget.practiceTopicIds;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (locale != _locale) {
      _locale = locale;
      _labels = _loadLabels(locale);
    }
  }

  /// Keys are `r:`/`d:`/`p:` + id, so a recall card and a topic can never
  /// collide. Each catalog fails on its own: one bad catalog only costs that
  /// group its readable labels.
  Future<Map<String, String>> _loadLabels(Locale locale) async {
    final labels = <String, String>{};
    if (recallCardIds.isNotEmpty) {
      try {
        for (final card in await RecallCardCatalogService.instance.all()) {
          if (recallCardIds.contains(card.id)) {
            labels['r:${card.id}'] = card.textFor(locale).frontPrompt;
          }
        }
      } catch (_) {}
    }
    if (discoveryCardIds.isNotEmpty) {
      try {
        for (final card in await DiscoveryCardCatalogService.instance.all()) {
          if (discoveryCardIds.contains(card.id)) {
            labels['d:${card.id}'] = card.textFor(locale).title;
          }
        }
      } catch (_) {}
    }
    for (final id in practiceTopicIds) {
      try {
        final title =
            (await TopicCatalogService.instance.byId(id, locale)).title;
        // byId echoes the id back for an unknown topic.
        if (title != id) labels['p:$id'] = title;
      } catch (_) {}
    }
    return labels;
  }

  /// `ratio-bar-model-visual` -> `Ratio bar model visual`.
  static String _plainWords(String id) {
    final words = id.replaceAll(RegExp(r'[-_]+'), ' ').trim();
    if (words.isEmpty) return id;
    return words[0].toUpperCase() + words.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, String>>(
      future: _labels,
      builder: (context, snapshot) {
        final labels = snapshot.data ?? const <String, String>{};
        return _links(context,
            (prefix, id) => labels['$prefix:$id'] ?? _plainWords(id));
      },
    );
  }

  Widget _links(
      BuildContext context, String Function(String prefix, String id) label) {
    final l10n = AppLocalizations.of(context);
    if (recallCardIds.isEmpty &&
        discoveryCardIds.isEmpty &&
        practiceTopicIds.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (recallCardIds.isNotEmpty) ...[
          _GroupLabel(text: l10n.labsRelatedRecallCardsLabel),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in recallCardIds)
                ActionChip(
                  key: Key('labRelatedRecall-$id'),
                  label: Text(label('r', id)),
                  onPressed: () {
                    InteractiveLabsProgressService.instance
                        .recordLinkedRecallUse(labId);
                    context.push('/math-studio/recall-cards/card/$id');
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (discoveryCardIds.isNotEmpty) ...[
          _GroupLabel(text: l10n.recallCardsRelatedDiscoveryLabel),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in discoveryCardIds)
                ActionChip(
                  key: Key('labRelatedDiscovery-$id'),
                  label: Text(label('d', id)),
                  onPressed: () {
                    InteractiveLabsProgressService.instance
                        .recordLinkedDiscoveryUse(labId);
                    context.push('/math-studio/discovery/$id');
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (practiceTopicIds.isNotEmpty) ...[
          _GroupLabel(text: l10n.recallCardsRelatedPracticeLabel),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in practiceTopicIds)
                ActionChip(
                  key: Key('labRelatedPractice-$id'),
                  label: Text(label('p', id)),
                  onPressed: () {
                    InteractiveLabsProgressService.instance
                        .recordLinkedPracticeUse(labId);
                    // Interactive Labs live outside the bottom-nav shell
                    // (under /math-studio); /topics is a shell-owned branch
                    // route, so this MUST use go(), never push() — see the
                    // navigator key ownership model comment in
                    // lib/app/router.dart. push() here duplicates the
                    // Topics branch's GlobalKey<NavigatorState> and crashes.
                    context.go('/topics');
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
            color: context.appColors.secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w600),
      ),
    );
  }
}
