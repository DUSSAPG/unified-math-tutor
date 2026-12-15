import 'dart:io';
import 'dart:typed_data';

import 'candidate_contract.dart';
import 'candidate_package_source.dart';

/// Reads at most [candidateMaxBytes] * 2 bytes; the archive is ~1.5 MB.
Future<Uint8List> readFileBytes(String path) async {
  final file = File(path);
  if (!await file.exists()) {
    throw CandidatePackageUnavailable('No candidate package at $path.');
  }
  if (await file.length() > candidateMaxBytes * 2) {
    throw const CandidateContractError(
        'resource_limit', r'$', 'archive too large');
  }
  return file.readAsBytes();
}
