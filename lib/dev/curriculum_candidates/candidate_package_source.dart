// MI-CURR-04: where the developer viewer reads the candidate archive from.
//
// The archive is deliberately NOT a pubspec asset: this product has no build
// flavours, so an asset would ship in every APK, including release. The
// developer supplies a file path at build time instead:
//
//   --dart-define=MI_CURR_CANDIDATE_VIEWER=true
//   --dart-define=MI_CURR_CANDIDATE_PACKAGE=<path to candidate-package.zip>
//
// The repository copy is dev_content/mi_curr_03/candidate-package.zip. Bytes
// are verified against the pinned archive hash before anything is shown.
import 'dart:typed_data';

import 'candidate_package_source_stub.dart'
    if (dart.library.io) 'candidate_package_source_io.dart' as platform;

const String candidatePackagePathDefine =
    String.fromEnvironment('MI_CURR_CANDIDATE_PACKAGE');

class CandidatePackageUnavailable implements Exception {
  const CandidatePackageUnavailable(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Reads the archive bytes from [path] (default: the build-time define).
Future<Uint8List> readCandidateArchive([String path = candidatePackagePathDefine]) {
  if (path.isEmpty) {
    throw const CandidatePackageUnavailable(
        'No package path was set. Build with '
        '--dart-define=MI_CURR_CANDIDATE_PACKAGE=<path to candidate-package.zip>.');
  }
  return platform.readFileBytes(path);
}
