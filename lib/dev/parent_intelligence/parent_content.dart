/// Original MI-PARENT-01 concepts only. No private book text or objective maps.
/// Editorial adaptations below are separate pending MI-PARENT-02 drafts.
class ParentGuidance {
  const ParentGuidance(this.id, this.title, this.prompt, this.boundary);
  final String id;
  final String title;
  final String prompt;
  final String boundary;
}

const parentGuidance = [
  ParentGuidance(
      'MI.PARENT01.COACH.01',
      'Help without giving the answer',
      'Ask: What is the question asking? What could you try first? '
          'Offer the next permitted hint only if your child chooses it.',
      'Do not open a hidden answer or assume why an answer was incorrect.'),
  ParentGuidance(
      'MI.PARENT01.COACH.02',
      'Encourage reasoning',
      'Ask your child to explain a step in their own words. If a method is '
          'unfamiliar, say: Let us name the word and ask your teacher about it.',
      'You do not need to pretend to know the method. Do not replace it '
          'with an unreviewed shortcut.'),
  ParentGuidance(
      'MI.PARENT01.COACH.03',
      'Discuss a mistake together',
      'Ask: Which step would you like to look at together? Would a drawing '
          'help, or would you prefer a pause?',
      'An incorrect answer does not tell us why it happened. '
          'A pause or a decision to stop is a valid choice.'),
  ParentGuidance(
      'MI.PARENT01.COACH.04',
      'Choose a manageable routine',
      'Choose one short task together and a time that suits your family. '
          'Afterwards, ask what your child would like to revisit.',
      'A plan is not a prediction. Missing a planned activity is not failure.'),
  ParentGuidance(
      'MI.PARENT02.COACH.PROGRESS',
      'Notice what was actually done',
      'Invite your child to describe a step they tried or checked. '
          'A recorded session or answer can be a conversation starter.',
      'Completing a session is not mastery. A correct answer does not prove '
          'an explanation, confidence or future attainment.'),
];

class ParentHomeActivity {
  const ParentHomeActivity(this.id, this.title, this.concept, this.materials,
      this.steps, this.prompt, this.verification);
  final String id;
  final String title;
  final String concept;
  final String materials;
  final List<String> steps;
  final String prompt;
  final String verification;
}

const parentHomeActivities = [
  ParentHomeActivity(
      'MI.PARENT01.HOME.01',
      'Equal-strip comparisons',
      'Equal fractions and the same whole',
      'Paper and a pencil',
      [
        'Draw two equal-length strips.',
        'Split one into two equal parts and the other into four equal parts.',
        'Shade one half and two quarters. Compare the shaded lengths.'
      ],
      'Why do the shaded lengths match?',
      'Check that both wholes are equal and parts within each strip are '
          'equal. Verify 1/2 = 2/4 exactly; this is not a fraction assessment.'),
  ParentHomeActivity(
      'MI.PARENT01.HOME.02',
      'A pretend price change',
      'Percentages as parts per hundred',
      'Paper and a pencil; no purchase',
      [
        'Write a make-believe ticket price of £20.',
        'Discuss a 10% reduction: one tenth of £20 is £2.',
        'Subtract the £2 reduction to leave £18.'
      ],
      'Which number is the saving, and which is the price afterwards?',
      'Verify 10/100 × 20 = 2 and 20 − 2 = 18. Distinguish rate, '
          'saving and final amount; this is one benchmark example only.'),
  ParentHomeActivity(
      'MI.PARENT01.HOME.03',
      'Two-category drawing groups',
      'Part-to-part ratio and part-to-whole fraction',
      'Paper and a pencil; label groups A and B',
      [
        'Draw two A marks and three B marks as one group.',
        'Draw a second identical group: four A and six B marks in total.',
        'Compare the 2:3 ratio with A marks as 2/5 of the whole.'
      ],
      'Why is the fraction of A marks 2/5 rather than 2/3?',
      'Verify 4 + 6 = 10, 4:6 = 2:3 and 4/10 = 2/5. '
          'Keep categories labelled without relying on colour.'),
  ParentHomeActivity(
      'MI.PARENT01.HOME.04',
      'Equal groups on a balance drawing',
      'Equality and inverse operations',
      'Paper and a pencil',
      [
        'Draw two equal unknown groups and three singles balancing eleven singles.',
        'Remove three singles from each side: two groups balance eight.',
        'Split each side equally into two: one group has four. Check 2 × 4 + 3 = 11.'
      ],
      'Why must the same operation be applied to both sides?',
      'Verify the exact root of 2x + 3 = 11 is 4 and substitute it back. '
          'The drawing does not measure physical weight or assess mastery.'),
  ParentHomeActivity(
      'MI.PARENT01.HOME.05',
      'A quarter-turn corner',
      'A right angle and quarter turn',
      'Paper and a pencil',
      [
        'Draw an arrow from a point as the starting direction.',
        'Draw a perpendicular arrow from the same point.',
        'Show a quarter turn between the arrows and compare with a square corner.'
      ],
      'What stays the same when the drawing is turned on the page?',
      'Verify 360° / 4 = 90°. Both arrows need the same vertex. '
          'The sketch is not an exact angle measurement or geometry assessment.'),
];
