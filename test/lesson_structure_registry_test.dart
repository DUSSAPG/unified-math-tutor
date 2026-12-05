import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/models/lesson/lesson_assessment.dart';
import 'package:unified_math_tutor/models/lesson/reasoning_structure.dart';

import 'support/lesson_fixture.dart';

/// The reasoning-structure registry (D-1) and the policy-3 audit rules
/// (contract 10.2) over the real pack. Known content defects found in the
/// LC-2 review are listed explicitly; this task does not change questions.
const _objectives = [
  'ks3_ratio.notation',
  'ks3_ratio.simplify',
  'ks3_ratio.equivalent',
  'ks3_ratio.share',
];

/// The engineering-approved D-1 mapping (pending educational review).
const _mapping = {
  'notation_01': 'order_from_counts',
  'notation_02': 'order_from_counts',
  'notation_03': 'part_part_to_fraction',
  'notation_04': 'form_part_whole',
  'notation_05': 'form_part_whole',
  'notation_06': 'part_whole_to_part_part',
  'simplify_01': 'hcf_divide',
  'simplify_02': 'hcf_divide',
  'simplify_03': 'hcf_divide',
  'simplify_04': 'units_then_simplify',
  'simplify_05': 'units_then_simplify',
  'simplify_06': 'identify_simplest',
  'equivalent_01': 'identify_equivalent',
  'equivalent_02': 'scale_up_missing',
  'equivalent_03': 'scale_up_missing',
  'equivalent_04': 'scale_down_missing',
  'equivalent_05': 'simplify_then_scale',
  'equivalent_06': 'scale_up_missing',
  'share_01': 'part_part_share',
  'share_02': 'part_part_share',
  'share_03': 'total_from_one_share',
  'share_04': 'total_from_difference',
  'share_05': 'part_whole_share',
  'share_06': 'part_whole_share',
  // LC-2R.B: authored variants of the same 15 structures (no new structure).
  'notation_07': 'order_from_counts',
  'notation_08': 'order_from_counts',
  'notation_09': 'form_part_whole',
  'notation_10': 'form_part_whole',
  'notation_11': 'part_part_to_fraction',
  'notation_12': 'part_part_to_fraction',
  'notation_13': 'part_part_to_fraction',
  'notation_14': 'part_whole_to_part_part',
  'notation_15': 'part_whole_to_part_part',
  'notation_16': 'part_whole_to_part_part',
  'simplify_07': 'hcf_divide',
  'simplify_08': 'hcf_divide',
  'simplify_09': 'units_then_simplify',
  'simplify_10': 'units_then_simplify',
  'simplify_11': 'units_then_simplify',
  'simplify_12': 'identify_simplest',
  'simplify_13': 'identify_simplest',
  'simplify_14': 'identify_simplest',
  'equivalent_07': 'identify_equivalent',
  'equivalent_08': 'identify_equivalent',
  'equivalent_09': 'identify_equivalent',
  'equivalent_10': 'scale_up_missing',
  'equivalent_11': 'scale_down_missing',
  'equivalent_12': 'scale_down_missing',
  'equivalent_13': 'scale_down_missing',
  'equivalent_14': 'simplify_then_scale',
  'equivalent_15': 'simplify_then_scale',
  'equivalent_16': 'simplify_then_scale',
  'share_07': 'part_part_share',
  'share_08': 'part_part_share',
  'share_09': 'part_whole_share',
  'share_10': 'part_whole_share',
  'share_11': 'total_from_one_share',
  'share_12': 'total_from_one_share',
  'share_13': 'total_from_one_share',
  'share_14': 'total_from_difference',
  'share_15': 'total_from_difference',
  'share_16': 'total_from_difference',
};

/// Structures whose method is recognition among given options, where a
/// typed answer would not test the method (contract 10.4): multiple choice
/// only is allowed. Everything else needs at least one typed variant.
const _choiceOnly = {
  'identify_simplest',
  'identify_equivalent',
  // A typed fraction answer format does not exist yet (LC-2R.B report).
  'part_part_to_fraction',
};

Map<String, dynamic> _copy(Map<String, dynamic> m) =>
    jsonDecode(jsonEncode(m)) as Map<String, dynamic>;

void main() {
  late Lesson base;
  late Lesson lesson;
  late LessonAssessmentPack pack;
  late Map<String, dynamic> registryJson;
  late Map<String, dynamic> structure;
  late Map<String, dynamic> text;
  late ReasoningStructureRegistry registry;

  setUpAll(() {
    base = bindRatioLessonOnly();
    lesson = bindRatioLesson();
    pack = lesson.assessment!;
    registryJson = readJson(ratioRegistryAsset);
    registry = bindRatioRegistry(base);
    structure = readJson('assets/lessons/$ratioPackId.json');
    text = readJson('assets/lessons/$ratioPackId.en-GB.json');
  });

  group('registry', () {
    test('15 structures, every objective has at least 3, all pending review',
        () {
      expect(registry.structures, hasLength(15));
      expect(registry.reviewStatus, 'pending_educational_review');
      for (final o in _objectives) {
        expect(registry.forObjective(o).length, greaterThanOrEqualTo(3),
            reason: o);
      }
      for (final s in registryJson['structures'] as List) {
        expect((s as Map)['reviewStatus'], 'pending_educational_review');
      }
    });

    test('part:part and part:whole sharing are recorded as different methods',
        () {
      expect(
          registry.structure('ks3_ratio.share.part_whole_share')!.notTheSameAs,
          ['ks3_ratio.share.part_part_share']);
    });

    void expectRegistryError(void Function(Map<String, dynamic>) mutate) {
      final j = _copy(registryJson);
      mutate(j);
      expect(() => ReasoningStructureRegistry.bind(j, _objectives.toSet()),
          throwsFormatException);
    }

    Map<String, dynamic> first(Map<String, dynamic> j) =>
        (j['structures'] as List).first as Map<String, dynamic>;

    test('bind fails loudly', () {
      expectRegistryError((j) => j['registryVersion'] = 0);
      expectRegistryError((j) => j['representations'] = ['hologram']);
      expectRegistryError((j) => j['structures'] = []);
      expectRegistryError((j) => first(j)['objectiveId'] = 'ks3_ratio.nope');
      expectRegistryError(
          (j) => first(j)['structureId'] = 'ks3_ratio.simplify.order');
      expectRegistryError(
          (j) => (j['structures'] as List).add(_copy(first(j))));
      expectRegistryError((j) => first(j)['method'] = ' ');
      expectRegistryError((j) => first(j)['requiredSteps'] = []);
      expectRegistryError((j) => first(j)['notTheSameAs'] = ['ks3_ratio.x']);
      expectRegistryError((j) => j.remove('reviewStatus'));
    });
  });

  group('audit rules on the real pack', () {
    test('D-1: the approved item-to-structure mapping', () {
      for (final i in pack.items) {
        final short = i.id.split('.').last;
        expect(i.structureId, '${i.objectiveId}.${_mapping[short]}',
            reason: short);
        expect(i.status, LessonItemStatus.active);
        expect(lessonItemRepresentations, contains(i.representation));
      }
      expect(pack.items, hasLength(_mapping.length));
    });

    test(
        'A1/A2: every structure exists under the item objective and its '
        'steps appear, in order, in the item reasoning', () {
      for (final i in pack.items) {
        final s = registry.structure(i.structureId!)!;
        expect(s.objectiveId, i.objectiveId, reason: i.id);
        expect(s.isSatisfiedBy(i.reasoning), isTrue, reason: i.id);
      }
    });

    test('A3: same check kind, keys and reasoning means the same structure',
        () {
      final bySignature = <String, Set<String>>{};
      for (final i in pack.items) {
        final keys = i.check.keys.toList()..sort();
        final signature =
            '${i.check['kind']}|${keys.join(',')}|${i.reasoning.join(',')}';
        (bySignature[signature] ??= {}).add(i.structureId!);
      }
      for (final e in bySignature.entries) {
        expect(e.value, hasLength(1), reason: e.key);
      }
    });

    test('A4: every key is the generated value and belongs to one item', () {
      for (final i in pack.items) {
        expect(i.exposureKey,
            lessonExposureKey(i.check, [for (final o in i.options) o.value]),
            reason: i.id);
      }
      expect(pack.items.map((i) => i.exposureKey).toSet(),
          hasLength(pack.items.length));
    });

    test(
        'A5: variants of a structure have different answers and different '
        'numbers (R-7 fixed in LC-2R.B)', () {
      final collisions = <String>[];
      final byStructure = <String, List<LessonAssessmentItem>>{};
      for (final i in pack.items) {
        (byStructure[i.structureId!] ??= []).add(i);
      }
      String numbers(LessonAssessmentItem i) => {
            for (final e in i.check.entries)
              if (e.key != 'kind' && e.key != 'currency') e.key: e.value,
          }.toString();
      for (final items in byStructure.values) {
        for (var a = 0; a < items.length; a++) {
          for (var b = a + 1; b < items.length; b++) {
            final x = items[a], y = items[b];
            final sameAnswer = x.answerValue == y.answerValue;
            final sameNumbers = x.check['kind'] == y.check['kind'] &&
                x.check['kind'] != 'identify_simplest' &&
                numbers(x) == numbers(y);
            if (sameAnswer || sameNumbers) {
              collisions.add('${x.id.split('.').last}='
                  '${y.id.split('.').last}');
            }
          }
        }
      }
      expect(collisions, isEmpty);
    });

    test(
        'A6: no answer equals its own scale factor or one part (R-1 fixed '
        'in LC-2R.B)', () {
      final flagged = <String>[];
      for (final i in pack.items) {
        final c = i.check;
        final answer = i.answerValue;
        final intermediates = <int>{};
        switch (c['kind']) {
          case 'missing_value':
            var ratio = (c['ratio'] as List).cast<int>();
            if (c['method'] == 'simplify_then_scale') {
              final g = greatestCommonDivisor(ratio[0], ratio[1]);
              ratio = [ratio[0] ~/ g, ratio[1] ~/ g];
            }
            final known = ratio[c['knownIndex'] as int];
            final value = c['knownValue'] as int;
            intermediates.add(value > known ? value ~/ known : known ~/ value);
          case 'share_part_part':
            final ratio = (c['ratio'] as List).cast<int>();
            intermediates.add((c['total'] as int) ~/ (ratio[0] + ratio[1]));
          case 'share_part_whole':
            final pw = (c['partWhole'] as List).cast<int>();
            intermediates.add((c['total'] as int) ~/ pw[1]);
          case 'share_from_one_share':
            final ratio = (c['ratio'] as List).cast<int>();
            intermediates
                .add((c['knownValue'] as int) ~/ ratio[c['knownIndex'] as int]);
          case 'share_from_difference':
            final ratio = (c['ratio'] as List).cast<int>();
            intermediates
                .add((c['difference'] as int) ~/ (ratio[1] - ratio[0]).abs());
        }
        if (intermediates.map((v) => '$v').contains(answer)) {
          flagged.add(i.id.split('.').last);
        }
      }
      expect(flagged, isEmpty);
    });

    test(
        'A7: every structure meets the reference-implementation pool '
        'minimums (D-10, contract 10.4)', () {
      for (final o in _objectives) {
        final structures = registry.forObjective(o);
        // Minimum 3 (T1 reachable). 4 is recommended; simplifying has 3
        // registry structures (an open educator-review item, not a defect).
        expect(structures.length, greaterThanOrEqualTo(3), reason: o);
        var typedStructures = 0;
        for (final s in structures) {
          final items = pack.items
              .where((i) => i.structureId == s.structureId && i.isActive)
              .toList();
          final short = s.structureId.split('.').last;
          // One first try plus at least two recovery opportunities.
          expect(items.length, greaterThanOrEqualTo(3), reason: short);
          final typed = items.where((i) => i.format.isConstructedResponse);
          final choice = items.where((i) => !i.format.isConstructedResponse);
          if (_choiceOnly.contains(short)) {
            expect(typed, isEmpty, reason: short);
            // Recovery by choice needs two consecutive correct answers
            // after a miss: a first try plus two more.
            expect(choice.length, greaterThanOrEqualTo(3), reason: short);
          } else {
            expect(typed.length, greaterThanOrEqualTo(2),
                reason: '$short: a typed first try and a typed recovery');
            expect(choice, isNotEmpty, reason: short);
            typedStructures++;
          }
          // Contexts vary within a structure (not one story re-numbered).
          final contexts = items.map((i) => i.contextTag).toSet();
          expect(contexts.length, greaterThanOrEqualTo(2), reason: short);
        }
        expect(typedStructures, greaterThanOrEqualTo(2),
            reason: '$o: choice-only structures need typed ones beside them');
      }
    });
  });

  group('pack bind fails loudly under policy 3', () {
    void expectBindError(
        void Function(Map<String, dynamic> s, Map<String, dynamic> t) mutate,
        {bool withRegistry = true}) {
      final s = _copy(structure), t = _copy(text);
      mutate(s, t);
      expect(
          () => LessonAssessmentPack.bind(s, t, base,
              registry: withRegistry ? registry : null),
          throwsFormatException);
    }

    test('no registry', () => expectBindError((s, t) {}, withRegistry: false));
    test('unknown policy version',
        () => expectBindError((s, t) => s['evidencePolicy']['version'] = 9));
    test('A1: unknown structure', () {
      expectBindError(
          (s, t) => packItem(s, 'share_01')['structureId'] = 'ks3_ratio.x');
    });
    test('A1: a structure of another objective', () {
      expectBindError((s, t) => packItem(s, 'share_01')['structureId'] =
          'ks3_ratio.simplify.hcf_divide');
    });
    test('A2: reasoning without the required steps', () {
      // Same steps, wrong order (difficulty still matches three steps).
      expectBindError((s, t) => packItem(s, 'share_01')['reasoning'] = [
            'multiply_part',
            'find_one_part',
            'add_parts'
          ]);
    });
    test('A4: a hand-typed exposure key', () {
      expectBindError(
          (s, t) => packItem(s, 'share_01')['exposureKey'] = 'share:45');
    });
    test('A4: two items with the same check and options', () {
      expectBindError((s, t) {
        final a = packItem(s, 'simplify_02'), b = packItem(s, 'simplify_03');
        b['check'] = a['check'];
        b['exposureKey'] = a['exposureKey'];
      });
    });
    test('missing exposure key or representation', () {
      expectBindError((s, t) => packItem(s, 'share_01').remove('exposureKey'));
      expectBindError(
          (s, t) => packItem(s, 'share_01').remove('representation'));
      expectBindError(
          (s, t) => packItem(s, 'share_01')['representation'] = 'hologram');
    });
    test('a retired item needs a reason', () {
      expectBindError((s, t) => packItem(s, 'share_01')['status'] = 'retired');
      expectBindError((s, t) => packItem(s, 'share_01')['status'] = 'paused');
    });
    test('unknown external evidence status', () {
      expectBindError(
          (s, t) => (s['externalEvidence'] as List).first['status'] = 'maybe');
    });
  });

  test('Ratio Foundations is excluded with its re-entry conditions', () {
    final m = pack.externalEvidence.single;
    expect(m.status, LessonExternalEvidenceStatus.excluded);
    expect(m.reentryConditions, [
      'hint_exposure_recorded',
      'answer_reveal_exposure_recorded',
      'stable_question_identity',
      'independent_reasoning_demonstrated',
    ]);
  });

  test('a pack without a declaration is policy 2 and needs no registry', () {
    final s = _copy(structure)
      ..remove('evidencePolicy')
      ..remove('structureRegistry');
    final p = LessonAssessmentPack.bind(s, _copy(text), base);
    expect(p.evidencePolicyVersion, 2);
    expect(p.structureRegistry, isNull);
    expect(base.withAssessment(p).evidencePolicyVersion, 2);
  });

  group('legacy bank evidence role (D-7)', () {
    Map<String, dynamic> lessonStructure() =>
        readJson('assets/lessons/$ratioLessonId.json');
    Map<String, dynamic> lessonText() =>
        readJson('assets/lessons/$ratioLessonId.en-GB.json');

    test('the shipped bank is practice only, for unresolved provenance', () {
      expect(base.practice!.evidenceRole, LessonEvidenceRole.practiceOnly);
      expect(base.practice!.evidenceRoleReason, 'provenance_unresolved_c6');
    });

    test('absent means assessment (LC-1/LC-2 assets); unknown fails', () {
      final s = lessonStructure();
      (s['practice'] as Map).remove('evidenceRole');
      expect(Lesson.bind(s, lessonText()).practice!.evidenceRole,
          LessonEvidenceRole.assessment);
      (s['practice'] as Map)['evidenceRole'] = 'maybe';
      expect(() => Lesson.bind(s, lessonText()), throwsFormatException);
    });

    test('a lesson without a pack uses policy 1', () {
      expect(base.evidencePolicyVersion, 1);
    });
  });
}
