import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/continue_learning_checkpoint.dart';
import '../../services/learner_profiles_service.dart';
import '../../services/learner_scope_resolver.dart';
import '../../services/lesson_progress_service.dart';
import '../../services/lesson_catalog_service.dart';
import '../../services/jsonl_pack_loader.dart';
import '../../services/pack_registry_service.dart';
import 'dart:ui' show Locale;
import '../../services/local_preferences_service.dart';
import '../../services/onboarding_profile_service.dart';

const parentLabAppId = 'com.quantumlab.mathtutor.gb.parentlab03';
const parentLabMarker = 'mi_parent03_synthetic_fixture_state';
const parentLabProfiles = [
  LearnerProfile(id: 'parent03_ada', name: 'Ada (synthetic)'),
  LearnerProfile(id: 'parent03_ben', name: 'Ben (synthetic)'),
];

/// MI-PARENT-09B: additional synthetic owners whose only records are
/// evidence that no parent guide teaches. IDs use the existing `synthetic-`
/// convention, so no recommendation rule changes. Cy has a completed KS3
/// coordinates lesson; Dee and Eve each have one unfinished KS3 algebra
/// practice session drawn from a single unmapped subtopic.
const parentLabNoGuideProfiles = [
  LearnerProfile(id: 'synthetic-p09b_cy', name: 'Cy (synthetic)'),
  LearnerProfile(id: 'synthetic-p09b_dee', name: 'Dee (synthetic)'),
  LearnerProfile(id: 'synthetic-p09b_eve', name: 'Eve (synthetic)'),
];
const parentLabNoGuideLesson = 'lc4_ks3_coordinates_translation';
const parentLabNoGuideSubtopics = {
  'synthetic-p09b_dee': 'sequences_linear',
  'synthetic-p09b_eve': 'algebra_simplify_substitute',
};
const parentLabAllProfiles = [
  ...parentLabProfiles,
  ...parentLabNoGuideProfiles,
];

/// Only the dedicated native package may prepare these disposable fixtures.
/// A marker is a compatibility guard, not authentication or tamper resistance.
class ParentLabStorage {
  Future<void>? _preparing;

  Future<void> prepare({required String nativePackageName}) =>
      _preparing ??= _prepare(nativePackageName);

  Future<void> _prepare(String nativePackageName) async {
    if (nativePackageName != parentLabAppId) {
      throw StateError('Parent lab identity refused');
    }
    final prefs = await SharedPreferences.getInstance();
    final fresh = prefs.getKeys().isEmpty;
    // A v1.ready store is extended once, additively: existing Ada/Ben records
    // are validated first and never rewritten. An interrupted extension is
    // refused and preserved, like an interrupted first seed.
    final extend = !fresh && prefs.getString(parentLabMarker) == 'v1.ready';
    if (fresh) {
      await prefs.setString(parentLabMarker, 'v2.preparing');
      await prefs.setString('learner_profiles',
          jsonEncode(parentLabAllProfiles.map((p) => p.toJson()).toList()));
      await prefs.setString('active_learner_id', parentLabProfiles.first.id);
      await prefs.setString('onboarding_user_type', 'parent');
    } else if (extend) {
      _validateExisting(prefs, version: 1);
      await prefs.setString(parentLabMarker, 'v2.extending');
      await prefs.setString('learner_profiles',
          jsonEncode(parentLabAllProfiles.map((p) => p.toJson()).toList()));
    } else {
      _validateExisting(prefs);
    }
    // No normal AppBootstrap, account sign-in, legacy-history migration or
    // production evidence-policy integration runs in this entrypoint.
    await OnboardingProfileService.instance.init();
    await LearnerProfilesService.instance.init();
    final access = LocalPreferencesService.instance;
    await access.init();
    access.clearSessionAccess();
    access.clearFamilyStudioGraceAccess();
    if (fresh) {
      await access.setParentToolsEnabled(true);
      await _seed(prefs);
    }
    if (fresh || extend) {
      await _seedNoGuide(prefs);
      await prefs.setString(parentLabMarker, 'v2.ready');
    }
    _validateExisting(prefs);
  }

  void _validateExisting(SharedPreferences prefs, {int version = 2}) {
    if (prefs.getString(parentLabMarker) != 'v$version.ready') {
      throw StateError(
          'Incomplete or unsupported synthetic fixture; data preserved');
    }
    final roster = version == 1 ? parentLabProfiles : parentLabAllProfiles;
    final allowed = {
      parentLabMarker,
      'learner_profiles',
      'active_learner_id',
      'onboarding_user_type',
      'onboarding_child_name',
      'parent_tools_enabled',
      'parent_tools_pin_hash',
      'continue_learning_local_account_scope_token',
      'lesson_evidence_v1_learner:parent03_ada',
      'lesson_evidence_v1_learner:parent03_ben',
      'continue_learning_checkpoint_v1_learner:parent03_ben',
      'theme_mode',
      'text_scale',
      'reduce_motion',
      if (version == 2) ...{
        'lesson_evidence_v1_learner:synthetic-p09b_cy',
        for (final id in parentLabNoGuideSubtopics.keys)
          'continue_learning_checkpoint_v1_learner:$id',
      },
    };
    if (prefs.getKeys().difference(allowed).isNotEmpty) {
      throw StateError('Unexpected storage namespace; no import or reset');
    }
    final stored = jsonDecode(prefs.getString('learner_profiles') ?? 'null');
    final expected = roster.map((p) => p.toJson()).toList();
    if (jsonEncode(stored) != jsonEncode(expected) ||
        !roster.any((p) => p.id == prefs.getString('active_learner_id')) ||
        !['student', 'parent', 'teacher']
            .contains(prefs.getString('onboarding_user_type'))) {
      throw StateError('Unexpected synthetic identities; data preserved');
    }
    final name = prefs.getString('onboarding_child_name');
    if (name != null && !roster.any((p) => p.name == name)) {
      throw StateError('Unexpected display identity; data preserved');
    }
  }

  Future<void> _seed(SharedPreferences prefs) async {
    final profiles = LearnerProfilesService.instance;
    final writer = LessonProgressService.instance;
    await writer.init();
    const lesson = 'lc1_ks3_ratio_foundations';
    // Only a fresh dedicated synthetic store is seeded. Existing ready stores
    // are never upgraded or rewritten to make evidence match.
    final current = await LessonCatalogService.instance
        .load(lesson, const Locale('en', 'GB'));
    final pack = await PackRegistryService.instance.forStage('KS3');
    final rows = await JsonlPackLoader.instance.load(pack);
    final questionIds = rows
        .where((r) => r['topicId'] == 'ratio_proportion')
        .take(3)
        .map((r) => r['id'] as String)
        .toList();
    if (questionIds.length != 3) {
      throw StateError('Synthetic practice content unavailable');
    }
    for (final session in [0, 1]) {
      final results = session == 0 ? [true, false, true] : [false, true];
      for (var i = 0; i < results.length; i++) {
        await writer.recordQuestionAnswered(
          lessonId: lesson,
          contentVersion: current.contentVersion,
          objectiveId: 'synthetic-fixture-not-curriculum-evidence',
          contentRef: 'parent03.synthetic.$session.$i',
          correct: results[i],
          sessionInstanceId: 'parent03.ada.$session',
        );
      }
      await writer.recordPracticeSessionCompleted(
        lessonId: lesson,
        contentVersion: current.contentVersion,
        setId: 'parent03.synthetic',
        sessionIndex: session,
        correctCount: results.where((r) => r).length,
        questionCount: results.length,
        sessionInstanceId: 'parent03.ada.$session',
      );
    }
    await profiles.setActiveLearner(parentLabProfiles.last.id);
    await writer.refreshForScopeChange();
    await writer.recordQuestionAnswered(
      lessonId: lesson,
      contentVersion: current.contentVersion,
      objectiveId: 'synthetic-fixture-not-curriculum-evidence',
      contentRef: 'parent03.synthetic.ben.0',
      correct: false,
      sessionInstanceId: 'parent03.ben.0',
    );
    final now = DateTime.now().toUtc();
    final checkpoint = ContinueLearningCheckpoint(
      schemaVersion: 1,
      checkpointId: 'parent03.synthetic.checkpoint',
      learnerScopeId:
          LearnerScopeId.learnerProfile(parentLabProfiles.last.id).value,
      activityType: ContinueLearningActivityType.practiceSession,
      contentVersion: 'ks3',
      curriculumLevel: 'KS3',
      topicId: 'ratio_proportion',
      currentStep: 1,
      totalSteps: 3,
      startedAtUtc: now,
      updatedAtUtc: now,
      resumeCount: 0,
      restorationPayload: {
        'questionIds': questionIds,
        'selectedIndices': [0],
      },
    );
    // Store the existing wire shape in this app's synthetic namespace only;
    // no ContinueLearningService init/quarantine or restore action is invoked.
    await prefs.setString(
        'continue_learning_checkpoint_v1_${checkpoint.learnerScopeId}',
        jsonEncode(checkpoint.toJson()));
    await profiles.setActiveLearner(parentLabProfiles.first.id);
    await writer.refreshForScopeChange();
  }
  /// MI-PARENT-09B fixtures. Uses the same writers and wire shapes as
  /// [_seed]; content is read from the existing lesson catalogue and KS3
  /// pack, never modified. The previously active learner is restored.
  Future<void> _seedNoGuide(SharedPreferences prefs) async {
    final profiles = LearnerProfilesService.instance;
    final writer = LessonProgressService.instance;
    await writer.init();
    final previous = profiles.activeLearnerId.value;
    final current = await LessonCatalogService.instance
        .load(parentLabNoGuideLesson, const Locale('en', 'GB'));
    final pack = await PackRegistryService.instance.forStage('KS3');
    final rows = await JsonlPackLoader.instance.load(pack);
    final cy = parentLabNoGuideProfiles.first.id;
    await profiles.setActiveLearner(cy);
    await writer.refreshForScopeChange();
    final results = [true, false];
    for (var i = 0; i < results.length; i++) {
      await writer.recordQuestionAnswered(
        lessonId: parentLabNoGuideLesson,
        contentVersion: current.contentVersion,
        objectiveId: 'synthetic-fixture-not-curriculum-evidence',
        contentRef: 'parent09b.synthetic.cy.$i',
        correct: results[i],
        sessionInstanceId: 'parent09b.cy.0',
      );
    }
    await writer.recordPracticeSessionCompleted(
      lessonId: parentLabNoGuideLesson,
      contentVersion: current.contentVersion,
      setId: 'parent09b.synthetic',
      sessionIndex: 0,
      correctCount: 1,
      questionCount: results.length,
      sessionInstanceId: 'parent09b.cy.0',
    );
    final now = DateTime.now().toUtc();
    for (final entry in parentLabNoGuideSubtopics.entries) {
      final questionIds = rows
          .where((r) =>
              r['stage'] == 'KS3' &&
              r['topicId'] == 'algebra' &&
              r['subtopicId'] == entry.value)
          .take(3)
          .map((r) => r['id'] as String)
          .toList();
      if (questionIds.length != 3) {
        throw StateError('Synthetic practice content unavailable');
      }
      final checkpoint = ContinueLearningCheckpoint(
        schemaVersion: 1,
        checkpointId: 'parent09b.synthetic.${entry.value}',
        learnerScopeId: LearnerScopeId.learnerProfile(entry.key).value,
        activityType: ContinueLearningActivityType.practiceSession,
        contentVersion: 'ks3',
        curriculumLevel: 'KS3',
        topicId: 'algebra',
        currentStep: 1,
        totalSteps: 3,
        startedAtUtc: now,
        updatedAtUtc: now,
        resumeCount: 0,
        restorationPayload: {
          'questionIds': questionIds,
          'selectedIndices': [0],
        },
      );
      await prefs.setString(
          'continue_learning_checkpoint_v1_${checkpoint.learnerScopeId}',
          jsonEncode(checkpoint.toJson()));
    }
    await profiles.setActiveLearner(
        parentLabAllProfiles.any((p) => p.id == previous)
            ? previous!
            : parentLabProfiles.first.id);
    await writer.refreshForScopeChange();
  }
}
