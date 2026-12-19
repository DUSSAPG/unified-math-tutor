// MI-PARENT-09B: synthetic lab fixtures for the parent no-guide states
// (completed KS3 coordinates lesson; unfinished KS3 algebra sequences and
// simplify/substitute practice). Fixtures only: no content bank or
// recommendation-rule change.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unified_math_tutor/core/config/build_flags.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_lab_storage.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_maths_help.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_progress.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_support.dart';
import 'package:unified_math_tutor/main_parent_intelligence_lab.dart';
import 'package:unified_math_tutor/services/continue_learning_service.dart';
import 'package:unified_math_tutor/services/lesson_progress_service.dart';
import 'package:unified_math_tutor/services/local_account_scope_token_store.dart';
import 'parent_maths_help_screen_test.dart' as help;

const cy = 'synthetic-p09b_cy';
const dee = 'synthetic-p09b_dee';
const eve = 'synthetic-p09b_eve';
const ada = 'parent03_ada';
const ben = 'parent03_ben';

Map<String, Object> stored(SharedPreferences p) =>
    {for (final k in p.getKeys()) k: p.get(k)!};

void resetServices() {
  LessonProgressService.instance.resetForTests();
  ContinueLearningService.instance.resetForTests();
  LocalAccountScopeTokenStore.instance.resetForTests();
}

/// KS3 pack rows by id, read from the asset file (not the app loader).
Map<String, Map<String, dynamic>> ks3Rows() => {
      for (final line
          in File('assets/packs/en-GB/KS3_bank_ok_10000.jsonl').readAsLinesSync())
        if (line.trim().isNotEmpty)
          (jsonDecode(line) as Map<String, dynamic>)['id'] as String:
              jsonDecode(line) as Map<String, dynamic>
    };

/// Expected no-guide outcome for each additional synthetic owner.
const expectations = {
  cy: (topic: 'geometry_measures', state: ParentEvidenceState.unsupported),
  dee: (topic: 'algebra', state: ParentEvidenceState.unsupported),
  eve: (topic: 'algebra', state: ParentEvidenceState.unsupported),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    resetServices();
  });
  tearDown(resetServices);

  test('fresh store: v2 marker, five synthetic owners, exact key namespace',
      () async {
    await ParentLabStorage().prepare(nativePackageName: parentLabAppId);
    final p = await SharedPreferences.getInstance();
    expect(p.getString(parentLabMarker), 'v2.ready');
    expect(jsonDecode(p.getString('learner_profiles')!),
        parentLabAllProfiles.map((e) => e.toJson()).toList());
    expect(p.getString('active_learner_id'), ada);
    expect(p.getString('onboarding_child_name'), 'Ada (synthetic)');
    for (final id in [cy, dee, eve]) {
      expect(isParentSupportSyntheticProfile(id), isTrue,
          reason: 'existing synthetic convention; no rule change');
    }
    expect(p.getKeys().where((k) => k.contains('p09b')).toSet(), {
      'lesson_evidence_v1_learner:$cy',
      'continue_learning_checkpoint_v1_learner:$dee',
      'continue_learning_checkpoint_v1_learner:$eve',
    });
  });

  test('records are owner-scoped: each new learner sees only their fixture',
      () async {
    await ParentLabStorage().prepare(nativePackageName: parentLabAppId);
    final source = LocalParentProgressSource();
    final counts = {
      for (final id in [ada, ben, cy, dee, eve])
        id: await source.load(id)
    };
    List<int> c(ParentProgressSnapshot s) =>
        [s.completedSessions, s.answered, s.correct];
    expect(c(counts[ada]!), [2, 5, 3]);
    expect(c(counts[ben]!), [0, 1, 0]);
    expect(c(counts[cy]!), [1, 2, 1]);
    expect(c(counts[dee]!), [0, 0, 0]);
    expect(c(counts[eve]!), [0, 0, 0]);
    expect(counts[cy]!.unfinished, isNull);
    expect(counts[ada]!.unfinished, isNull);
    final rows = ks3Rows();
    for (final (id, sub) in [
      (dee, 'sequences_linear'),
      (eve, 'algebra_simplify_substitute')
    ]) {
      final u = counts[id]!.unfinished!;
      expect(u.learnerScopeId, 'learner:$id');
      expect([u.currentStep, u.totalSteps], [1, 3]);
      expect(u.curriculumLevel, 'KS3');
      expect(u.topicId, 'algebra');
      final ids = (u.restorationPayload['questionIds'] as List).cast<String>();
      expect(ids.toSet(), hasLength(3));
      for (final q in ids) {
        expect(rows[q]!['subtopicId'], sub, reason: q);
        expect(rows[q]!['topicId'], 'algebra');
      }
    }
    // Ben's checkpoint is still his own and still ratio.
    expect(counts[ben]!.unfinished!.topicId, 'ratio_proportion');
  });

  test(
      'v1.ready store is extended additively: every existing key is unchanged',
      () async {
    // Build an exact v1 store: fresh v2 seed with the extension removed.
    await ParentLabStorage().prepare(nativePackageName: parentLabAppId);
    final p = await SharedPreferences.getInstance();
    for (final k in p.getKeys().where((k) => k.contains('p09b')).toList()) {
      await p.remove(k);
    }
    await p.setString('learner_profiles',
        jsonEncode(parentLabProfiles.map((e) => e.toJson()).toList()));
    await p.setString(parentLabMarker, 'v1.ready');
    await p.setString('parent_tools_pin_hash', 'synthetic-hash-preserved');
    await p.setString('active_learner_id', ben);
    await p.setString('onboarding_child_name', 'Ben (synthetic)');
    final v1 = stored(p);
    resetServices();

    await ParentLabStorage().prepare(nativePackageName: parentLabAppId);
    final v2 = stored(p);
    final changed = {
      for (final k in v1.keys)
        if (v1[k] != v2[k]) k
    };
    expect(changed, {'learner_profiles', parentLabMarker});
    expect(v2[parentLabMarker], 'v2.ready');
    expect(v2.keys.toSet().difference(v1.keys.toSet()), {
      'lesson_evidence_v1_learner:$cy',
      'continue_learning_checkpoint_v1_learner:$dee',
      'continue_learning_checkpoint_v1_learner:$eve',
    });
    // Restart after the extension never re-extends or rewrites.
    resetServices();
    await ParentLabStorage().prepare(nativePackageName: parentLabAppId);
    expect(stored(p), v2);
  });

  test('invalid v1 store is refused and preserved, never extended', () async {
    await ParentLabStorage().prepare(nativePackageName: parentLabAppId);
    final p = await SharedPreferences.getInstance();
    for (final k in p.getKeys().where((k) => k.contains('p09b')).toList()) {
      await p.remove(k);
    }
    await p.setString(parentLabMarker, 'v1.ready');
    // Roster still lists five owners: not a genuine v1 store.
    final before = stored(p);
    resetServices();
    await expectLater(
        ParentLabStorage().prepare(nativePackageName: parentLabAppId),
        throwsStateError);
    expect(stored(p), before);
  });

  for (final state in ['v2.preparing', 'v2.extending', 'v3.ready']) {
    test('interrupted/future marker $state is refused without changes',
        () async {
      SharedPreferences.setMockInitialValues(
          {parentLabMarker: state, 'sentinel': 'preserve'});
      await expectLater(
          ParentLabStorage().prepare(nativePackageName: parentLabAppId),
          throwsStateError);
      final p = await SharedPreferences.getInstance();
      expect(stored(p), {parentLabMarker: state, 'sentinel': 'preserve'});
    });
  }

  if (BuildFlags.parentIntelligencePilot) {
    test(
        'no-guide owners: truthful topic and stage, no guide, records unchanged',
        () async {
      await ParentLabStorage().prepare(nativePackageName: parentLabAppId);
      final p = await SharedPreferences.getInstance();
      final before = stored(p);
      final source = LocalParentProgressSource();
      for (final MapEntry(key: id, value: want) in expectations.entries) {
        final s = (await source.load(id)).support!;
        expect(s.learnerId, id);
        expect(s.state, want.state, reason: id);
        expect(s.guideId, isNull, reason: id);
        expect(s.topicId, want.topic, reason: id);
        expect(s.stageId, 'KS3', reason: id);
      }
      expect((await source.load(cy)).support!.source, 'lesson_evidence_v1');
      expect((await source.load(dee)).support!.explanation,
          contains('does not teach'));
      expect((await source.load(eve)).support!.explanation,
          contains('does not teach'));
      // Positive control on the same build: Ben still matches the ratio guide.
      expect((await source.load(ben)).support!.guideId,
          'MI.PARENT05.RATIO_PROPORTION.V1');
      expect(stored(p), before);
    });
  }

  if (BuildFlags.parentAndroidLab) {
    for (final id in [cy, dee, eve]) {
      final name = parentLabAllProfiles.singleWhere((e) => e.id == id).name;
      testWidgets('lab workspace: $name shows recorded topic, no guide or link',
          (t) async {
        await t.runAsync(() async {
          await ParentLabStorage().prepare(nativePackageName: parentLabAppId);
          // Warm real-asset caches outside fake async.
          final source = LocalParentProgressSource();
          for (final e in parentLabAllProfiles) {
            await source.load(e.id);
          }
        });
        await t.pumpWidget(const ParentIntelligenceLabApp());
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextField), '1234');
        await t.ensureVisible(find.byKey(const Key('labPinAction')));
        await t.tap(find.byKey(const Key('labPinAction')));
        await t.pumpAndSettle();
        final p = await SharedPreferences.getInstance();
        final before = stored(p);
        await help.chooseLearner(t, name);
        final recorded = find.byKey(const Key('parentSupportRecordedTopic'));
        // The real local load completes on real time; wait boundedly for it.
        for (var i = 0; i < 100 && recorded.evaluate().isEmpty; i++) {
          await t.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 50)));
          await t.pump(const Duration(milliseconds: 50));
        }
        expect(recorded, findsOneWidget, reason: 'support card loaded');
        await t.pumpAndSettle();
        await help.reveal(t, recorded);
        expect(
            t.widget<Text>(recorded).data,
            'Recorded topic: ${parentTopicLabel(expectations[id]!.topic)} · '
            '${parentStageLabel('KS3')}');
        expect(find.byKey(const Key('parentSupportOpenGuide')), findsNothing);
        expect(
            find.byWidgetPredicate((w) =>
                w.key is ValueKey<String> &&
                (w.key as ValueKey<String>).value.startsWith('parentHelpLink:')),
            findsNothing);
        expect(find.textContaining('Guide opened from'), findsNothing);
        // Back leaves the overview to the lab home; records unchanged.
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        t
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .jumpTo(0);
        await t.pump();
        expect(find.text('Synthetic profiles and disposable data only'),
            findsOneWidget);
        expect(stored(p), before);
      });
    }
  }
}
