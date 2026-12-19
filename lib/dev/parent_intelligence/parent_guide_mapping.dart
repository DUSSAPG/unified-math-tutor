/// MI-PARENT-08: evidenced, fail-closed associations between recorded learner
/// evidence and the five MI-PARENT-05 parent guides.
///
/// A matching topic and key stage is necessary but not sufficient. Personalised
/// support also needs an unfinished session whose every saved question has a
/// listed practice subtopic, or a completed session in a listed lesson. A guide
/// with no mapping is browse-only. These are proposed engineering mappings,
/// citing the National Curriculum in England (mathematics programmes of study,
/// DfE, updated 28 September 2021). Educator review is pending and nothing here
/// approves a guide.
class ParentGuideMapping {
  const ParentGuideMapping({
    required this.guideId,
    required this.topicId,
    required this.stageId,
    required this.practiceSubtopics,
    required this.excludedPracticeSubtopics,
    required this.lessonIds,
    required this.excludedLessonIds,
    required this.curriculumBasis,
  });

  final String guideId;
  final String topicId;
  final String stageId;

  /// Current stage-pack `subtopicId` values the guide teaches.
  final Set<String> practiceSubtopics;

  /// Reviewed subtopics under the same topic and stage that the guide does not
  /// teach. Listing them makes every current subtopic an explicit decision.
  final Set<String> excludedPracticeSubtopics;
  final Set<String> lessonIds;
  final Set<String> excludedLessonIds;

  /// Programme-of-study statements the guide's content corresponds to.
  final List<String> curriculumBasis;
}

/// A guide that is shown only when a parent browses to it.
class ParentBrowseOnlyGuide {
  const ParentBrowseOnlyGuide({
    required this.guideId,
    required this.reason,
    required this.excludedLessonIds,
    required this.curriculumBasis,
  });
  final String guideId;
  final String reason;
  final Set<String> excludedLessonIds;
  final List<String> curriculumBasis;
}

const parentGuideMappingSchema = 'mi-parent-guide-mapping/v1';
const parentGuideMappingReview = 'pending';

const parentGuideMappings = <ParentGuideMapping>[
  ParentGuideMapping(
    guideId: 'MI.PARENT05.FRACTIONS.V1',
    topicId: 'fractions',
    stageId: 'KS2',
    practiceSubtopics: {'fractions_of_amount'},
    excludedPracticeSubtopics: {},
    lessonIds: {},
    excludedLessonIds: {},
    curriculumBasis: [
      'Year 3 Fractions: recognise, find and write fractions of a discrete set '
          'of objects',
      'Year 4 Fractions: solve problems involving increasingly harder '
          'fractions to calculate quantities',
    ],
  ),
  ParentGuideMapping(
    guideId: 'MI.PARENT05.PERCENTAGES.V1',
    topicId: 'percentages',
    stageId: 'KS2',
    practiceSubtopics: {'percentages'},
    excludedPracticeSubtopics: {},
    lessonIds: {},
    excludedLessonIds: {},
    curriculumBasis: [
      'Year 5 Fractions (including decimals and percentages): per cent relates '
          "to 'number of parts per 100'",
      'Year 5: percentage and decimal equivalents of 1/2, 1/4, 1/5, 2/5, 4/5',
      'Year 6 Ratio and proportion: solve problems involving the calculation '
          'of percentages',
    ],
  ),
  ParentGuideMapping(
    guideId: 'MI.PARENT05.RATIO_PROPORTION.V1',
    topicId: 'ratio_proportion',
    stageId: 'KS3',
    practiceSubtopics: {'ratio_proportion'},
    excludedPracticeSubtopics: {},
    lessonIds: {'lc1_ks3_ratio_foundations'},
    excludedLessonIds: {},
    curriculumBasis: [
      'KS3 Ratio, proportion and rates of change: use ratio notation, '
          'including reduction to simplest form',
      'KS3: divide a given quantity into 2 parts in a given part:part or '
          'part:whole ratio',
      'Overlap noted: Year 6 unequal sharing and grouping (KS2) also '
          'prepares this',
    ],
  ),
  ParentGuideMapping(
    guideId: 'MI.PARENT05.ALGEBRA.V1',
    topicId: 'algebra',
    stageId: 'KS3',
    practiceSubtopics: {'linear_equations_basic'},
    excludedPracticeSubtopics: {
      'sequences_linear',
      'algebra_simplify_substitute',
    },
    lessonIds: {'lc3_ks3_linear_equations'},
    excludedLessonIds: {},
    curriculumBasis: [
      'KS3 Algebra: use and interpret algebraic notation, including 3y in '
          'place of y + y + y and 3 × y',
      'KS3 Algebra: use algebraic methods to solve linear equations in 1 '
          'variable',
    ],
  ),
];

const parentBrowseOnlyGuides = <ParentBrowseOnlyGuide>[
  ParentBrowseOnlyGuide(
    guideId: 'MI.PARENT05.GEOMETRY_MEASURES.V1',
    reason:
        'The rectangle area and perimeter refresher corresponds to Year 4-6 '
        'Measurement. Current geometry evidence (the KS3 coordinates and '
        'translation lesson) is a different objective, so no recorded practice '
        'selects this guide.',
    excludedLessonIds: {'lc4_ks3_coordinates_translation'},
    curriculumBasis: [
      'Year 4 Measurement: find the area of rectilinear shapes by counting '
          'squares; perimeter of a rectilinear figure',
      'Year 5 Measurement: calculate and compare the area of rectangles, '
          'including square centimetres',
      'Year 6 Measurement: shapes with the same areas can have different '
          'perimeters and vice versa',
    ],
  ),
];

ParentGuideMapping? parentGuideMappingFor(String guideId) {
  for (final mapping in parentGuideMappings) {
    if (mapping.guideId == guideId) return mapping;
  }
  return null;
}
