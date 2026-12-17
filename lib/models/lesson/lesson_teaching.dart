/// Teaching-only lesson components (GCSE-C1C).
///
/// Every field here is optional in the lesson assets and additive: a lesson
/// that does not use them binds and renders exactly as before, and no
/// existing asset is changed.
///
/// * [LessonDiagram]: an accessible diagram attached to a worked example.
///   It is one of [LessonOutcomeGrid], [LessonTree] or [LessonTwoCircle].
///   The structure asset lists, for each diagram, which kind it is and
///   after which step it is shown (`diagrams: [{"kind", "afterStep"}]`).
///   The text asset has one matching `diagrams` entry each, holding every
///   label, the accessible description and any spoken forms, so a diagram
///   translates like the rest of the lesson.
/// * [LessonRecap]: the teaching-only Finish screen. The structure asset
///   opts in with `finish: {"kind": "recap"}`; the text asset gives its
///   heading, introduction and the label of the button that leads to it.
/// * [WorkedExampleSlotContract]: groups a lesson's worked examples into
///   slots and names selection profiles, without choosing one.
library;

/// Diagram kinds a worked example may carry.
const lessonDiagramKinds = {'outcome_grid', 'tree', 'two_circle'};

/// Most leaves a [LessonTree] may have. Beyond this a tree stops being a
/// readable teaching diagram, on screen or by screen reader.
const lessonTreeMaxLeaves = 24;

/// Most cells a [LessonOutcomeGrid] may have, for the same reason.
const lessonGridMaxCells = 48;

/// An accessible teaching diagram. [reading] is the complete text a screen
/// reader announces for it, in reading order: the title, the accessible
/// description, then the contents.
sealed class LessonDiagram {
  const LessonDiagram({
    required this.kind,
    required this.afterStep,
    required this.title,
    required this.description,
  });

  final String kind;

  /// The 1-based worked-example step the diagram follows.
  final int afterStep;
  final String title;

  /// The approved accessible description of this kind of diagram, followed
  /// by what this particular diagram shows.
  final String description;

  /// What a screen reader announces, in reading order.
  String get reading;

  /// Builds a diagram from its structure entry and its text, or throws a
  /// [FormatException] naming [owner].
  static LessonDiagram parse({
    required Map<String, dynamic> structure,
    required Map<String, dynamic>? text,
    required int stepCount,
    required String owner,
  }) {
    Never fail(String why) => throw FormatException('$owner: diagram $why.');
    final kind = structure['kind'];
    if (kind is! String || !lessonDiagramKinds.contains(kind)) {
      fail('has unknown kind "$kind"');
    }
    final afterStep = structure['afterStep'];
    if (afterStep is! int || afterStep < 1 || afterStep > stepCount) {
      fail('afterStep must name one of the $stepCount steps');
    }
    if (text == null) fail('has no text');
    if (text['kind'] != kind) fail('text kind "${text['kind']}" is not $kind');
    String str(Map<String, dynamic> m, String key) {
      final v = m[key];
      if (v is! String || v.trim().isEmpty) fail('is missing "$key"');
      return v;
    }

    List<String> strs(Map<String, dynamic> m, String key, {int? length}) {
      final v = m[key];
      if (v is! List ||
          v.isEmpty ||
          v.any((x) => x is! String || x.trim().isEmpty)) {
        fail('"$key" must be a non-empty list of text');
      }
      if (length != null && v.length != length) {
        fail('"$key" must have $length entries');
      }
      return List.unmodifiable(v.cast<String>());
    }

    List<String>? optionalStrs(Map<String, dynamic> m, String key, int length) =>
        m[key] == null ? null : strs(m, key, length: length);

    final title = str(text, 'title');
    final description = str(text, 'description');
    switch (kind) {
      case 'outcome_grid':
        final rows = strs(text, 'rows');
        final columns = strs(text, 'columns');
        final rawCells = text['cells'];
        if (rawCells is! List || rawCells.length != rows.length) {
          fail('"cells" must have one row per row heading');
        }
        final cells = [
          for (final (i, r) in rawCells.indexed)
            if (r is List &&
                r.length == columns.length &&
                r.every((c) => c is String && c.trim().isNotEmpty))
              List<String>.unmodifiable(r.cast<String>())
            else
              fail('row ${i + 1} of "cells" must have one cell per column'),
        ];
        List<List<String>>? cellsSpoken;
        final rawSpoken = text['cellsSpoken'];
        if (rawSpoken != null) {
          if (rawSpoken is! List || rawSpoken.length != rows.length) {
            fail('"cellsSpoken" must match "cells"');
          }
          cellsSpoken = [
            for (final r in rawSpoken)
              if (r is List &&
                  r.length == columns.length &&
                  r.every((c) => c is String && c.trim().isNotEmpty))
                List<String>.unmodifiable(r.cast<String>())
              else
                fail('"cellsSpoken" must match "cells"'),
          ];
        }
        if (rows.length * columns.length > lessonGridMaxCells) {
          fail('has more than $lessonGridMaxCells cells');
        }
        final marked = <(int, int)>{};
        final rawMarked = text['marked'] ?? const [];
        if (rawMarked is! List) fail('"marked" must be a list');
        for (final m in rawMarked) {
          if (m is! List ||
              m.length != 2 ||
              m[0] is! int ||
              m[1] is! int ||
              (m[0] as int) < 1 ||
              (m[0] as int) > rows.length ||
              (m[1] as int) < 1 ||
              (m[1] as int) > columns.length) {
            fail('"marked" cell $m is outside the grid');
          }
          if (!marked.add((m[0] as int, m[1] as int))) {
            fail('"marked" repeats $m');
          }
        }
        return LessonOutcomeGrid(
          afterStep: afterStep,
          title: title,
          description: description,
          rowHeading: str(text, 'rowHeading'),
          columnHeading: str(text, 'columnHeading'),
          rows: rows,
          rowsSpoken: optionalStrs(text, 'rowsSpoken', rows.length),
          columns: columns,
          columnsSpoken: optionalStrs(text, 'columnsSpoken', columns.length),
          cells: List.unmodifiable(cells),
          cellsSpoken:
              cellsSpoken == null ? null : List.unmodifiable(cellsSpoken),
          marked: Set.unmodifiable(marked),
          markedLabel: marked.isEmpty ? null : str(text, 'markedLabel'),
        );
      case 'tree':
        final rawLevels = text['levels'];
        if (rawLevels is! List || rawLevels.isEmpty) {
          fail('"levels" must be a non-empty list');
        }
        final levels = <LessonTreeLevel>[];
        for (final (i, l) in rawLevels.indexed) {
          if (l is! Map<String, dynamic>) fail('level ${i + 1} is malformed');
          final options = strs(l, 'options');
          levels.add(LessonTreeLevel(
            name: str(l, 'name'),
            options: options,
            optionsSpoken: optionalStrs(l, 'optionsSpoken', options.length),
          ));
        }
        final leaves =
            levels.fold<int>(1, (n, l) => n * l.options.length);
        if (leaves > lessonTreeMaxLeaves) {
          fail('has $leaves leaves, more than $lessonTreeMaxLeaves');
        }
        return LessonTree(
          afterStep: afterStep,
          title: title,
          description: description,
          levels: List.unmodifiable(levels),
          leafLabel: str(text, 'leafLabel'),
          pathJoiner: str(text, 'pathJoiner'),
        );
      default: // two_circle
        int count(String key) {
          final v = text[key];
          if (v is! int || v < 0) fail('"$key" must be a whole number ≥ 0');
          return v;
        }

        final labels = text['regionLabels'];
        if (labels is! Map<String, dynamic>) fail('needs "regionLabels"');
        return LessonTwoCircle(
          afterStep: afterStep,
          title: title,
          description: description,
          wholeLabel: str(text, 'wholeLabel'),
          firstLabel: str(text, 'firstLabel'),
          secondLabel: str(text, 'secondLabel'),
          firstOnly: count('firstOnly'),
          secondOnly: count('secondOnly'),
          both: count('both'),
          neither: count('neither'),
          neitherLabel: str(labels, 'neither'),
          firstOnlyLabel: str(labels, 'firstOnly'),
          secondOnlyLabel: str(labels, 'secondOnly'),
          bothLabel: str(labels, 'both'),
        );
    }
  }
}

/// A table of outcomes: row headings down the side, column headings along
/// the top, one outcome per cell. Read heading by heading, then row by row,
/// left to right. Marked cells (favourable outcomes) are shown with a tick
/// and a heavier border as well as colour, and are announced as marked.
final class LessonOutcomeGrid extends LessonDiagram {
  const LessonOutcomeGrid({
    required super.afterStep,
    required super.title,
    required super.description,
    required this.rowHeading,
    required this.columnHeading,
    required this.rows,
    required this.columns,
    required this.cells,
    this.rowsSpoken,
    this.columnsSpoken,
    this.cellsSpoken,
    this.marked = const {},
    this.markedLabel,
  }) : super(kind: 'outcome_grid');

  final String rowHeading;
  final String columnHeading;
  final List<String> rows;
  final List<String>? rowsSpoken;
  final List<String> columns;
  final List<String>? columnsSpoken;
  final List<List<String>> cells;
  final List<List<String>>? cellsSpoken;

  /// 1-based (row, column) positions of marked cells.
  final Set<(int, int)> marked;

  /// The word announced after a marked cell, such as "marked".
  final String? markedLabel;

  bool isMarked(int row, int column) => marked.contains((row + 1, column + 1));

  String spokenCell(int r, int c) {
    final base = cellsSpoken?[r][c] ?? cells[r][c];
    return isMarked(r, c) ? '$base, $markedLabel' : base;
  }

  @override
  String get reading {
    final rowNames = rowsSpoken ?? rows;
    final colNames = columnsSpoken ?? columns;
    return [
      '$title.',
      description,
      '$columnHeading: ${colNames.join(', ')}.',
      for (var r = 0; r < rows.length; r++)
        '$rowHeading ${rowNames[r]}: '
            '${[for (var c = 0; c < columns.length; c++) spokenCell(r, c)].join('; ')}.',
    ].join(' ');
  }
}

/// One level of a [LessonTree]: the choice it represents and its options.
class LessonTreeLevel {
  const LessonTreeLevel({
    required this.name,
    required this.options,
    this.optionsSpoken,
  });

  final String name;
  final List<String> options;
  final List<String>? optionsSpoken;

  String spoken(int i) => optionsSpoken?[i] ?? options[i];
}

/// A tree in which every node at one level branches into every option of
/// the next level (choices made one after another). Leaves are numbered in
/// reading order; each leaf is one path from the start.
final class LessonTree extends LessonDiagram {
  const LessonTree({
    required super.afterStep,
    required super.title,
    required super.description,
    required this.levels,
    required this.leafLabel,
    required this.pathJoiner,
  }) : super(kind: 'tree');

  final List<LessonTreeLevel> levels;

  /// The word for a numbered leaf, such as "Leaf".
  final String leafLabel;

  /// Joins the options of a path when spoken, such as "then".
  final String pathJoiner;

  /// Every path from the start, in reading order, as option indexes.
  List<List<int>> get paths {
    var out = <List<int>>[[]];
    for (final level in levels) {
      out = [
        for (final p in out)
          for (var i = 0; i < level.options.length; i++) [...p, i],
      ];
    }
    return out;
  }

  int get leafCount => paths.length;

  /// Branches drawn in the whole tree (one per node below the start).
  int get branchCount {
    var nodes = 1, total = 0;
    for (final level in levels) {
      nodes *= level.options.length;
      total += nodes;
    }
    return total;
  }

  String spokenPath(List<int> path) => [
        for (var d = 0; d < path.length; d++) levels[d].spoken(path[d]),
      ].join(' $pathJoiner ');

  @override
  String get reading => [
        '$title.',
        description,
        for (final (d, level) in levels.indexed)
          '${d + 1}. ${level.name}: '
              '${[for (var i = 0; i < level.options.length; i++) level.spoken(i)].join(', ')}.',
        for (final (i, p) in paths.indexed)
          '$leafLabel ${i + 1}: ${spokenPath(p)}.',
      ].join(' ');
}

/// Two overlapping groups inside a whole. Region counts are read outside
/// first, then each circle's own part, then the overlap (blueprint 4.2).
final class LessonTwoCircle extends LessonDiagram {
  const LessonTwoCircle({
    required super.afterStep,
    required super.title,
    required super.description,
    required this.wholeLabel,
    required this.firstLabel,
    required this.secondLabel,
    required this.firstOnly,
    required this.secondOnly,
    required this.both,
    required this.neither,
    required this.neitherLabel,
    required this.firstOnlyLabel,
    required this.secondOnlyLabel,
    required this.bothLabel,
  }) : super(kind: 'two_circle');

  final String wholeLabel;
  final String firstLabel;
  final String secondLabel;
  final int firstOnly;
  final int secondOnly;
  final int both;
  final int neither;
  final String neitherLabel;
  final String firstOnlyLabel;
  final String secondOnlyLabel;
  final String bothLabel;

  int get whole => firstOnly + secondOnly + both + neither;

  /// Region labels and counts in reading order.
  List<(String, int)> get regions => [
        (neitherLabel, neither),
        (firstOnlyLabel, firstOnly),
        (secondOnlyLabel, secondOnly),
        (bothLabel, both),
      ];

  @override
  String get reading => [
        '$title.',
        description,
        '$wholeLabel: $whole.',
        for (final (label, n) in regions) '$label: $n.',
      ].join(' ');
}

/// The teaching-only Finish screen: the lesson's key points restated in
/// order, with no score and no objective-met state. Finishing records the
/// lesson as completed, exactly as the plain Finish button does, and
/// nothing else.
class LessonRecap {
  const LessonRecap({
    required this.heading,
    required this.intro,
    required this.continueLabel,
  });

  final String heading;
  final String intro;

  /// Label of the Worked examples button that opens the recap.
  final String continueLabel;
}

/// Groups a lesson's worked examples into ordered slots (one or more
/// examples per slot) and names selection profiles, each a subset of the
/// examples that keeps at least one example in every slot. It records the
/// choices; it never makes one: [selectedProfile] stays null until an
/// educator decides.
class WorkedExampleSlotContract {
  const WorkedExampleSlotContract({
    required this.lessonId,
    required this.slots,
    required this.profiles,
    this.selectedProfile,
  });

  final String lessonId;
  final List<WorkedExampleSlot> slots;
  final Map<String, List<String>> profiles;
  final String? selectedProfile;

  factory WorkedExampleSlotContract.fromJson(Map<String, dynamic> json) {
    Never fail(String why) =>
        throw FormatException('Worked-example slot contract: $why.');
    final lessonId = json['lessonId'];
    if (lessonId is! String || lessonId.isEmpty) fail('lessonId missing');
    final rawSlots = json['slots'];
    if (rawSlots is! List || rawSlots.isEmpty) fail('no slots');
    final slots = [
      for (final s in rawSlots)
        if (s is Map<String, dynamic> &&
            s['slotId'] is String &&
            s['objectiveIds'] is List &&
            s['exampleIds'] is List &&
            (s['exampleIds'] as List).isNotEmpty)
          WorkedExampleSlot(
            slotId: s['slotId'] as String,
            objectiveIds:
                List.unmodifiable((s['objectiveIds'] as List).cast<String>()),
            exampleIds:
                List.unmodifiable((s['exampleIds'] as List).cast<String>()),
          )
        else
          fail('malformed slot $s'),
    ];
    final all = [for (final s in slots) ...s.exampleIds];
    if (all.toSet().length != all.length) {
      fail('an example is in more than one slot');
    }
    final rawProfiles = json['profiles'];
    if (rawProfiles is! Map<String, dynamic> || rawProfiles.isEmpty) {
      fail('no profiles');
    }
    final profiles = <String, List<String>>{};
    for (final e in rawProfiles.entries) {
      final ids = e.value;
      if (ids is! List || ids.any((x) => x is! String)) {
        fail('profile ${e.key} is malformed');
      }
      final list = ids.cast<String>();
      final positions = [for (final id in list) all.indexOf(id)];
      if (positions.contains(-1)) {
        fail('profile ${e.key} names an example in no slot');
      }
      for (var i = 1; i < positions.length; i++) {
        if (positions[i] <= positions[i - 1]) {
          fail('profile ${e.key} is out of slot order or repeats');
        }
      }
      for (final s in slots) {
        if (!s.exampleIds.any(list.contains)) {
          fail('profile ${e.key} leaves slot ${s.slotId} empty');
        }
      }
      profiles[e.key] = List.unmodifiable(list);
    }
    final selected = json['selectedProfile'];
    if (selected != null &&
        (selected is! String || !profiles.containsKey(selected))) {
      fail('selectedProfile "$selected" is not a profile');
    }
    return WorkedExampleSlotContract(
      lessonId: lessonId,
      slots: List.unmodifiable(slots),
      profiles: Map.unmodifiable(profiles),
      selectedProfile: selected as String?,
    );
  }

  /// The example ids of [profile], in order.
  List<String> examplesFor(String profile) {
    final ids = profiles[profile];
    if (ids == null) {
      throw ArgumentError.value(profile, 'profile', 'unknown profile');
    }
    return ids;
  }
}

class WorkedExampleSlot {
  const WorkedExampleSlot({
    required this.slotId,
    required this.objectiveIds,
    required this.exampleIds,
  });

  final String slotId;
  final List<String> objectiveIds;
  final List<String> exampleIds;
}
