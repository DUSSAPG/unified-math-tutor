import 'parent_maths_help.dart';

/// Five original authoring candidates. These are not an assessment bank.
final List<ParentMathsHelp> parentMathsHelp = validateParentHelpCatalog([
  _draft('fractions', 'KS2', 'Fractions',
      explanation:
          'A fraction describes equal parts of a whole. The denominator names how many equal parts make the whole; the numerator counts how many of those parts we mean. Always name the whole first.',
      how: [
        'Draw one whole and split it into equal parts before naming a fraction.',
        'For a fraction of a quantity, divide into equal groups, then count the required groups.',
        'Let your child explain why the groups must be equal. A different drawing can represent the same fraction.'
      ],
      coaching: [
        'What is the whole in this question?',
        'How could you show that the parts are equal?',
        'How many equal groups do we need, and how many do we take?'
      ],
      misconceptions: [
        'If unequal pieces are called quarters, ask whether each piece has the same size. Four pieces alone do not make quarters.',
        'If 1/8 is called larger than 1/4 just because 8 is larger, compare equal-sized wholes. Each eighth is smaller than each quarter.'
      ],
      materials: [
        'One sheet of paper',
        '12 counters, such as dry beans; use paper marks if small objects are unsuitable'
      ],
      activity: [
        'Fold or draw one paper whole into four equal parts.',
        'Make four equal groups from the 12 counters. Mark three groups and explain what 3/4 of this collection means.',
        'Recombine all four groups to check that the whole is still 12.'
      ],
      prompt:
          'How could you show the same fraction using both the paper and the collection?',
      refresher:
          'In 3/4, 3 is the numerator and 4 is the denominator. Three quarters means three of four equal parts, not three objects regardless of the whole.',
      prerequisites: [
        'Counting and equal grouping',
        'Division by a known whole number',
        'Recognising equal parts'
      ],
      example: {
        'kind': 'fraction_of_quantity',
        'values': {'numerator': 3, 'denominator': 4, 'whole': 12},
        'claims': {'group': 3, 'answer': 9}
      }),
  _draft('percentages', 'KS2', 'Percentages',
      explanation:
          'Percent means out of 100. A percentage compares a part with a named whole. 25% is the same proportion as one quarter, so the amount depends on the size of the whole.',
      how: [
        'Name the whole before calculating a percentage of it.',
        'Connect 25% to 25 out of 100 and then to one of four equal parts.',
        'Use equal groups to explain the calculation before introducing a shortcut.'
      ],
      coaching: [
        'What amount represents 100% here?',
        'Can you connect 25% to a fraction you know?',
        'If the whole doubled, what would happen to 25% of it? Why?'
      ],
      misconceptions: [
        'If 25% is treated as 25 objects for every whole, compare a whole of 80 with a whole of 100. A percentage is a proportion, not a fixed amount.',
        'If a 25% discount is confused with the price remaining, separate the amount taken away from the amount left. This example finds the part only.'
      ],
      materials: [
        'Paper and pencil',
        'A drawn collection of 80 dots, arranged in four groups'
      ],
      activity: [
        'Draw four equal groups of 20 dots to represent one whole collection.',
        'Circle one group and label it one quarter or 25% of the whole.',
        'Circle two groups and discuss why that is 50%, without changing the whole.'
      ],
      prompt: 'What stays the same when you rename one quarter as 25%?',
      refresher:
          '100% is one whole. 50% is one half and 25% is one quarter. The percent sign does not specify a unit; use the unit of the original whole.',
      prerequisites: [
        'Equal quarters',
        'Division by 4',
        'Understanding part and whole'
      ],
      example: {
        'kind': 'percentage_of_quantity',
        'values': {'percent': 25, 'whole': 80},
        'claims': {'answer': 20}
      }),
  _draft('ratio_proportion', 'KS3', 'Ratio and proportion',
      explanation:
          'A ratio compares quantities in a stated order. In a 2:3 share, the first quantity has two equal units for every three in the second quantity. There are five units altogether.',
      how: [
        'Name what each side of the ratio represents and keep that order.',
        'Draw two boxes for one share and three boxes for the other, all the same size.',
        'Share the total across all five units before finding each share.'
      ],
      coaching: [
        'Which quantity is named first?',
        'How many equal units are there altogether?',
        'How can we check both the total and the ratio of the two shares?'
      ],
      misconceptions: [
        'If 2:3 is read as two thirds of the whole, distinguish part-to-part from part-to-whole: the first share is two of five total units.',
        'If only one share is scaled, compare both shares with their original units. Multiplying just one side changes the ratio.'
      ],
      materials: [
        '30 dry beans or 30 paper marks',
        'Two labelled areas on paper'
      ],
      activity: [
        'Draw five equal boxes, with two labelled First and three labelled Second.',
        'Place or mark the 30 counters equally across the five boxes.',
        'Collect each labelled share. Check the combined total and explain the simplified ratio.'
      ],
      prompt: 'Why must every box contain the same number?',
      refresher:
          'The colon means compared with. A part-to-part ratio is not automatically a fraction of the total. Equivalent ratios multiply or divide every part by the same nonzero scale factor.',
      prerequisites: [
        'Equal groups',
        'Multiplication and division',
        'Adding ratio parts',
        'Order of quantities'
      ],
      example: {
        'kind': 'ratio_share',
        'values': {'first': 2, 'second': 3, 'total': 30},
        'claims': {'unit': 6, 'firstShare': 12, 'secondShare': 18}
      }),
  _draft('algebra', 'KS3', 'Introductory algebra',
      explanation:
          'A letter can stand for an unknown number. An equation says two expressions have the same value. Solving means finding a value that makes the statement true, while keeping both sides equal.',
      how: [
        'Say what the letter means: one unknown number, with the same value each time.',
        'Explain that 3x means 3 × x. If x = 5, then 3x = 15; it is not the two-digit number 35.',
        'To solve 3x + 4 = 19, first subtract 4 from both sides to undo the addition, then divide both sides by 3 to undo the multiplication. Check the result in the original equation.'
      ],
      coaching: [
        'What does the equals sign tell us?',
        'What operation could we undo first while keeping both sides equal?',
        'How can substitution check the answer independently?'
      ],
      misconceptions: [
        'If a number is changed on only one side, compare both sides before and after. An equivalent equation applies the same valid operation to both sides.',
        'If 3x + 4 is treated as 7x, try x = 2: 3 × 2 + 4 = 10, while 7 × 2 = 14. A constant is not the same as copies of x.'
      ],
      materials: [
        'Paper and pencil',
        'Three identical drawn bags, each hiding the same unknown number of counters',
        '23 counters or paper marks: 4 for the left side and 19 for the right side'
      ],
      activity: [
        'Draw a line down the middle of the paper. On the left, put three identical bags and 4 counters to show 3x + 4. On the right, put 19 counters to show 19.',
        'Remove 4 counters from each side. The three bags on the left now balance 15 counters on the right.',
        'Share the 15 counters equally among the three bags. Check your answer in the original equation: 3 × (counters in one bag) + 4 should equal 19.'
      ],
      prompt: 'Which change keeps the two totals equal, and why?',
      refresher:
          'A coefficient multiplies a letter. An inverse operation undoes an operation: subtraction undoes addition, and division by a nonzero number undoes multiplication by it.',
      prerequisites: [
        'Meaning of equality',
        'Multiplication and division facts',
        'Subtracting whole numbers',
        'Letters representing numbers'
      ],
      example: {
        'kind': 'linear_equation',
        'values': {'a': 3, 'b': 4, 'c': 19},
        'claims': {'remaining': 15, 'answer': 5}
      }),
  _draft('geometry_measures', 'KS2', 'Geometry and measurement',
      explanation:
          'Perimeter measures the distance around a boundary. Area measures the surface inside it. A rectangle can be covered by rows of equal unit squares, with no gaps or overlaps.',
      how: [
        'Trace the edge to introduce perimeter, then shade the inside to introduce area.',
        'Count unit squares in rows to explain why a rectangle uses length times width for area.',
        'Keep units attached: centimetres for boundary length and square centimetres for area. This is a rectangle refresher, not the whole geometry topic.'
      ],
      coaching: [
        'Are we measuring around the shape or covering its inside?',
        'What does one square centimetre look like?',
        'Can you check the perimeter by adding all four sides?'
      ],
      misconceptions: [
        'If area and perimeter are confused, trace the boundary and then count the inside squares. They measure different things and use different units.',
        'If changing a rectangle while keeping its perimeter is assumed to keep its area, compare a 6 by 4 rectangle with a 7 by 3 rectangle. Both perimeters are 20 cm; their areas are 24 and 21 cm².'
      ],
      materials: [
        'Squared paper, or a ruler and pencil',
        'A flat surface for drawing'
      ],
      activity: [
        'Draw a rectangle 6 squares long and 4 squares wide. State that each drawn square represents a 1 cm by 1 cm unit square.',
        'Count all the squares inside, then count the unit lengths around the edge.',
        'Draw a 7 by 3 rectangle. Compare its boundary length and inside-square count with the first rectangle.'
      ],
      prompt: 'Can two rectangles have the same perimeter but different areas?',
      refresher:
          'A square centimetre is the area of a 1 cm by 1 cm square. Rectangle area is length × width; perimeter adds all four sides. These formulas do not apply unchanged to every shape.',
      prerequisites: [
        'Counting squares and lengths',
        'Multiplication as rows and columns',
        'Recognising a rectangle',
        'Consistent units'
      ],
      example: {
        'kind': 'rectangle_measurement',
        'values': {'length': 6, 'width': 4},
        'claims': {'area': 24, 'perimeter': 20}
      }),
]);

ParentMathsHelp _draft(
  String topic,
  String stage,
  String title, {
  required String explanation,
  required List<String> how,
  required List<String> coaching,
  required List<String> misconceptions,
  required List<String> materials,
  required List<String> activity,
  required String prompt,
  required String refresher,
  required List<String> prerequisites,
  required Map<String, Object?> example,
}) =>
    ParentMathsHelp.fromJson({
      'schemaVersion': ParentMathsHelp.schema,
      'id': 'MI.PARENT05.${topic.toUpperCase()}.V1',
      'topicId': topic,
      'stageId': stage,
      'title': title,
      'explanation': explanation,
      'howToExplain': how,
      'coaching': coaching,
      'misconceptions': misconceptions,
      'homeActivity': {
        'materials': materials,
        'steps': activity,
        'prompt': prompt,
        'boundary':
            'Optional shared exploration. Pause, skip or stop if you choose. No score, completion or learner attempt is recorded.'
      },
      'refresher': refresher,
      'prerequisites': prerequisites,
      'provenance': {
        'origin': 'original_authored',
        'reference': 'MI-PARENT-05',
        'privateBookTextIncluded': false
      },
      'verification': {
        'status': example['kind'] == 'rectangle_measurement'
            ? 'independent_arithmetic_only_review_pending'
            : 'exact_checks_passed',
        'method': ParentHelpExample.fromJson(example).method,
        'scope': 'worked_example_only'
      },
      'educatorReview': 'pending',
      'stageReview': 'pending',
      'distribution': 'development_only',
      'objectiveIds': <String>[],
      'example': example,
    });

/// V1 is a five-topic pilot: duplicate or missing identities fail closed.
List<ParentMathsHelp> validateParentHelpCatalog(List<ParentMathsHelp> guides) {
  if (guides.length != 5 ||
      guides.map((g) => g.id).toSet().length != 5 ||
      guides.map((g) => g.topicId).toSet().length != 5) {
    throw const FormatException('The five unique pilot guides are required');
  }
  return List.unmodifiable(guides);
}
