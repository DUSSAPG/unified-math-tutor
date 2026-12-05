import 'lesson_assessment.dart';

/// Answer-format compatibility safeguards (GCSE-F1A, CG-1 and CG-2).
///
/// CG-1: every lesson row of `assets/lessons/index.json` declares the
/// capabilities its content needs:
///
/// ```json
/// "capabilities": {
///   "inputContractVersion": 2,
///   "answerFormats": ["integer", "mcq", "ratio"],
///   "evidencePolicyVersion": 3
/// }
/// ```
///
/// The lesson-availability policy compares the declaration with what this
/// build supports, and with the lesson's actual content, before any card,
/// route or content load. A missing, malformed, unsupported or inaccurate
/// declaration makes the lesson unavailable (fail closed). The declaration
/// sits in the index, not in the lesson or pack assets, so adding it never
/// changes a lesson's reviewed content fingerprint.
///
/// CG-2: [isLessonAnswerRecordSupported] decides whether a stored answer
/// record was written under contracts this build understands. Records that
/// were not are kept untouched and never counted as evidence.
///
/// `scripts/lesson_release_gate.py` mirrors the CG-1 rules for production
/// release builds and must stay in step with this file.
class LessonBuildCapabilities {
  const LessonBuildCapabilities({
    required this.inputContractVersion,
    required this.answerFormats,
    required this.evidencePolicyVersions,
  });

  /// The newest answer-input contract this build marks under.
  final int inputContractVersion;

  /// Answer-format wire values this build can parse, mark and record.
  final Set<String> answerFormats;

  /// Evidence policies this build evaluates. Policy 1 is the policy of a
  /// lesson without an assessment pack.
  final Set<int> evidencePolicyVersions;

  /// What this build supports, derived from the code itself so that adding
  /// a format or contract version updates it automatically.
  static final current = LessonBuildCapabilities(
    inputContractVersion: lessonInputContractVersion,
    answerFormats: {for (final f in LessonAnswerFormat.values) f.wireValue},
    evidencePolicyVersions: {
      1,
      ...LessonAssessmentPack.supportedEvidencePolicies,
    },
  );
}

/// Why a lesson's capability declaration was not accepted.
enum LessonCapabilityProblem {
  /// The index row has no `capabilities` object.
  declarationMissing,

  /// Not an object, an unknown field, or a field of the wrong type.
  declarationInvalid,

  /// Declares an answer format, input contract or evidence policy this
  /// build does not support.
  unsupported,

  /// The declaration does not describe the content: an item uses a format
  /// it does not list, or the pack's evidence policy differs.
  mismatch,
}

const lessonCapabilityKeys = {
  'inputContractVersion',
  'answerFormats',
  'evidencePolicyVersion',
};

/// Checks a lesson's [declaration] (the raw `capabilities` value of its
/// index row, null when absent) against [build] and against the raw pack
/// structure JSON ([packStructure], null when the lesson has no pack).
/// Returns null when the lesson is supported. Never throws.
LessonCapabilityProblem? checkLessonCapabilities({
  required Object? declaration,
  required Map<String, dynamic>? packStructure,
  LessonBuildCapabilities? build,
}) {
  final caps = build ?? LessonBuildCapabilities.current;
  if (declaration == null) return LessonCapabilityProblem.declarationMissing;
  if (declaration is! Map<String, dynamic> ||
      !lessonCapabilityKeys.containsAll(declaration.keys)) {
    return LessonCapabilityProblem.declarationInvalid;
  }
  final contract = declaration['inputContractVersion'];
  final formats = declaration['answerFormats'];
  final policy = declaration['evidencePolicyVersion'];
  if (contract is! int ||
      contract < 1 ||
      formats is! List ||
      formats.any((f) => f is! String || f.isEmpty) ||
      formats.toSet().length != formats.length ||
      (policy != null && policy is! int) ||
      (packStructure != null && policy == null)) {
    return LessonCapabilityProblem.declarationInvalid;
  }
  if (contract > caps.inputContractVersion ||
      !caps.answerFormats.containsAll(formats) ||
      (policy != null && !caps.evidencePolicyVersions.contains(policy))) {
    return LessonCapabilityProblem.unsupported;
  }
  // The declaration must describe the content it ships with.
  if (packStructure == null) {
    return policy == null || policy == 1
        ? null
        : LessonCapabilityProblem.mismatch;
  }
  final items = packStructure['items'];
  final packPolicy = packStructure['evidencePolicy'];
  // A pack without an `evidencePolicy` block binds as policy 2, the LC-2
  // shape (`LessonAssessmentPack.bind`); the check must agree with the
  // binder. A present but malformed block still fails closed.
  final packVersion = packPolicy == null
      ? 2
      : packPolicy is Map
          ? packPolicy['version']
          : null;
  if (items is! List || packVersion != policy) {
    return LessonCapabilityProblem.mismatch;
  }
  for (final item in items) {
    final format = item is Map ? item['format'] : null;
    if (format is! String || !formats.contains(format)) {
      return LessonCapabilityProblem.mismatch;
    }
  }
  return null;
}

/// Whether a stored `question_answered` record was written under contracts
/// this build understands (CG-2). Evidence aggregation skips any record for
/// which this is false; the record itself is never changed or removed.
///
/// Missing metadata is the legacy shape and stays supported, exactly as
/// before: LC-1 and LC-2 records carry no `inputContractVersion` or
/// `evidencePolicyVersion`, and multiple-choice answers never carry an
/// `inputContractVersion`. Present metadata must be a known value:
///
/// * `inputContractVersion`: an int from 1 to the build's version;
/// * `answerFormat`: a known format wire value;
/// * `evidencePolicyVersion`: a policy this build evaluates.
///
/// A known item id alone never establishes compatibility.
bool isLessonAnswerRecordSupported(
  Map<String, dynamic> record, {
  LessonBuildCapabilities? build,
}) {
  final caps = build ?? LessonBuildCapabilities.current;
  final contract = record['inputContractVersion'];
  if (contract != null &&
      (contract is! int ||
          contract < 1 ||
          contract > caps.inputContractVersion)) {
    return false;
  }
  final format = record['answerFormat'];
  if (format != null &&
      (format is! String || !caps.answerFormats.contains(format))) {
    return false;
  }
  final policy = record['evidencePolicyVersion'];
  if (policy != null &&
      (policy is! int || !caps.evidencePolicyVersions.contains(policy))) {
    return false;
  }
  return true;
}
