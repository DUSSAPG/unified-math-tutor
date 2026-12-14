/// Typed, offline lesson contract (LC-1).
///
/// A lesson is split into two assets so that adding a locale never copies
/// the lesson's structure:
///
/// * the **structure** (`assets/lessons/<lessonId>.json`): stable ids, the
///   curriculum and topic/stage mapping, objectives, prerequisites, section
///   and worked-example ids with machine-checkable data, practice references
///   and Studio links, content version and review status. It holds no
///   learner-facing prose.
/// * one **text** asset per locale (`assets/lessons/<lessonId>.<locale>.json`):
///   only learner-facing strings, keyed by the structure's ids.
///
/// [Lesson.bind] joins the two and fails loudly if any id lacks text, so a
/// partial translation can never ship silently. Educational content lives in
/// these assets, never in widgets.
library;

import 'lesson_assessment.dart';
import 'lesson_teaching.dart';
import 'reasoning_structure.dart';

export 'lesson_teaching.dart';

/// Whether newly authored content has been independently checked.
enum LessonReviewStatus {
  pendingEducationalReview('pending_educational_review'),
  approved('approved');

  const LessonReviewStatus(this.wireValue);
  final String wireValue;

  static LessonReviewStatus parse(String value) => values.firstWhere(
        (s) => s.wireValue == value,
        orElse: () => throw FormatException('Unknown reviewStatus "$value".'),
      );
}

/// How much of a curriculum objective the lesson actually teaches. LC-1R
/// records this per curriculum objective so a lesson can never imply it
/// covers a whole programme-of-study statement when it does not.
enum LessonCurriculumCoverage {
  partial('partial'),
  full('full');

  const LessonCurriculumCoverage(this.wireValue);
  final String wireValue;

  static LessonCurriculumCoverage parse(String value) => values.firstWhere(
        (c) => c.wireValue == value,
        orElse: () =>
            throw FormatException('Unknown curriculum coverage "$value".'),
      );
}

/// Whether an objective is assessed on its own (LC-3.1, decision D-3).
enum LessonObjectiveRole {
  /// Assessed (or to be assessed) with its own evidence. The default.
  assessed('assessed'),

  /// Taught as a supporting idea for other objectives and never assessed
  /// on its own: no assessment item may target it, and its evidence is
  /// always shown as not assessed.
  supporting('supporting');

  const LessonObjectiveRole(this.wireValue);
  final String wireValue;

  static LessonObjectiveRole parse(String value) => values.firstWhere(
        (r) => r.wireValue == value,
        orElse: () => throw FormatException('Unknown objective role "$value".'),
      );
}

class LessonObjective {
  const LessonObjective({
    required this.id,
    required this.curriculumObjectiveId,
    required this.text,
    this.role = LessonObjectiveRole.assessed,
  });

  final String id;
  final String curriculumObjectiveId;
  final String text;

  /// Absent in the asset means [LessonObjectiveRole.assessed].
  final LessonObjectiveRole role;
}

class LessonPrerequisite {
  const LessonPrerequisite({
    required this.id,
    required this.text,
    this.topicId,
  });

  final String id;
  final String text;

  /// The canonical topic the prerequisite belongs to, when there is one.
  /// Informational only: prerequisites never lock a lesson.
  final String? topicId;
}

class LessonSection {
  const LessonSection({
    required this.id,
    required this.objectiveIds,
    required this.heading,
    required this.paragraphs,
    required this.keyPoint,
    this.studioLinkIds = const [],
    this.paragraphsSpoken,
    this.keyPointSpoken,
  });

  final String id;
  final List<String> objectiveIds;
  final String heading;
  final List<String> paragraphs;
  final String keyPoint;
  final List<String> studioLinkIds;

  /// Screen-reader forms of [paragraphs] (GCSE-C1C), one entry per
  /// paragraph; a null entry, or a null list, means read as written.
  final List<String?>? paragraphsSpoken;

  /// Screen-reader form of [keyPoint]; null means read as written.
  final String? keyPointSpoken;

  String? paragraphSpoken(int i) => paragraphsSpoken?[i];
}

class WorkedExampleStep {
  const WorkedExampleStep({
    required this.explanation,
    required this.working,
    this.workingSpoken,
    this.explanationSpoken,
  });

  final String explanation;
  final String working;

  /// Screen-reader form of [explanation] (GCSE-C1C); null means read as
  /// written.
  final String? explanationSpoken;

  /// How a screen reader should say [working] (LC-3.1, D-8), for maths
  /// whose symbols are not read reliably ("5x − 3 = 27" as "5 x minus 3
  /// equals 27"). Null means [working] is read as written.
  final String? workingSpoken;
}

class WorkedExample {
  const WorkedExample({
    required this.id,
    required this.objectiveIds,
    required this.check,
    required this.title,
    required this.problem,
    required this.steps,
    required this.answer,
    this.representation,
    this.problemSpoken,
    this.answerSpoken,
    this.diagrams = const [],
  });

  final String id;
  final List<String> objectiveIds;

  /// Machine-checkable data behind the example (kind, inputs and result),
  /// recomputed by tests so the prose can never drift from correct maths.
  final Map<String, dynamic> check;
  final String title;
  final String problem;
  final List<WorkedExampleStep> steps;
  final String answer;

  /// How the example is presented, from the closed list
  /// `lessonItemRepresentations` (LC-3.1). Null for older lessons.
  final String? representation;

  /// Screen-reader forms of [problem] and [answer] (see
  /// [WorkedExampleStep.workingSpoken]). Null means read as written.
  final String? problemSpoken;
  final String? answerSpoken;

  /// Accessible diagrams, each shown after one of the steps (GCSE-C1C).
  /// Empty for every lesson that does not declare any.
  final List<LessonDiagram> diagrams;
}

/// One curated practice item: a stable lesson-owned reference to an
/// existing, unchanged question-pack record plus original explanation steps.
class LessonPracticeItem {
  const LessonPracticeItem({
    required this.contentRef,
    required this.sourceQuestionId,
    required this.explanationSteps,
  });

  final String contentRef;
  final String sourceQuestionId;
  final List<String> explanationSteps;
}

/// What a practice set's answers may evidence (LC-2R decision D-7).
enum LessonEvidenceRole {
  /// Answers can count as objective evidence (subject to the policy).
  assessment('assessment'),

  /// Playable, labelled as practice, never counted (policy 3 onwards).
  practiceOnly('practice_only'),

  /// Withdrawn: not offered, never counted, kept only as history.
  retired('retired');

  const LessonEvidenceRole(this.wireValue);
  final String wireValue;

  static LessonEvidenceRole parse(String value) => values.firstWhere(
        (r) => r.wireValue == value,
        orElse: () => throw FormatException('Unknown evidence role "$value".'),
      );
}

class LessonPracticeSet {
  const LessonPracticeSet({
    required this.setId,
    required this.objectiveId,
    required this.sourcePackId,
    required this.sourceStage,
    required this.sourceTopicId,
    required this.sourceLocale,
    required this.selectionRule,
    required this.items,
    required this.sessions,
    required this.evidenceScopeText,
    this.evidenceRole = LessonEvidenceRole.assessment,
    this.evidenceRoleReason,
  });

  final String setId;
  final String objectiveId;
  final String sourcePackId;
  final String sourceStage;
  final String sourceTopicId;
  final String sourceLocale;
  final String selectionRule;
  final List<LessonPracticeItem> items;

  /// Fixed session compositions (lists of [LessonPracticeItem.contentRef]).
  /// Authored so no session repeats a question or a near-duplicate.
  final List<List<String>> sessions;

  /// Learner-facing statement of exactly what this practice can evidence,
  /// shown next to the objective's evidence state so a narrow question set
  /// is never read as evidence for the whole objective.
  final String evidenceScopeText;

  /// Absent in the asset means [LessonEvidenceRole.assessment] (LC-1/LC-2
  /// behaviour). Policy 3 never counts this set whatever its role.
  final LessonEvidenceRole evidenceRole;
  final String? evidenceRoleReason;

  LessonPracticeItem itemFor(String contentRef) =>
      items.firstWhere((i) => i.contentRef == contentRef);
}

/// One playable practice session: a fixed list of refs from either the
/// bank-referenced practice set or the original assessment pack.
class LessonPracticeSessionRef {
  const LessonPracticeSessionRef({
    required this.setId,
    required this.setSessionIndex,
    required this.isAssessment,
    required this.refs,
  });

  final String setId;

  /// The session's index within its own set.
  final int setSessionIndex;
  final bool isAssessment;
  final List<String> refs;
}

class LessonStudioLink {
  const LessonStudioLink({
    required this.id,
    required this.route,
    required this.objectiveIds,
    required this.text,
  });

  final String id;
  final String route;
  final List<String> objectiveIds;
  final String text;
}

class LessonProvenance {
  const LessonProvenance({
    required this.authorship,
    required this.sources,
    required this.note,
  });

  final String authorship;
  final List<String> sources;
  final String note;
}

class Lesson {
  const Lesson({
    required this.lessonId,
    required this.schemaVersion,
    required this.contentVersion,
    required this.reviewStatus,
    required this.curriculumMapping,
    required this.topicId,
    required this.stage,
    required this.curriculumObjectiveIds,
    required this.curriculumObjectiveIdAuthority,
    required this.curriculumCoverage,
    required this.provenance,
    required this.locale,
    required this.title,
    required this.summary,
    required this.objectives,
    required this.prerequisites,
    required this.sections,
    required this.workedExamples,
    required this.practice,
    required this.studioLinks,
    this.assessment,
    this.recap,
  });

  /// Whether the lesson offers any questions at all: referenced bank
  /// practice or an original assessment pack. A lesson without either
  /// (LC-3.1 Algebra) is teaching only: every objective is not assessed.
  bool get hasQuestions => practice != null || assessment != null;

  final String lessonId;
  final int schemaVersion;
  final int contentVersion;
  final LessonReviewStatus reviewStatus;
  final String curriculumMapping;
  final String topicId;
  final String stage;

  /// Curriculum objective identifiers such as `eng_nc.ks3.ratio.*`. These are
  /// this app's own identifiers for programme-of-study statements, not
  /// identifiers published by the Department for Education (see
  /// [curriculumObjectiveIdAuthority]).
  final List<String> curriculumObjectiveIds;

  /// Who issues [curriculumObjectiveIds]. The only supported value is
  /// `app_internal`.
  final String curriculumObjectiveIdAuthority;

  /// Teaching coverage for each of [curriculumObjectiveIds].
  final Map<String, LessonCurriculumCoverage> curriculumCoverage;
  final LessonProvenance provenance;

  /// The locale whose text was bound (may differ from the UI locale when the
  /// lesson has not been written in the learner's language).
  final String locale;
  final String title;
  final String summary;
  final List<LessonObjective> objectives;
  final List<LessonPrerequisite> prerequisites;
  final List<LessonSection> sections;
  final List<WorkedExample> workedExamples;

  /// Curated practice referenced from an existing question pack. Null for
  /// a lesson without bank practice (LC-3.1: optional, additive).
  final LessonPracticeSet? practice;
  final List<LessonStudioLink> studioLinks;

  /// The lesson's original objective-assessment pack (LC-2), when it has
  /// one. Attached by the catalogue after both are bound.
  final LessonAssessmentPack? assessment;

  /// The teaching-only recap Finish screen (GCSE-C1C), for a lesson that
  /// opts in. Null keeps the plain Finish lesson button.
  final LessonRecap? recap;

  /// Whether Worked examples leads to the recap screen instead of
  /// finishing straight away. Only a lesson without questions uses it.
  bool get usesRecap => recap != null && !hasQuestions;

  /// The objective-evidence policy in force for this lesson: the pack's
  /// declaration, or policy 1 (LC-1R) for a lesson without a pack.
  int get evidencePolicyVersion => assessment?.evidencePolicyVersion ?? 1;

  /// Every practice session the learner can be given, in rotation order:
  /// the assessment pack's sessions first (they cover every objective),
  /// then the referenced bank sessions.
  List<LessonPracticeSessionRef> get practiceSessions => [
        if (assessment case final pack?)
          for (var i = 0; i < pack.sessions.length; i++)
            LessonPracticeSessionRef(
              setId: pack.packId,
              setSessionIndex: i,
              isAssessment: true,
              refs: pack.sessions[i],
            ),
        if (practice case final practice?)
          for (var i = 0; i < practice.sessions.length; i++)
            LessonPracticeSessionRef(
              setId: practice.setId,
              setSessionIndex: i,
              isAssessment: false,
              refs: practice.sessions[i],
            ),
      ];

  Lesson withAssessment(LessonAssessmentPack pack) {
    if (pack.lessonId != lessonId) {
      throw ArgumentError('Pack ${pack.packId} is not for lesson $lessonId.');
    }
    return Lesson(
      lessonId: lessonId,
      schemaVersion: schemaVersion,
      contentVersion: contentVersion,
      reviewStatus: reviewStatus,
      curriculumMapping: curriculumMapping,
      topicId: topicId,
      stage: stage,
      curriculumObjectiveIds: curriculumObjectiveIds,
      curriculumObjectiveIdAuthority: curriculumObjectiveIdAuthority,
      curriculumCoverage: curriculumCoverage,
      provenance: provenance,
      locale: locale,
      title: title,
      summary: summary,
      objectives: objectives,
      prerequisites: prerequisites,
      sections: sections,
      workedExamples: workedExamples,
      practice: practice,
      studioLinks: studioLinks,
      assessment: pack,
      recap: recap,
    );
  }

  /// This lesson showing only [examples] (a subset, in order).
  Lesson withWorkedExamples(List<WorkedExample> examples) => Lesson(
        lessonId: lessonId,
        schemaVersion: schemaVersion,
        contentVersion: contentVersion,
        reviewStatus: reviewStatus,
        curriculumMapping: curriculumMapping,
        topicId: topicId,
        stage: stage,
        curriculumObjectiveIds: curriculumObjectiveIds,
        curriculumObjectiveIdAuthority: curriculumObjectiveIdAuthority,
        curriculumCoverage: curriculumCoverage,
        provenance: provenance,
        locale: locale,
        title: title,
        summary: summary,
        objectives: objectives,
        prerequisites: prerequisites,
        sections: sections,
        workedExamples: List.unmodifiable(examples),
        practice: practice,
        studioLinks: studioLinks,
        assessment: assessment,
        recap: recap,
      );

  /// Applies [profile] of [contract] (GCSE-C1C). Fails unless the contract
  /// describes exactly this lesson's examples: every example in one slot,
  /// slots in lesson order, and each slot's objectives matching its
  /// examples'. The contract never chooses a profile itself.
  Lesson selectWorkedExamples(
      WorkedExampleSlotContract contract, String profile) {
    Never fail(String why) => throw FormatException(
        'Lesson $lessonId: slot contract $why.');
    if (contract.lessonId != lessonId) fail('is for ${contract.lessonId}');
    final byId = {for (final e in workedExamples) e.id: e};
    final slotted = [for (final s in contract.slots) ...s.exampleIds];
    if (slotted.length != workedExamples.length ||
        !slotted.every(byId.containsKey)) {
      fail('does not list exactly this lesson\'s examples');
    }
    if (!_sameOrder(slotted, [for (final e in workedExamples) e.id])) {
      fail('orders the examples differently from the lesson');
    }
    for (final s in contract.slots) {
      for (final id in s.exampleIds) {
        if (!_sameOrder(byId[id]!.objectiveIds, s.objectiveIds)) {
          fail('slot ${s.slotId} objectives do not match example $id');
        }
      }
    }
    final keep = contract.examplesFor(profile).toSet();
    return withWorkedExamples(
        [for (final e in workedExamples) if (keep.contains(e.id)) e]);
  }

  static bool _sameOrder(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static const supportedSchemaVersion = 1;
  static const appInternalIdAuthority = 'app_internal';

  /// Whether this lesson has practice that can produce evidence for
  /// [objectiveId]. Objectives without practice are reported as not
  /// assessed, never as unpractised or mastered.
  bool objectiveHasPractice(String objectiveId) =>
      practice?.objectiveId == objectiveId ||
      (assessment?.items.any((i) => i.objectiveId == objectiveId) ?? false);

  LessonStudioLink? studioLink(String id) {
    for (final link in studioLinks) {
      if (link.id == id) return link;
    }
    return null;
  }

  /// Joins a structure asset with one locale's text asset.
  static Lesson bind(
    Map<String, dynamic> structure,
    Map<String, dynamic> text,
  ) {
    final lessonId = _str(structure, 'lessonId');
    final schemaVersion = structure['schemaVersion'];
    if (schemaVersion != supportedSchemaVersion) {
      throw FormatException(
          'Lesson $lessonId: unsupported schemaVersion $schemaVersion.');
    }
    if (text['lessonId'] != lessonId) {
      throw FormatException(
          'Lesson $lessonId: text asset belongs to "${text['lessonId']}".');
    }
    final contentVersion = structure['contentVersion'] as int;
    if (text['contentVersion'] != contentVersion) {
      throw FormatException(
          'Lesson $lessonId: text contentVersion ${text['contentVersion']} '
          'does not match structure $contentVersion.');
    }

    final objectiveText = _map(text, 'objectives');
    final prerequisiteText = _map(text, 'prerequisites');
    final sectionText = _map(text, 'sections');
    final exampleText = _map(text, 'workedExamples');
    final linkText = _map(text, 'studioLinks');

    String need(Map<String, dynamic> m, String id, String what) {
      final value = m[id];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException(
            'Lesson $lessonId: missing $what text for "$id".');
      }
      return value;
    }

    Map<String, dynamic> needMap(
        Map<String, dynamic> m, String id, String what) {
      final value = m[id];
      if (value is! Map<String, dynamic>) {
        throw FormatException(
            'Lesson $lessonId: missing $what text for "$id".');
      }
      return value;
    }

    final objectives = [
      for (final o in _list(structure, 'objectives'))
        LessonObjective(
          id: _str(o, 'id'),
          curriculumObjectiveId: _str(o, 'curriculumObjectiveId'),
          text: need(objectiveText, _str(o, 'id'), 'objective'),
          role: LessonObjectiveRole.parse(
              o['role'] as String? ?? LessonObjectiveRole.assessed.wireValue),
        ),
    ];
    final objectiveIds = {for (final o in objectives) o.id};

    List<String> objectiveRefs(Map<String, dynamic> m, String owner) {
      final ids = _strings(m, 'objectiveIds');
      for (final id in ids) {
        if (!objectiveIds.contains(id)) {
          throw FormatException(
              'Lesson $lessonId: $owner references unknown objective "$id".');
        }
      }
      return ids;
    }

    final studioLinks = [
      for (final l in _list(structure, 'studioLinks'))
        LessonStudioLink(
          id: _str(l, 'id'),
          route: _str(l, 'route'),
          objectiveIds: objectiveRefs(l, 'studio link ${l['id']}'),
          text: need(linkText, _str(l, 'id'), 'studio link'),
        ),
    ];
    final linkIds = {for (final l in studioLinks) l.id};

    String? optionalTextOf(Map<String, dynamic> m, String key, String what) {
      final value = m[key];
      if (value == null) return null;
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Lesson $lessonId: empty $what.');
      }
      return value;
    }

    final sections = <LessonSection>[];
    for (final s in _list(structure, 'sections')) {
      final id = _str(s, 'id');
      final t = needMap(sectionText, id, 'section');
      final links = s['studioLinkIds'] == null
          ? const <String>[]
          : _strings(s, 'studioLinkIds');
      for (final link in links) {
        if (!linkIds.contains(link)) {
          throw FormatException(
              'Lesson $lessonId: section $id references unknown link "$link".');
        }
      }
      final paragraphs = _strings(t, 'paragraphs');
      if (paragraphs.isEmpty) {
        throw FormatException('Lesson $lessonId: section $id has no text.');
      }
      List<String?>? paragraphsSpoken;
      final rawSpoken = t['paragraphsSpoken'];
      if (rawSpoken != null) {
        if (rawSpoken is! List ||
            rawSpoken.length != paragraphs.length ||
            rawSpoken.any((p) =>
                p != null && (p is! String || p.trim().isEmpty))) {
          throw FormatException('Lesson $lessonId: section $id '
              'paragraphsSpoken must have one entry (text or null) per '
              'paragraph.');
        }
        paragraphsSpoken = List.unmodifiable(rawSpoken.cast<String?>());
      }
      sections.add(LessonSection(
        id: id,
        objectiveIds: objectiveRefs(s, 'section $id'),
        heading: need(t, 'heading', 'section $id heading'),
        paragraphs: paragraphs,
        keyPoint: need(t, 'keyPoint', 'section $id key point'),
        studioLinkIds: links,
        paragraphsSpoken: paragraphsSpoken,
        keyPointSpoken: optionalTextOf(t, 'keyPointSpoken',
            'section $id spoken key point'),
      ));
    }

    String? optionalText(Map<String, dynamic> m, String key, String what) {
      final value = m[key];
      if (value == null) return null;
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Lesson $lessonId: empty $what.');
      }
      return value;
    }

    final workedExamples = <WorkedExample>[];
    for (final e in _list(structure, 'workedExamples')) {
      final id = _str(e, 'id');
      final t = needMap(exampleText, id, 'worked example');
      final steps = [
        for (final step in _list(t, 'steps'))
          WorkedExampleStep(
            explanation: need(step, 'explanation', 'example $id step'),
            working: need(step, 'working', 'example $id working'),
            workingSpoken:
                optionalText(step, 'workingSpoken', 'example $id spoken'),
            explanationSpoken: optionalText(step, 'explanationSpoken',
                'example $id spoken explanation'),
          ),
      ];
      final representation = e['representation'];
      if (representation != null &&
          !lessonItemRepresentations.contains(representation)) {
        throw FormatException('Lesson $lessonId: example $id has unknown '
            'representation "$representation".');
      }
      if (steps.isEmpty) {
        throw FormatException('Lesson $lessonId: example $id has no steps.');
      }
      workedExamples.add(WorkedExample(
        id: id,
        objectiveIds: objectiveRefs(e, 'worked example $id'),
        check: Map<String, dynamic>.unmodifiable(e['check'] as Map),
        title: need(t, 'title', 'example $id title'),
        problem: need(t, 'problem', 'example $id problem'),
        steps: steps,
        answer: need(t, 'answer', 'example $id answer'),
        representation: representation as String?,
        problemSpoken:
            optionalText(t, 'problemSpoken', 'example $id spoken problem'),
        answerSpoken:
            optionalText(t, 'answerSpoken', 'example $id spoken answer'),
        diagrams: _diagrams(lessonId, id, e['diagrams'], t['diagrams'],
            steps.length),
      ));
    }

    // LC-3.1: practice referenced from a question pack is optional. Its
    // text (explanations, evidence scope) is required only when it exists.
    LessonPracticeSet? bindPractice() {
      final rawPractice = structure['practice'];
      if (rawPractice == null) return null;
      if (rawPractice is! Map<String, dynamic>) {
        throw FormatException('Lesson $lessonId: practice malformed.');
      }
      final p = rawPractice;
      final explanationText = _map(text, 'practiceExplanations');
      final practiceObjective = _str(p, 'objectiveId');
      if (!objectiveIds.contains(practiceObjective)) {
        throw FormatException('Lesson $lessonId: practice objective '
            '"$practiceObjective" is not a lesson objective.');
      }
      if (objectives.any((o) =>
          o.id == practiceObjective &&
          o.role == LessonObjectiveRole.supporting)) {
        throw FormatException('Lesson $lessonId: practice targets supporting '
            'objective "$practiceObjective".');
      }
      final items = <LessonPracticeItem>[];
      for (final i in _list(p, 'items')) {
        final ref = _str(i, 'contentRef');
        final steps = explanationText[ref];
        if (steps is! List || steps.isEmpty) {
          throw FormatException(
              'Lesson $lessonId: missing practice explanation for "$ref".');
        }
        items.add(LessonPracticeItem(
          contentRef: ref,
          sourceQuestionId: _str(i, 'sourceQuestionId'),
          explanationSteps: List.unmodifiable(steps.cast<String>()),
        ));
      }
      final refs = {for (final i in items) i.contentRef};
      if (refs.length != items.length) {
        throw FormatException(
            'Lesson $lessonId: duplicate practice contentRef.');
      }
      final rawSessions = p['sessions'];
      if (rawSessions is! List) {
        throw FormatException('Lesson $lessonId: practice sessions missing.');
      }
      final sessions = [
        for (final s in rawSessions)
          if (s is List)
            List<String>.unmodifiable(s.cast<String>())
          else
            throw FormatException('Lesson $lessonId: malformed session.'),
      ];
      for (final s in sessions) {
        if (s.isEmpty || s.toSet().length != s.length) {
          throw FormatException(
              'Lesson $lessonId: a practice session is empty or repeats an item.');
        }
        for (final ref in s) {
          if (!refs.contains(ref)) {
            throw FormatException(
                'Lesson $lessonId: session references unknown item "$ref".');
          }
        }
      }
      if (sessions.isEmpty) {
        throw FormatException('Lesson $lessonId: no practice sessions.');
      }

      final evidenceScopeText =
          need(text, 'practiceEvidenceScope', 'practice evidence scope');
      return LessonPracticeSet(
        setId: _str(p, 'setId'),
        objectiveId: practiceObjective,
        sourcePackId: _str(p, 'sourcePackId'),
        sourceStage: _str(p, 'sourceStage'),
        sourceTopicId: _str(p, 'sourceTopicId'),
        sourceLocale: _str(p, 'sourceLocale'),
        selectionRule: _str(p, 'selectionRule'),
        items: List.unmodifiable(items),
        sessions: List.unmodifiable(sessions),
        evidenceScopeText: evidenceScopeText,
        evidenceRole: LessonEvidenceRole.parse(p['evidenceRole'] as String? ??
            LessonEvidenceRole.assessment.wireValue),
        evidenceRoleReason: p['evidenceRoleReason'] as String?,
      );
    }

    final practice = bindPractice();
    if (practice == null &&
        (text.containsKey('practiceExplanations') ||
            text.containsKey('practiceEvidenceScope'))) {
      throw FormatException(
          'Lesson $lessonId: practice text without practice.');
    }

    final curriculumObjectiveIds =
        _strings(structure, 'curriculumObjectiveIds');
    final idAuthority = _str(structure, 'curriculumObjectiveIdAuthority');
    if (idAuthority != appInternalIdAuthority) {
      throw FormatException('Lesson $lessonId: unsupported '
          'curriculumObjectiveIdAuthority "$idAuthority".');
    }
    final rawCoverage = structure['curriculumCoverage'];
    if (rawCoverage is! Map<String, dynamic>) {
      throw FormatException('Lesson $lessonId: curriculumCoverage missing.');
    }
    if (rawCoverage.length != curriculumObjectiveIds.length ||
        !curriculumObjectiveIds.every(rawCoverage.containsKey)) {
      throw FormatException('Lesson $lessonId: curriculumCoverage must list '
          'exactly the curriculumObjectiveIds.');
    }
    final curriculumCoverage = {
      for (final id in curriculumObjectiveIds)
        id: LessonCurriculumCoverage.parse('${rawCoverage[id]}'),
    };
    for (final o in objectives) {
      if (!curriculumObjectiveIds.contains(o.curriculumObjectiveId)) {
        throw FormatException('Lesson $lessonId: objective ${o.id} maps to '
            'unlisted curriculum objective "${o.curriculumObjectiveId}".');
      }
    }

    LessonRecap? recap;
    final finish = structure['finish'];
    if (finish != null) {
      if (finish is! Map<String, dynamic> || finish['kind'] != 'recap') {
        throw FormatException(
            'Lesson $lessonId: finish must be {"kind": "recap"}.');
      }
      if (practice != null) {
        throw FormatException(
            'Lesson $lessonId: a recap finish is for teaching-only lessons.');
      }
      final r = text['recap'];
      if (r is! Map<String, dynamic>) {
        throw FormatException('Lesson $lessonId: missing recap text.');
      }
      recap = LessonRecap(
        heading: need(r, 'heading', 'recap heading'),
        intro: need(r, 'intro', 'recap introduction'),
        continueLabel: need(r, 'continueLabel', 'recap button'),
      );
    } else if (text.containsKey('recap')) {
      throw FormatException('Lesson $lessonId: recap text without finish.');
    }

    final provenance = structure['provenance'] as Map<String, dynamic>;
    return Lesson(
      lessonId: lessonId,
      schemaVersion: schemaVersion as int,
      contentVersion: contentVersion,
      reviewStatus: LessonReviewStatus.parse(_str(structure, 'reviewStatus')),
      curriculumMapping: _str(structure, 'curriculumMapping'),
      topicId: _str(structure, 'topicId'),
      stage: _str(structure, 'stage'),
      curriculumObjectiveIds: curriculumObjectiveIds,
      curriculumObjectiveIdAuthority: idAuthority,
      curriculumCoverage: Map.unmodifiable(curriculumCoverage),
      provenance: LessonProvenance(
        authorship: _str(provenance, 'authorship'),
        sources: _strings(provenance, 'sources'),
        note: _str(provenance, 'note'),
      ),
      locale: _str(text, 'locale'),
      title: need(text, 'title', 'lesson title'),
      summary: need(text, 'summary', 'lesson summary'),
      objectives: List.unmodifiable(objectives),
      prerequisites: List.unmodifiable([
        for (final r in _list(structure, 'prerequisites'))
          LessonPrerequisite(
            id: _str(r, 'id'),
            topicId: r['topicId'] as String?,
            text: need(prerequisiteText, _str(r, 'id'), 'prerequisite'),
          ),
      ]),
      sections: List.unmodifiable(sections),
      workedExamples: List.unmodifiable(workedExamples),
      practice: practice,
      studioLinks: List.unmodifiable(studioLinks),
      recap: recap,
    );
  }

  /// Binds a worked example's optional `diagrams` (GCSE-C1C): one
  /// structure entry `{kind, afterStep}` and one text entry per diagram,
  /// in the same order.
  static List<LessonDiagram> _diagrams(String lessonId, String exampleId,
      Object? structure, Object? text, int stepCount) {
    final owner = 'Lesson $lessonId: example $exampleId';
    if (structure == null && text == null) return const [];
    if (structure is! List ||
        text is! List ||
        structure.isEmpty ||
        structure.length != text.length) {
      throw FormatException(
          '$owner: diagrams need one text entry per structure entry.');
    }
    return List.unmodifiable([
      for (var i = 0; i < structure.length; i++)
        if (structure[i] is Map<String, dynamic>)
          LessonDiagram.parse(
            structure: structure[i] as Map<String, dynamic>,
            text: text[i] is Map<String, dynamic>
                ? text[i] as Map<String, dynamic>
                : null,
            stepCount: stepCount,
            owner: '$owner diagram ${i + 1}',
          )
        else
          throw FormatException('$owner: diagram ${i + 1} malformed.'),
    ]);
  }

  static String _str(Map<String, dynamic> m, String key) {
    final value = m[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Lesson field "$key" must be a non-empty string.');
    }
    return value;
  }

  static List<String> _strings(Map<String, dynamic> m, String key) {
    final value = m[key];
    if (value is! List) {
      throw FormatException('Lesson field "$key" must be a list.');
    }
    return List.unmodifiable(value.cast<String>());
  }

  static List<Map<String, dynamic>> _list(Map<String, dynamic> m, String key) {
    final value = m[key];
    if (value is! List) {
      throw FormatException('Lesson field "$key" must be a list.');
    }
    return [
      for (final v in value)
        if (v is Map<String, dynamic>)
          v
        else
          throw FormatException('Lesson field "$key" has a malformed entry.'),
    ];
  }

  static Map<String, dynamic> _map(Map<String, dynamic> m, String key) {
    final value = m[key];
    if (value is! Map<String, dynamic>) {
      throw FormatException('Lesson text field "$key" must be an object.');
    }
    return value;
  }
}
