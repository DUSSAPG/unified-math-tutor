import 'dart:typed_data';

import 'candidate_package_source.dart';

/// Platforms without file access cannot load the developer package.
Future<Uint8List> readFileBytes(String path) async =>
    throw const CandidatePackageUnavailable(
        'This platform cannot read a local candidate package.');
