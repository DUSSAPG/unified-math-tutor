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
//
// MI-PRODUCT-04: on Android the only readable location is the isolated
// product01 app's private files directory ([product01CandidateArchivePath]),
// filled by tool/mi_product04/deliver_candidate_archive.sh. There is no
// fallback to external, shared or temporary storage.
import 'dart:typed_data';

import 'candidate_package_source_stub.dart'
    if (dart.library.io) 'candidate_package_source_io.dart' as platform;

const String candidatePackagePathDefine =
    String.fromEnvironment('MI_CURR_CANDIDATE_PACKAGE');

/// The isolated developer identity (MI-PRODUCT-01) and its app-private
/// archive location. The Gradle guard accepts this exact define value only.
const String product01AppId = 'com.quantumlab.mathtutor.gb.product01';
const String product01CandidateArchivePath =
    '/data/user/0/$product01AppId/files/mi_curr/candidate-package.zip';

/// Why [path] may not be read on Android, or null if it is the app-private
/// product01 location. Shared, external and temporary storage are refused.
String? androidCandidatePathProblem(String path) =>
    path == product01CandidateArchivePath
        ? null
        : "On Android the candidate package is read only from this app's "
            'private storage ($product01CandidateArchivePath), never from shared or '
            'external storage.';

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
