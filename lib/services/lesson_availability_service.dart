import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/config/env.dart';
import '../models/lesson/lesson_assessment.dart';
import '../models/lesson/lesson_capabilities.dart';
import 'lesson_catalog_service.dart';

/// Central lesson-availability policy (LC-2 integration safety gate).
///
/// Every learner-facing way into a lesson asks this policy first: the Topic
/// Hub lesson card, and [LessonLoader], which the lesson, worked-example and
/// practice routes (and therefore any deep link to them) all build through.
/// A lesson that is not available is never loaded.
///
/// Inputs: the build environment, the explicit per-environment enablement in
/// [LessonAvailabilityService.configAsset], the lesson's content identity
/// (review status, content versions, content hash) and the recorded
/// educational approvals in [LessonAvailabilityService.approvalsAsset].
///
/// Rules:
/// * a missing or malformed configuration disables every lesson;
/// * a lesson not listed for the current environment is disabled;
/// * in every environment, a lesson whose index row does not declare its
///   capabilities, declares them malformed, needs an answer format, input
///   contract or evidence policy this build does not support, or declares
///   them inaccurately for its content, is disabled (GCSE-F1A, CG-1; see
///   `lesson_capabilities.dart`);
/// * development and UAT may show a listed lesson that is still pending
///   educational review, only when their entry says `allowPendingReview`;
/// * production never shows pending content: a listed lesson also needs a
///   valid, active approval record matching its versions, content hash,
///   text locale and every learner-facing scope. The content's own
///   `reviewStatus` field is never treated as proof of sign-off.
///
/// `scripts/lesson_release_gate.py` applies the same rules to production
/// release builds and must stay in step with this file.
enum LessonBuildEnvironment { development, uat, production }

/// The lesson environment for this build. A `dev` build compiled in release
/// mode is treated as production, so a release artefact built without
/// `--dart-define=ENV=...` can never show pending lessons.
LessonBuildEnvironment resolveLessonBuildEnvironment({
  AppEnv? env,
  bool? releaseMode,
}) {
  switch (env ?? Env.current) {
    case AppEnv.prod:
      return LessonBuildEnvironment.production;
    case AppEnv.uat:
      return LessonBuildEnvironment.uat;
    case AppEnv.dev:
      return (releaseMode ?? kReleaseMode)
          ? LessonBuildEnvironment.production
          : LessonBuildEnvironment.development;
  }
}

const lessonAvailabilitySchema = 'lesson-availability/v1';
const lessonApprovalsSchema = 'lesson-educational-approvals/v1';

/// Learner-facing scopes an approval record must cover.
const lessonScopeLearn = 'lesson';
const lessonScopeWorkedExamples = 'worked_examples';
const lessonScopeAssessment = 'assessment';
const lessonScopeLegacyPractice = 'legacy_practice';

/// One environment's entry of the availability configuration.
class LessonAvailabilityConfig {
  const LessonAvailabilityConfig._({
    required this.enabledLessons,
    required this.allowPendingReview,
  }) : problem = null;

  /// Everything disabled, with the reason.
  const LessonAvailabilityConfig.disabled(String this.problem)
      : enabledLessons = const {},
        allowPendingReview = false;

  final Set<String> enabledLessons;
  final bool allowPendingReview;

  /// Why the configuration was rejected; null when it is valid.
  final String? problem;

  bool get isValid => problem == null;

  /// Parses [raw] for [environment]. Never throws: any problem disables
  /// every lesson.
  factory LessonAvailabilityConfig.parse(
    String? raw,
    LessonBuildEnvironment environment,
  ) {
    if (raw == null) return const LessonAvailabilityConfig.disabled('missing');
    Object? data;
    try {
      data = jsonDecode(raw);
    } on FormatException {
      return const LessonAvailabilityConfig.disabled('not valid JSON');
    }
    if (data is! Map<String, dynamic> ||
        data['schema'] != lessonAvailabilitySchema) {
      return const LessonAvailabilityConfig.disabled('wrong schema');
    }
    final envs = data['environments'];
    if (envs is! Map<String, dynamic>) {
      return const LessonAvailabilityConfig.disabled('no environments');
    }
    final entry = envs[environment.name];
    if (entry is! Map<String, dynamic>) {
      return LessonAvailabilityConfig.disabled(
          'no entry for ${environment.name}');
    }
    if (!const {'enabledLessons', 'allowPendingReview'}
        .containsAll(entry.keys)) {
      return LessonAvailabilityConfig.disabled(
          'unknown field in ${environment.name}');
    }
    final lessons = entry['enabledLessons'];
    final allowPending = entry['allowPendingReview'];
    if (lessons is! List ||
        lessons.any((l) => l is! String || l.isEmpty) ||
        lessons.toSet().length != lessons.length) {
      return LessonAvailabilityConfig.disabled(
          '${environment.name}.enabledLessons malformed');
    }
    if (allowPending is! bool) {
      return LessonAvailabilityConfig.disabled(
          '${environment.name}.allowPendingReview must be true or false');
    }
    if (environment == LessonBuildEnvironment.production && allowPending) {
      return const LessonAvailabilityConfig.disabled(
          'production may not allow pending review');
    }
    return LessonAvailabilityConfig._(
      enabledLessons: Set.unmodifiable(lessons.cast<String>()),
      allowPendingReview: allowPending,
    );
  }
}

/// What a lesson's learner-facing content is, for approval matching.
class LessonContentIdentity {
  const LessonContentIdentity({
    required this.lessonId,
    required this.reviewStatus,
    required this.lessonContentVersion,
    required this.packId,
    required this.packContentVersion,
    required this.registryVersion,
    required this.contentHash,
    required this.textLocales,
    required this.requiredScopes,
  });

  final String lessonId;

  /// The content's own field. Informational only: never proof of approval.
  final String reviewStatus;
  final int lessonContentVersion;
  final String? packId;
  final int? packContentVersion;
  final int? registryVersion;
  final String contentHash;

  /// Every text locale the index can serve for this lesson or its pack.
  final Set<String> textLocales;
  final Set<String> requiredScopes;

  /// Builds the identity from the raw (unbound) asset JSON.
  factory LessonContentIdentity.fromAssets({
    required String lessonId,
    required Map<String, dynamic> lessonStructure,
    required Map<String, dynamic> lessonText,
    Map<String, dynamic>? packStructure,
    Map<String, dynamic>? packText,
    Map<String, dynamic>? registry,
    required Set<String> textLocales,
  }) {
    final worked = lessonStructure['workedExamples'];
    final practice = lessonStructure['practice'];
    final practiceItems = practice is Map ? practice['items'] : null;
    return LessonContentIdentity(
      lessonId: lessonId,
      reviewStatus: lessonStructure['reviewStatus'] as String,
      lessonContentVersion: lessonStructure['contentVersion'] as int,
      packId: packStructure?['packId'] as String?,
      packContentVersion: packStructure?['contentVersion'] as int?,
      registryVersion: registry?['registryVersion'] as int?,
      contentHash: lessonContentHash(
        lessonStructure: lessonStructure,
        lessonText: lessonText,
        packStructure: packStructure,
        packText: packText,
        registry: registry,
      ),
      textLocales: Set.unmodifiable(textLocales),
      requiredScopes: {
        lessonScopeLearn,
        if (worked is List && worked.isNotEmpty) lessonScopeWorkedExamples,
        if (packStructure != null) lessonScopeAssessment,
        if (practiceItems is List && practiceItems.isNotEmpty)
          lessonScopeLegacyPractice,
      },
    );
  }
}

/// SHA-256 of the canonical JSON of
/// `{lesson: {structure, text}, pack: {structure, text}, registry}`
/// (pack and registry only when present): keys sorted, no whitespace,
/// non-ASCII kept as UTF-8. Identical to the `contentHash` of the LC-2R.E
/// review manifest and to `lesson_release_gate.content_hash`.
String lessonContentHash({
  required Map<String, dynamic> lessonStructure,
  required Map<String, dynamic> lessonText,
  Map<String, dynamic>? packStructure,
  Map<String, dynamic>? packText,
  Map<String, dynamic>? registry,
}) {
  final content = <String, Object?>{
    'lesson': {'structure': lessonStructure, 'text': lessonText},
    if (packStructure != null)
      'pack': {'structure': packStructure, 'text': packText},
    if (registry != null) 'registry': registry,
  };
  return sha256.convert(utf8.encode(canonicalJson(content))).toString();
}

/// Python's `json.dumps(sort_keys=True, separators=(',', ':'),
/// ensure_ascii=False)` for decoded JSON values.
String canonicalJson(Object? value) {
  final out = StringBuffer();
  void write(Object? v) {
    if (v is Map) {
      final keys = v.keys.cast<String>().toList()..sort();
      out.write('{');
      for (var i = 0; i < keys.length; i++) {
        if (i > 0) out.write(',');
        out
          ..write(jsonEncode(keys[i]))
          ..write(':');
        write(v[keys[i]]);
      }
      out.write('}');
    } else if (v is List) {
      out.write('[');
      for (var i = 0; i < v.length; i++) {
        if (i > 0) out.write(',');
        write(v[i]);
      }
      out.write(']');
    } else {
      out.write(jsonEncode(v));
    }
  }

  write(value);
  return out.toString();
}

/// One recorded educational approval (see
/// `docs/content/LC2_INTEGRATION_SAFETY_GATE.md` for the format). Only an
/// authorised educator's real review may produce one.
class LessonApprovalRecord {
  const LessonApprovalRecord({
    required this.recordId,
    required this.lessonId,
    required this.assessmentPackId,
    required this.lessonContentVersion,
    required this.packContentVersion,
    required this.registryVersion,
    required this.contentHash,
    required this.textLocale,
    required this.status,
    required this.scope,
  });

  final String recordId;
  final String lessonId;
  final String? assessmentPackId;
  final int lessonContentVersion;
  final int? packContentVersion;
  final int? registryVersion;
  final String contentHash;
  final String textLocale;

  /// `active` or `withdrawn`.
  final String status;
  final Set<String> scope;

  static final _hash = RegExp(r'^[0-9a-f]{64}$');
  static final _date = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static bool _text(Object? v) => v is String && v.trim().isNotEmpty;

  /// The record, or null when any required field is missing or malformed.
  static LessonApprovalRecord? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final reviewer = raw['reviewer'];
    final scope = raw['scope'];
    final date = raw['reviewDate'];
    final ok = _text(raw['recordId']) &&
        _text(raw['lessonId']) &&
        (raw['assessmentPackId'] == null || _text(raw['assessmentPackId'])) &&
        raw['lessonContentVersion'] is int &&
        (raw['packContentVersion'] == null ||
            raw['packContentVersion'] is int) &&
        (raw['registryVersion'] == null || raw['registryVersion'] is int) &&
        raw['contentHash'] is String &&
        _hash.hasMatch(raw['contentHash'] as String) &&
        _text(raw['textLocale']) &&
        raw['outcome'] == 'approved' &&
        (raw['status'] == 'active' || raw['status'] == 'withdrawn') &&
        scope is List &&
        scope.isNotEmpty &&
        scope.every(_text) &&
        reviewer is Map &&
        _text(reviewer['name']) &&
        _text(reviewer['role']) &&
        date is String &&
        _date.hasMatch(date) &&
        DateTime.tryParse(date) != null &&
        _text(raw['acknowledgement']) &&
        _text(raw['reviewRecord']);
    if (!ok) return null;
    return LessonApprovalRecord(
      recordId: raw['recordId'] as String,
      lessonId: raw['lessonId'] as String,
      assessmentPackId: raw['assessmentPackId'] as String?,
      lessonContentVersion: raw['lessonContentVersion'] as int,
      packContentVersion: raw['packContentVersion'] as int?,
      registryVersion: raw['registryVersion'] as int?,
      contentHash: raw['contentHash'] as String,
      textLocale: raw['textLocale'] as String,
      status: raw['status'] as String,
      scope: Set.unmodifiable(scope.cast<String>()),
    );
  }
}

/// The approvals file, parsed. Malformed entries are kept as `null` so they
/// can block rather than vanish.
class LessonApprovals {
  const LessonApprovals._(this._raw, this.problem);

  const LessonApprovals.none() : this._(const [], null);

  final List<(String? lessonId, LessonApprovalRecord? record)> _raw;

  /// Why the file was rejected; null when readable.
  final String? problem;

  factory LessonApprovals.parse(String? raw) {
    if (raw == null) return const LessonApprovals.none();
    Object? data;
    try {
      data = jsonDecode(raw);
    } on FormatException {
      return const LessonApprovals._([], 'not valid JSON');
    }
    if (data is! Map<String, dynamic> ||
        data['schema'] != lessonApprovalsSchema ||
        data['records'] is! List) {
      return const LessonApprovals._([], 'wrong schema');
    }
    return LessonApprovals._([
      for (final r in data['records'] as List)
        (
          r is Map && r['lessonId'] is String ? r['lessonId'] as String : null,
          LessonApprovalRecord.tryParse(r),
        ),
    ], null);
  }

  /// Entries naming [lessonId], plus entries too malformed to name one.
  Iterable<LessonApprovalRecord?> concerning(String lessonId) => [
        for (final (id, record) in _raw)
          if (id == null || id == lessonId) record,
      ];
}

enum LessonAvailabilityReason {
  /// Development or UAT, explicitly enabled, pending review allowed.
  enabledForReviewTesting,

  /// A valid, active educational approval matches this exact content.
  approved,
  configMissing,
  configInvalid,
  notEnabled,
  contentUnreadable,

  /// GCSE-F1A (CG-1): the index row has no capability declaration.
  capabilityDeclarationMissing,

  /// The capability declaration is not well formed.
  capabilityDeclarationInvalid,

  /// The lesson needs an answer format, input contract or evidence policy
  /// this build does not support.
  capabilityUnsupported,

  /// The declaration does not match the lesson's content.
  capabilityMismatch,
  approvalsInvalid,
  approvalMissing,
  approvalInvalid,
  approvalWithdrawn,
  approvalVersionMismatch,
  approvalFingerprintMismatch,
  approvalTextLocaleMismatch,
  approvalScopeIncomplete,
}

class LessonAvailabilityDecision {
  const LessonAvailabilityDecision(this.reason);

  final LessonAvailabilityReason reason;

  bool get available =>
      reason == LessonAvailabilityReason.enabledForReviewTesting ||
      reason == LessonAvailabilityReason.approved;

  @override
  String toString() => 'LessonAvailabilityDecision(${reason.name})';
}

/// The policy itself: pure, so every rule is unit-tested directly.
LessonAvailabilityDecision decideLessonAvailability({
  required LessonBuildEnvironment environment,
  required LessonAvailabilityConfig config,
  required String lessonId,
  required LessonContentIdentity? identity,
  required LessonCapabilityProblem? capabilityProblem,
  required LessonApprovals approvals,
}) {
  LessonAvailabilityDecision deny(LessonAvailabilityReason r) =>
      LessonAvailabilityDecision(r);
  if (!config.isValid) {
    return deny(config.problem == 'missing'
        ? LessonAvailabilityReason.configMissing
        : LessonAvailabilityReason.configInvalid);
  }
  if (!config.enabledLessons.contains(lessonId)) {
    return deny(LessonAvailabilityReason.notEnabled);
  }
  if (identity == null || identity.lessonId != lessonId) {
    return deny(LessonAvailabilityReason.contentUnreadable);
  }
  // CG-1, in every environment: content this build cannot mark or record
  // correctly is never offered, whatever its review status.
  switch (capabilityProblem) {
    case null:
      break;
    case LessonCapabilityProblem.declarationMissing:
      return deny(LessonAvailabilityReason.capabilityDeclarationMissing);
    case LessonCapabilityProblem.declarationInvalid:
      return deny(LessonAvailabilityReason.capabilityDeclarationInvalid);
    case LessonCapabilityProblem.unsupported:
      return deny(LessonAvailabilityReason.capabilityUnsupported);
    case LessonCapabilityProblem.mismatch:
      return deny(LessonAvailabilityReason.capabilityMismatch);
  }
  if (environment != LessonBuildEnvironment.production &&
      config.allowPendingReview) {
    return const LessonAvailabilityDecision(
        LessonAvailabilityReason.enabledForReviewTesting);
  }
  return checkLessonApproval(identity, approvals);
}

/// Whether [approvals] hold a valid, active record for exactly [identity].
LessonAvailabilityDecision checkLessonApproval(
  LessonContentIdentity identity,
  LessonApprovals approvals,
) {
  LessonAvailabilityDecision deny(LessonAvailabilityReason r) =>
      LessonAvailabilityDecision(r);
  if (approvals.problem != null) {
    return deny(LessonAvailabilityReason.approvalsInvalid);
  }
  final entries = approvals.concerning(identity.lessonId).toList();
  if (entries.isEmpty) return deny(LessonAvailabilityReason.approvalMissing);
  if (entries.contains(null)) {
    return deny(LessonAvailabilityReason.approvalInvalid);
  }
  final records = entries.cast<LessonApprovalRecord>();
  // A withdrawal of this exact content overrides any approval of it.
  if (records.any((r) =>
      r.status == 'withdrawn' && r.contentHash == identity.contentHash)) {
    return deny(LessonAvailabilityReason.approvalWithdrawn);
  }
  LessonAvailabilityReason? first;
  for (final r in records.where((r) => r.status == 'active')) {
    final LessonAvailabilityReason? problem;
    if (r.lessonContentVersion != identity.lessonContentVersion ||
        r.assessmentPackId != identity.packId ||
        r.packContentVersion != identity.packContentVersion ||
        r.registryVersion != identity.registryVersion) {
      problem = LessonAvailabilityReason.approvalVersionMismatch;
    } else if (r.contentHash != identity.contentHash) {
      problem = LessonAvailabilityReason.approvalFingerprintMismatch;
    } else if (!setEquals(identity.textLocales, {r.textLocale})) {
      problem = LessonAvailabilityReason.approvalTextLocaleMismatch;
    } else if (!r.scope.containsAll(identity.requiredScopes)) {
      problem = LessonAvailabilityReason.approvalScopeIncomplete;
    } else {
      return const LessonAvailabilityDecision(
          LessonAvailabilityReason.approved);
    }
    first ??= problem;
  }
  return deny(first ?? LessonAvailabilityReason.approvalWithdrawn);
}

/// Thrown by [LessonLoader] when a lesson may not be shown.
class LessonNotAvailableException implements Exception {
  const LessonNotAvailableException(this.lessonId, this.decision);

  final String lessonId;
  final LessonAvailabilityDecision decision;

  @override
  String toString() => 'Lesson "$lessonId" is not available: '
      '${decision.reason.name}.';
}

/// Loads the configuration, approvals and content identity from the asset
/// bundle and applies [decideLessonAvailability]. Never throws: any load or
/// parse failure denies.
class LessonAvailabilityService {
  LessonAvailabilityService({
    AssetBundle? bundle,
    LessonBuildEnvironment? environment,
    LessonCatalogService? catalog,
  })  : _bundle = bundle ?? rootBundle,
        environment = environment ?? resolveLessonBuildEnvironment(),
        _catalog = catalog;

  static LessonAvailabilityService instance = LessonAvailabilityService();

  static const configAsset = 'assets/config/lesson_availability.json';
  static const approvalsAsset = 'assets/lessons/approvals.json';

  final AssetBundle _bundle;
  final LessonCatalogService? _catalog;
  final LessonBuildEnvironment environment;

  LessonCatalogService get _lessons =>
      _catalog ?? LessonCatalogService.instance;

  Future<LessonAvailabilityConfig>? _config;
  Future<LessonApprovals>? _approvals;
  final Map<String, Future<LessonAvailabilityDecision>> _decisions = {};

  Future<String?> _optional(String asset) async {
    try {
      return await _bundle.loadString(asset);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> _json(String asset) async =>
      jsonDecode(await _bundle.loadString(asset)) as Map<String, dynamic>;

  Future<LessonAvailabilityDecision> decisionFor(String lessonId) =>
      _decisions[lessonId] ??= _decide(lessonId);

  Future<LessonAvailabilityDecision> _decide(String lessonId) async {
    final config = await (_config ??= _optional(configAsset)
        .then((raw) => LessonAvailabilityConfig.parse(raw, environment)));
    // Cheap denials first: nothing else is read for a disabled lesson.
    if (!config.isValid || !config.enabledLessons.contains(lessonId)) {
      return decideLessonAvailability(
        environment: environment,
        config: config,
        lessonId: lessonId,
        identity: null,
        capabilityProblem: null,
        approvals: const LessonApprovals.none(),
      );
    }
    final identity = await identityFor(lessonId);
    final capabilityProblem = await capabilityProblemFor(lessonId);
    final approvals = await (_approvals ??=
        _optional(approvalsAsset).then(LessonApprovals.parse));
    return decideLessonAvailability(
      environment: environment,
      config: config,
      lessonId: lessonId,
      identity: identity,
      capabilityProblem: capabilityProblem,
      approvals: approvals,
    );
  }

  /// The CG-1 capability problem of [lessonId], or null when this build
  /// supports it. An unknown lesson or unreadable assets count as an
  /// invalid declaration (fail closed).
  Future<LessonCapabilityProblem?> capabilityProblemFor(
      String lessonId) async {
    try {
      final entries = await _lessons.index();
      final matches = entries.where((e) => e.lessonId == lessonId);
      if (matches.isEmpty) return LessonCapabilityProblem.declarationInvalid;
      final entry = matches.first;
      final a = entry.assessment;
      return checkLessonCapabilities(
        declaration: entry.capabilities,
        packStructure: a == null ? null : await _json(a.structureAsset),
      );
    } catch (_) {
      return LessonCapabilityProblem.declarationInvalid;
    }
  }

  /// The content identity of [lessonId] (the authored en-GB content), or
  /// null when the lesson is unknown or its assets cannot be read.
  Future<LessonContentIdentity?> identityFor(String lessonId) async {
    try {
      return await _identity(lessonId);
    } catch (_) {
      return null;
    }
  }

  Future<LessonContentIdentity?> _identity(String lessonId) async {
    final entries = await _lessons.index();
    final matches = entries.where((e) => e.lessonId == lessonId);
    if (matches.isEmpty) return null;
    final entry = matches.first;
    const locale = LessonCatalogService.fallbackLocale;
    final a = entry.assessment;
    final packStructure = a == null ? null : await _json(a.structureAsset);
    final registryAsset = packStructure == null
        ? null
        : LessonAssessmentPack.registryAssetOf(packStructure);
    return LessonContentIdentity.fromAssets(
      lessonId: lessonId,
      lessonStructure: await _json(entry.structureAsset),
      lessonText: await _json(entry.textAssets[locale]!),
      packStructure: packStructure,
      packText: a == null ? null : await _json(a.textAssets[locale]!),
      registry: registryAsset == null ? null : await _json(registryAsset),
      textLocales: {...entry.textAssets.keys, ...?a?.textAssets.keys},
    );
  }

  /// The lessons for a Topic Hub cell that this build may show.
  Future<List<LessonIndexEntry>> availableLessonsFor({
    required String topicId,
    required String stage,
  }) async {
    final candidates =
        await _lessons.lessonsFor(topicId: topicId, stage: stage);
    return [
      for (final e in candidates)
        if ((await decisionFor(e.lessonId)).available) e,
    ];
  }

  /// Test isolation only.
  void resetForTests() {
    _config = null;
    _approvals = null;
    _decisions.clear();
  }
}
