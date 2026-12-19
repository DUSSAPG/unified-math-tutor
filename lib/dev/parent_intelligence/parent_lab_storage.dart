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
    if (fresh) {
      await prefs.setString(parentLabMarker, 'v1.preparing');
      await prefs.setString('learner_profiles',
          jsonEncode(parentLabProfiles.map((p) => p.toJson()).toList()));
      await prefs.setString('active_learner_id', parentLabProfiles.first.id);
      await prefs.setString('onboarding_user_type', 'parent');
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
      await prefs.setString(parentLabMarker, 'v1.ready');
    }
    _validateExisting(prefs);
  }

  void _validateExisting(SharedPreferences prefs) {
    if (prefs.getString(parentLabMarker) != 'v1.ready') {
      throw StateError(
          'Incomplete or unsupported synthetic fixture; data preserved');
    }
    const allowed = {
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
    };
    if (prefs.getKeys().difference(allowed).isNotEmpty) {
      throw StateError('Unexpected storage namespace; no import or reset');
    }
    final roster = jsonDecode(prefs.getString('learner_profiles') ?? 'null');
    final expected = parentLabProfiles.map((p) => p.toJson()).toList();
    if (jsonEncode(roster) != jsonEncode(expected) ||
        !parentLabProfiles
            .any((p) => p.id == prefs.getString('active_learner_id')) ||
        !['student', 'parent', 'teacher']
            .contains(prefs.getString('onboarding_user_type'))) {
      throw StateError('Unexpected synthetic identities; data preserved');
    }
    final name = prefs.getString('onboarding_child_name');
    if (name != null && !parentLabProfiles.any((p) => p.name == name)) {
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
}
