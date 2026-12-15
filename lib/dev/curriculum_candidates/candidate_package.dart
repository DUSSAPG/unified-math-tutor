// MI-CURR-04: loads the pinned MI-CURR-03 development candidate package.
//
// Layer order: pinned archive SHA-256 -> strict stored ZIP -> exact five-file
// inventory -> strict manifest (schema mi_lesson_bank.dev_package.v1) ->
// per-file length and SHA-256 -> pinned schema and bank hashes -> strict
// lesson-bank parse -> validation report cross-check. The archive pin is the
// trust anchor: the package's internal checksums are integrity checks, not
// signatures.
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'candidate_archive.dart';
import 'candidate_contract.dart';
import 'candidate_lesson_bank.dart';

/// Independently reviewed archive hash (MI-CURR-03 export validation,
/// WSL export commit 49198a139c059c12915ce9646c9bab1b1fb11215).
const String candidateArchiveSha256 =
    'e9788bdfd5f70802be34a6555e0b5f17b947ea8541624ea214623402400e17fe';
const String candidateBankSha256 =
    '60e8b5a76dfb14506d5efcc0b9a99136acdea1f4accadc86f63de42269e2e915';
const String candidateSchemaSha256 =
    '92ff7b43cfb9929033acfb815b9b8e3a6e5dc46cb59338aee8150d9ecf9b00cb';

const String candidatePackageSchemaVersion = 'mi_lesson_bank.dev_package.v1';
const String candidateProfile = 'mi_curr_03.frozen_60.v1';
const String candidatePackageId = 'MI-CURR-03-v1-20261215';

/// The exact archive inventory, in archive order.
const List<String> candidateArchiveEntries = [
  'DEVELOPMENT_ONLY.txt',
  'contract.schema.json',
  'lesson_bank.json',
  'package_manifest.json',
  'validation.json',
];

const String _workedBindingNote =
    'not_present_in_v1; no objective/stage inferred';

/// Parameter variants disclosed by the export (diagnostic, not equivalence).
class CandidateDuplicateReport {
  const CandidateDuplicateReport(this.repeatedRecords, this.groups);
  final int repeatedRecords;
  final List<List<String>> groups;
}

class CandidatePackage {
  const CandidatePackage({
    required this.archiveSha256,
    required this.bank,
    required this.developmentNotice,
    required this.intermediateClaimsVerified,
    required this.duplicates,
  });

  final String archiveSha256;
  final CandidateLessonBank bank;

  /// DEVELOPMENT_ONLY.txt, verbatim.
  final String developmentNotice;
  final int intermediateClaimsVerified;
  final CandidateDuplicateReport duplicates;

  /// Recorded in the manifest and refused if anything else: always false.
  bool get approvedForLearnerDistribution => false;
  String get educationalAcceptance => 'NO-GO';
  String get publicRelease => 'NO-GO';
}

String _sha(List<int> b) => sha256.convert(b).toString();

/// Loads a candidate package. [expectedArchiveSha256] is the trust anchor;
/// tests may pass another value only to exercise the inner layers.
CandidatePackage loadCandidatePackage(
  Uint8List archive, {
  String expectedArchiveSha256 = candidateArchiveSha256,
  String expectedBankSha256 = candidateBankSha256,
}) {
  final archiveSha = _sha(archive);
  if (archiveSha != expectedArchiveSha256) {
    throw const CandidateContractError(
        'archive_pin', r'$', 'archive SHA-256 is not the reviewed package');
  }
  final files = readStoredZip(archive);
  final names = files.keys.toList();
  if (names.length != candidateArchiveEntries.length ||
      !List.generate(names.length, (i) => names[i] == candidateArchiveEntries[i])
          .every((ok) => ok)) {
    throw const CandidateContractError(
        'inventory', r'$', 'archive must hold exactly the five package files');
  }

  _checkManifest(files);

  final schemaBytes = files['contract.schema.json']!;
  final bankBytes = files['lesson_bank.json']!;
  if (_sha(schemaBytes) != candidateSchemaSha256) {
    throw const CandidateContractError('schema_pin');
  }
  if (_sha(bankBytes) != expectedBankSha256) {
    throw const CandidateContractError(
        'content_identity', r'$', 'frozen candidate content changed');
  }
  final schema = CandidateSchema(decodeStrictJson(schemaBytes));
  final bank = parseCandidateLessonBank(bankBytes, schema);
  final report = _checkValidation(files['validation.json']!, bank);

  final notice = files['DEVELOPMENT_ONLY.txt']!;
  final String noticeText;
  try {
    noticeText = const Utf8Decoder(allowMalformed: false).convert(notice);
  } on FormatException {
    throw const CandidateContractError('parse', r'$', 'notice encoding');
  }
  return CandidatePackage(
    archiveSha256: archiveSha,
    bank: bank,
    developmentNotice: noticeText,
    intermediateClaimsVerified: report.$1,
    duplicates: report.$2,
  );
}

void _exactKeys(Map<String, Object?> m, Set<String> keys, String path) {
  for (final k in m.keys) {
    if (!keys.contains(k)) {
      throw CandidateContractError('schema', '$path.$k', 'unsupported field');
    }
  }
  for (final k in keys) {
    if (!m.containsKey(k)) {
      throw CandidateContractError('schema', '$path.$k', 'missing field');
    }
  }
}

void _expect(Map<String, Object?> m, String key, Object? value, String path) {
  if (!CandidateSchema.jsonEquals(m[key], value)) {
    throw CandidateContractError('package_status', '$path.$key',
        'expected ${jsonEncode(value)}');
  }
}

void _checkManifest(Map<String, Uint8List> files) {
  const path = r'$manifest';
  final raw = decodeStrictJson(files['package_manifest.json']!);
  if (raw is! Map<String, Object?>) {
    throw const CandidateContractError('schema', path, 'manifest root');
  }
  _exactKeys(raw, const {
    'approved_for_learner_distribution',
    'educational_acceptance',
    'explanation_review',
    'files',
    'isolated_development_only',
    'lesson_schema_version',
    'mathematical_verification',
    'practice_questions',
    'public_release',
    'schema_version',
    'worked_examples',
  }, path);
  if (raw['schema_version'] != candidatePackageSchemaVersion) {
    throw const CandidateContractError('schema_version', path, 'package');
  }
  if (raw['lesson_schema_version'] != candidateLessonSchemaVersion) {
    throw const CandidateContractError('schema_version', path, 'lesson bank');
  }
  _expect(raw, 'approved_for_learner_distribution', false, path);
  _expect(raw, 'educational_acceptance', 'NO-GO', path);
  _expect(raw, 'public_release', 'NO-GO', path);
  _expect(raw, 'explanation_review', 'pending', path);
  _expect(raw, 'isolated_development_only', true, path);
  _expect(raw, 'mathematical_verification', 'verified_bounded_60_items', path);
  _expect(raw, 'practice_questions', candidatePracticeCount, path);
  _expect(raw, 'worked_examples', candidateWorkedExampleCount, path);

  final listed = raw['files'];
  if (listed is! Map<String, Object?>) {
    throw const CandidateContractError('schema', '$path.files');
  }
  final payload = candidateArchiveEntries
      .where((n) => n != 'package_manifest.json')
      .toSet();
  _exactKeys(listed, payload, '$path.files');
  for (final name in payload) {
    final entry = listed[name];
    if (entry is! Map<String, Object?>) {
      throw CandidateContractError('schema', '$path.files.$name');
    }
    _exactKeys(entry, const {'bytes', 'sha256'}, '$path.files.$name');
    final bytes = files[name]!;
    if (entry['bytes'] != bytes.length || entry['sha256'] != _sha(bytes)) {
      throw CandidateContractError(
          'payload_integrity', '$path.files.$name', 'length or hash');
    }
  }
}

(int, CandidateDuplicateReport) _checkValidation(
    Uint8List bytes, CandidateLessonBank bank) {
  const path = r'$validation';
  final raw = decodeStrictJson(bytes);
  if (raw is! Map<String, Object?>) {
    throw const CandidateContractError('schema', path, 'validation root');
  }
  _exactKeys(raw, const {
    'approved_for_learner_distribution',
    'duplicates',
    'educational_acceptance',
    'explanation_review',
    'intermediate_item_claims_verified',
    'mathematical_items_verified',
    'originality_limit',
    'practice_questions',
    'profile',
    'public_release',
    'schema_version',
    'source_prose_policy',
    'supported_topics',
    'worked_example_curriculum_bindings',
    'worked_examples',
  }, path);
  _expect(raw, 'approved_for_learner_distribution', false, path);
  _expect(raw, 'educational_acceptance', 'NO-GO', path);
  _expect(raw, 'public_release', 'NO-GO', path);
  _expect(raw, 'explanation_review', 'pending', path);
  _expect(raw, 'profile', candidateProfile, path);
  _expect(raw, 'schema_version', candidateLessonSchemaVersion, path);
  _expect(raw, 'practice_questions', bank.practice.length, path);
  _expect(raw, 'worked_examples', bank.workedExamples.length, path);
  _expect(raw, 'mathematical_items_verified', bank.allItems.length, path);
  _expect(raw, 'worked_example_curriculum_bindings', _workedBindingNote, path);

  final topics = <String, int>{};
  for (final i in bank.allItems) {
    topics.update(i.topic, (n) => n + 1, ifAbsent: () => 1);
  }
  final supported = raw['supported_topics'];
  if (supported is! Map ||
      supported.length != topics.length ||
      topics.entries.any((e) => supported[e.key] != e.value)) {
    throw const CandidateContractError(
        'package_status', '$path.supported_topics', 'topic counts disagree');
  }

  final claims = raw['intermediate_item_claims_verified'];
  if (claims is! int ||
      claims != bank.allItems.fold<int>(0, (n, i) => n + i.intermediateClaims)) {
    throw const CandidateContractError('package_status',
        '$path.intermediate_item_claims_verified', 'claim total disagrees');
  }

  final dup = raw['duplicates'];
  if (dup is! Map<String, Object?>) {
    throw const CandidateContractError('schema', '$path.duplicates');
  }
  _exactKeys(dup, const {
    'exact_repeated_problem_text',
    'interpretation',
    'normalization',
    'numeric_normalized_groups',
    'numeric_normalized_repeated_records',
  }, '$path.duplicates');
  _expect(dup, 'exact_repeated_problem_text', 0, '$path.duplicates');
  final ids = {for (final i in bank.allItems) i.id};
  final groupsRaw = dup['numeric_normalized_groups'];
  final repeated = dup['numeric_normalized_repeated_records'];
  if (groupsRaw is! List || repeated is! int) {
    throw const CandidateContractError('schema', '$path.duplicates');
  }
  final groups = <List<String>>[];
  for (final g in groupsRaw) {
    if (g is! List ||
        g.length < 2 ||
        g.any((id) => id is! String || !ids.contains(id))) {
      throw const CandidateContractError('package_status',
          '$path.duplicates', 'group names an unknown item');
    }
    groups.add(List.unmodifiable(g.cast<String>()));
  }
  if (repeated != groups.fold<int>(0, (n, g) => n + g.length - 1)) {
    throw const CandidateContractError(
        'package_status', '$path.duplicates', 'repeat count disagrees');
  }
  return (claims, CandidateDuplicateReport(repeated, List.unmodifiable(groups)));
}
