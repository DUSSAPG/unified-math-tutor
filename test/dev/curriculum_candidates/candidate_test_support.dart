// Shared fixtures for the MI-CURR-04 tests.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_archive.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_contract.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_package.dart';

const String candidateFixturePath =
    'dev_content/mi_curr_03/candidate-package.zip';

Uint8List? _archive;
Uint8List candidateArchiveBytes() =>
    _archive ??= File(candidateFixturePath).readAsBytesSync();

Map<String, Uint8List> candidateFiles() =>
    readStoredZip(candidateArchiveBytes());

CandidatePackage? _pkg;
CandidatePackage candidatePackage() =>
    _pkg ??= loadCandidatePackage(candidateArchiveBytes());

CandidateSchema candidateSchema() =>
    CandidateSchema(decodeStrictJson(candidateFiles()['contract.schema.json']!));

/// A fresh, mutable copy of the lesson bank.
Map<String, dynamic> bankJson() =>
    jsonDecode(utf8.decode(candidateFiles()['lesson_bank.json']!))
        as Map<String, dynamic>;

Uint8List encodeJson(Object? value) =>
    Uint8List.fromList(utf8.encode(jsonEncode(value)));

String sha(List<int> b) => sha256.convert(b).toString();

/// Writes a stored-only ZIP like the package's. [patch] may edit raw bytes.
Uint8List writeStoredZip(List<(String, List<int>)> entries,
    {int method = 0, int flags = 0}) {
  final out = BytesBuilder();
  final central = BytesBuilder();
  void u16(BytesBuilder b, int v) => b.add([v & 0xFF, (v >> 8) & 0xFF]);
  void u32(BytesBuilder b, int v) =>
      b.add([v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF]);
  for (final (name, data) in entries) {
    final nameBytes = ascii.encode(name);
    final crc = crc32(data);
    final offset = out.length;
    u32(out, 0x04034b50);
    u16(out, 20);
    u16(out, flags);
    u16(out, method);
    u16(out, 0);
    u16(out, 0x21);
    u32(out, crc);
    u32(out, data.length);
    u32(out, data.length);
    u16(out, nameBytes.length);
    u16(out, 0);
    out.add(nameBytes);
    out.add(data);

    u32(central, 0x02014b50);
    u16(central, 0x0314);
    u16(central, 20);
    u16(central, flags);
    u16(central, method);
    u16(central, 0);
    u16(central, 0x21);
    u32(central, crc);
    u32(central, data.length);
    u32(central, data.length);
    u16(central, nameBytes.length);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u32(central, 0x81A40000);
    u32(central, offset);
    central.add(nameBytes);
  }
  final cdOffset = out.length;
  final cd = central.takeBytes();
  out.add(cd);
  u32(out, 0x06054b50);
  u16(out, 0);
  u16(out, 0);
  u16(out, entries.length);
  u16(out, entries.length);
  u32(out, cd.length);
  u32(out, cdOffset);
  u16(out, 0);
  return out.takeBytes();
}

/// The package's entries with [replace] applied; the manifest is re-hashed
/// unless [rehashManifest] is false, imitating a careful tamperer.
List<(String, List<int>)> packageEntries(
    {Map<String, List<int>> replace = const {}, bool rehashManifest = true}) {
  final files = {...candidateFiles(), ...replace.map((k, v) =>
      MapEntry(k, Uint8List.fromList(v)))};
  if (rehashManifest && !replace.containsKey('package_manifest.json')) {
    final m = jsonDecode(utf8.decode(files['package_manifest.json']!))
        as Map<String, dynamic>;
    for (final name in (m['files'] as Map).keys) {
      m['files'][name] = {
        'bytes': files[name]!.length,
        'sha256': sha(files[name]!),
      };
    }
    files['package_manifest.json'] = encodeJson(m);
  }
  return [for (final n in candidateArchiveEntries) (n, files[n]!)];
}

/// Asserts [body] throws a [CandidateContractError] with [code].
void expectRefused(void Function() body, String code) {
  expect(body, throwsA(isA<CandidateContractError>().having(
      (e) => e.code, 'code', code)));
}
