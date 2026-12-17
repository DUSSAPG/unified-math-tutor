// MI-CURR-04: developer-only viewer for the MI-CURR-03 curriculum candidate
// package. Registered only when BuildFlags.curriculumCandidateViewer is true
// (explicit opt-in define, never release). English only, like the other
// developer previews.
//
// It shows what the package records and nothing more: mathematical
// verification is shown separately from the (pending) educator review,
// objective-linked practice is kept apart from worked examples that have no
// curriculum binding, and answers stay hidden until revealed. It reads no
// learner profile, writes no progress and uses no tutor or 3D-lab code.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../shared/theme/app_theme.dart';
import 'candidate_contract.dart';
import 'candidate_lesson_bank.dart';
import 'candidate_package.dart';
import 'candidate_package_source.dart';

const String curriculumCandidatesLocation = '/dev/curriculum-candidates';

Future<CandidatePackage> loadCandidatePackageFromDefine() async {
  final bytes = await readCandidateArchive();
  return compute(_load, bytes);
}

CandidatePackage _load(Uint8List bytes) => loadCandidatePackage(bytes);

const Map<String, String> _topicNames = {
  'algebra.linear_equation': 'Linear equations',
  'combinatorics.subsets': 'Subsets and counting',
};

String topicName(String topic) => _topicNames[topic] ?? topic;

enum _Section { summary, linked, worked }

class CurriculumCandidatesScreen extends StatefulWidget {
  const CurriculumCandidatesScreen({super.key, this.loader});

  /// Injected by tests; defaults to the build-time package path.
  final Future<CandidatePackage> Function()? loader;

  @override
  State<CurriculumCandidatesScreen> createState() =>
      _CurriculumCandidatesScreenState();
}

class _CurriculumCandidatesScreenState
    extends State<CurriculumCandidatesScreen> {
  late final Future<CandidatePackage> _future =
      Future(widget.loader ?? loadCandidatePackageFromDefine);
  _Section _section = _Section.summary;

  Future<void> _open(List<CandidateItem> items, int index) async {
    final closeViewer = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CandidateItemScreen(items: items, initialIndex: index),
      ),
    );
    if (closeViewer == true && mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CandidatePackage>(
      future: _future,
      builder: (context, snap) {
        final pkg = snap.data;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Curriculum candidates'),
            actions: [
              if (pkg != null)
                IconButton(
                  key: const Key('curriculumCandidatesNotice'),
                  tooltip: 'Package notice',
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => _showNotice(context, pkg),
                ),
            ],
          ),
          body: SafeArea(
            child: switch (snap.connectionState) {
              ConnectionState.done when pkg != null => _loaded(context, pkg),
              ConnectionState.done => _Refused(error: snap.error),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        );
      },
    );
  }

  void _showNotice(BuildContext context, CandidatePackage pkg) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Development only'),
        content: SingleChildScrollView(child: Text(pkg.developmentNotice)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _loaded(BuildContext context, CandidatePackage pkg) {
    final bank = pkg.bank;
    final linked = bank.practice;
    final worked = bank.workedExamples;
    final items = switch (_section) {
      _Section.linked => linked,
      _Section.worked => worked,
      _Section.summary => const <CandidateItem>[],
    };
    return ListView(
      key: const Key('curriculumCandidatesList'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        _StatusBanner(pkg: pkg),
        const SizedBox(height: 16),
        _SectionChoice(
          key: const Key('curriculumCandidatesSectionSummary'),
          selected: _section == _Section.summary,
          title: 'Coverage and topics',
          subtitle: 'Curriculum binding coverage, topics and levels.',
          onTap: () => setState(() => _section = _Section.summary),
        ),
        const SizedBox(height: 8),
        _SectionChoice(
          key: const Key('curriculumCandidatesSectionLinked'),
          selected: _section == _Section.linked,
          title: 'Objective-linked practice (${linked.length})',
          subtitle: 'Practice questions with a proposed curriculum objective.',
          onTap: () => setState(() => _section = _Section.linked),
        ),
        const SizedBox(height: 8),
        _SectionChoice(
          key: const Key('curriculumCandidatesSectionWorked'),
          selected: _section == _Section.worked,
          title: 'Worked examples awaiting curriculum mapping (${worked.length})',
          subtitle: 'No objective, stage or level is recorded for these.',
          onTap: () => setState(() => _section = _Section.worked),
        ),
        const SizedBox(height: 16),
        if (_section == _Section.summary) ...[
          _CoverageCard(pkg: pkg),
          const SizedBox(height: 12),
          _TopicsCard(bank: bank),
        ] else
          ..._groupedTiles(items),
      ],
    );
  }

  List<Widget> _groupedTiles(List<CandidateItem> items) {
    final out = <Widget>[];
    String? group;
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final b = item.binding;
      final g = b == null
          ? '${topicName(item.topic)} · no curriculum binding'
          : '${b.objectiveId} · ${b.level}';
      if (g != group) {
        group = g;
        out.add(Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: Semantics(header: true, child: _Heading(g)),
        ));
      }
      out.add(Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _ItemTile(
          key: ValueKey('candidate-tile-${item.id}'),
          item: item,
          position: i + 1,
          onTap: () => _open(items, i),
        ),
      ));
    }
    return out;
  }
}

class _Refused extends StatelessWidget {
  const _Refused({required this.error});
  final Object? error;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final e = error;
    final (title, body) = switch (e) {
      CandidateContractError() => (
          'Package refused',
          'Check failed: ${e.code}\nWhere: ${e.path}'
              '${e.detail.isEmpty ? '' : '\nDetail: ${e.detail}'}'
        ),
      CandidatePackageUnavailable() => ('No candidate package', e.message),
      _ => ('Package could not be read', '$e'),
    };
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Card(
          key: const Key('curriculumCandidatesRefused'),
          tint: colors.error,
          children: [
            _Heading(title),
            const SizedBox(height: 8),
            _Body(body),
            const SizedBox(height: 8),
            const _Body('Nothing from the package is shown unless every check '
                'passes.'),
          ],
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.pkg});
  final CandidatePackage pkg;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final n = pkg.bank.allItems.length;
    final sha = pkg.archiveSha256;
    return _Card(
      key: const Key('curriculumCandidatesStatus'),
      tint: colors.warning,
      children: [
        const _Heading('Development candidates only'),
        const SizedBox(height: 8),
        _Body('Mathematically verified: $n of $n (bounded host verification, '
            '${pkg.intermediateClaimsVerified} intermediate claims).'),
        _Body('Educator review: pending for all $n. Mathematical verification '
            'is not educator approval.'),
        _Body('Learner distribution: not approved. Educational acceptance: '
            '${pkg.educationalAcceptance}. Public release: ${pkg.publicRelease}.'),
        const SizedBox(height: 6),
        _Caption('$candidatePackageId · archive SHA-256 '
            '${sha.substring(0, 8)}…${sha.substring(sha.length - 4)} (pinned)'),
      ],
    );
  }
}

class _CoverageCard extends StatelessWidget {
  const _CoverageCard({required this.pkg});
  final CandidatePackage pkg;

  @override
  Widget build(BuildContext context) {
    final bank = pkg.bank;
    final total = bank.allItems.length;
    final linked = bank.practice.length;
    final worked = bank.workedExamples.length;
    return _Card(
      key: const Key('curriculumCandidatesCoverage'),
      children: [
        const _Heading('Curriculum binding'),
        const SizedBox(height: 8),
        _Body('$linked of $total items carry a proposed curriculum objective '
            '(practice questions only):'),
        for (final e in bank.practiceByObjective.entries)
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 4),
            child: _Body('• ${e.key} — '
                '${candidateObjectiveAllowlist[e.key]!.$2}: ${e.value}'),
          ),
        const SizedBox(height: 6),
        _Body('$worked of $total items (worked examples) have no objective or '
            'stage binding in v1. None is inferred.'),
        const _Body('Every objective link is a proposed partial context. No '
            'formal or complete curriculum coverage is claimed.'),
        _Body('${pkg.duplicates.repeatedRecords} items are parameter variants '
            'of another item (${pkg.duplicates.groups.length} groups).'),
      ],
    );
  }
}

class _TopicsCard extends StatelessWidget {
  const _TopicsCard({required this.bank});
  final CandidateLessonBank bank;

  @override
  Widget build(BuildContext context) {
    return _Card(
      key: const Key('curriculumCandidatesTopics'),
      children: [
        const _Heading('Topics'),
        for (final lesson in bank.lessons) ...[
          const SizedBox(height: 10),
          _Subheading('${topicName(lesson.topic)} (${lesson.topic})'),
          const SizedBox(height: 4),
          _Body('Levels: ${{
            for (final q in bank.practice)
              if (q.topic == lesson.topic) q.binding!.level
          }.join('; ')}'),
          _Body('Practice: '
              '${bank.practice.where((q) => q.topic == lesson.topic).length} · '
              'worked examples: ${lesson.workedExamples.length} · '
              'educator review: pending'),
          const SizedBox(height: 4),
          _Caption(lesson.shortLesson),
        ],
      ],
    );
  }
}

class _SectionChoice extends StatelessWidget {
  const _SectionChoice({
    super.key,
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? colors.primaryAction.withValues(alpha: 0.12)
            : colors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? colors.primaryAction : colors.divider,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? colors.primaryAction : colors.tertiaryText,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Subheading(title),
                      _Caption(subtitle),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    super.key,
    required this.item,
    required this.position,
    required this.onTap,
  });

  final CandidateItem item;
  final int position;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.cardSurface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.problem,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.primaryText,
                  fontSize: 15,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 8),
              _StatusChips(item: item, position: position),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChips extends StatelessWidget {
  const _StatusChips({required this.item, this.position});
  final CandidateItem item;
  final int? position;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final b = item.binding;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        if (position != null) _Chip('#$position', colors.tertiaryText),
        _Chip('Difficulty ${item.difficulty}', colors.tertiaryText),
        _Chip(b == null ? 'No curriculum binding' : b.objectiveId,
            b == null ? colors.warning : colors.accent),
        _Chip('Maths verified', colors.success),
        _Chip('Educator review pending', colors.warning),
      ],
    );
  }
}

/// One candidate, with staged disclosure of the answer and explanation.
class CandidateItemScreen extends StatefulWidget {
  const CandidateItemScreen({
    super.key,
    required this.items,
    required this.initialIndex,
  });

  final List<CandidateItem> items;
  final int initialIndex;

  @override
  State<CandidateItemScreen> createState() => _CandidateItemScreenState();
}

class _CandidateItemScreenState extends State<CandidateItemScreen> {
  late int _index = widget.initialIndex;
  bool _revealed = false;

  void _go(int delta) => setState(() {
        _index += delta;
        _revealed = false;
      });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final item = widget.items[_index];
    final kind = item.kind == CandidateItemKind.practice
        ? 'Practice'
        : 'Worked example';
    final b = item.binding;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.of(context).pop(false)),
        title: Text('$kind ${_index + 1} of ${widget.items.length}'),
        actions: [
          IconButton(
            key: const Key('candidateItemClose'),
            tooltip: 'Close viewer',
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          key: ValueKey('candidate-detail-$_index'),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _StatusChips(item: item),
            const SizedBox(height: 12),
            _Card(children: [
              _Caption('${topicName(item.topic)} · $kind'),
              const SizedBox(height: 6),
              Text(
                item.problem,
                key: const Key('candidateItemProblem'),
                style: TextStyle(
                  color: colors.primaryText,
                  fontSize: 17,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ]),
            const SizedBox(height: 12),
            _Card(
              key: const Key('candidateItemCurriculum'),
              tint: b == null ? colors.warning : null,
              children: [
                const _Heading('Curriculum reference'),
                const SizedBox(height: 6),
                if (b != null) ...[
                  _Body('Objective: ${b.objectiveId}'),
                  _Body('Level: ${b.level}'),
                  const _Body('Relation: proposed partial context. Formal '
                      'curriculum coverage: no.'),
                ] else
                  const _Body('Awaiting curriculum mapping. This worked example '
                      'has no objective, stage or level in v1, and none is '
                      'inferred.'),
                const SizedBox(height: 4),
                _Caption('Stated aim (item text, not a curriculum binding): '
                    '${item.statedLearningAim}'),
              ],
            ),
            const SizedBox(height: 12),
            _Card(
              key: const Key('candidateItemReview'),
              children: [
                const _Heading('Review status'),
                const SizedBox(height: 6),
                _Body('Mathematical verification: verified (bounded; '
                    '${item.intermediateClaims} intermediate claims).'),
                const _Body('Educator review: pending.'),
                const _Body('Verification is not educator approval. Not '
                    'approved for learners.'),
              ],
            ),
            const SizedBox(height: 12),
            _Card(children: [
              const _Heading('Hints'),
              for (var i = 0; i < item.hints.length; i++)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: _Body('${i + 1}. ${item.hints[i]}'),
                ),
            ]),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                key: const Key('candidateItemReveal'),
                onPressed: () => setState(() => _revealed = !_revealed),
                child: Text(_revealed
                    ? 'Hide answer and explanation'
                    : 'Show answer and explanation'),
              ),
            ),
            if (_revealed) ...[
              const SizedBox(height: 12),
              _Card(
                key: const Key('candidateItemAnswer'),
                tint: colors.success,
                children: [
                  const _Heading('Correct answer'),
                  for (final p in item.answer.parts)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: _Body(p.key == 'x'
                          ? 'x = ${p.value}'
                          : '${p.label}: ${p.value}'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _Card(
                key: const Key('candidateItemExplanation'),
                children: [
                  const _Heading('Explanation'),
                  for (final s in item.steps)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _Body('Step ${s.number}. ${s.reason}'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _Card(children: [
                _Heading(item.misconception.label),
                const SizedBox(height: 6),
                _Body(item.misconception.claim),
                const SizedBox(height: 4),
                _Body(item.misconception.correction),
              ]),
            ],
            const SizedBox(height: 12),
            SelectableText(
              item.id,
              style: TextStyle(color: colors.tertiaryText, fontSize: 12),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('candidateItemPrevious'),
                  onPressed: _index > 0 ? () => _go(-1) : null,
                  child: const Text('Previous', textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const Key('candidateItemNext'),
                  onPressed:
                      _index < widget.items.length - 1 ? () => _go(1) : null,
                  child: const Text('Next', textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Small presentational pieces ─────────────────────────────────────────────

class _Card extends StatelessWidget {
  const _Card({super.key, required this.children, this.tint});
  final List<Widget> children;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tint == null
            ? colors.cardSurface
            : Color.alphaBlend(tint!.withValues(alpha: 0.10), colors.cardSurface),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tint ?? colors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          color: context.appColors.primaryText,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      );
}

class _Subheading extends StatelessWidget {
  const _Subheading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          color: context.appColors.primaryText,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      );
}

class _Body extends StatelessWidget {
  const _Body(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          text,
          style: TextStyle(
            color: context.appColors.primaryText,
            fontSize: 14,
            height: 1.4,
          ),
        ),
      );
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          color: context.appColors.secondaryText,
          fontSize: 13,
          height: 1.35,
        ),
      );
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, this.color);
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: context.appColors.primaryText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}
