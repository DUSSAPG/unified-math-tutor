// MI-INT-02E (D-1): the Flutter GPU opt-in exists only for authorised 3D
// debug/profile builds. Source-level guard; the packaged-APK check is
// scripts/check_flutter_gpu_apk.py (run on every built artefact).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _key = 'io.flutter.embedding.android.EnableFlutterGPU';
const _overlay = 'android/app/src/flightPath3dGpu/AndroidManifest.xml';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('main, debug and profile manifests never enable Flutter GPU', () {
    for (final path in [
      'android/app/src/main/AndroidManifest.xml',
      'android/app/src/debug/AndroidManifest.xml',
      'android/app/src/profile/AndroidManifest.xml',
    ]) {
      expect(_read(path), isNot(contains('EnableFlutterGPU')), reason: path);
    }
  });

  test('the overlay is the only manifest with the key', () {
    final hits = Directory('android/app/src')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.xml'))
        .where((f) => f.readAsStringSync().contains('EnableFlutterGPU'))
        .map((f) => f.path.replaceAll(r'\', '/'))
        .toList();
    expect(hits, [endsWith(_overlay.substring('android/app/'.length))]);
  });

  test('the overlay adds exactly one meta-data and nothing else', () {
    final xml = _read(_overlay)
        .replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');
    expect(RegExp(r'<meta-data\b').allMatches(xml).length, 1);
    expect(xml, contains('android:name="$_key"'));
    expect(xml, contains('android:value="true"'));
    for (final forbidden in [
      '<activity',
      '<intent-filter',
      '<data ',
      '<uses-permission',
      '<provider',
      '<receiver',
      '<service',
    ]) {
      expect(xml, isNot(contains(forbidden)), reason: forbidden);
    }
  });

  test('Gradle merges the overlay only for flagged debug/profile variants', () {
    final gradle = _read('android/app/build.gradle.kts');
    expect(gradle,
        contains('val flutterGpuOverlayManifest = "src/flightPath3dGpu/AndroidManifest.xml"'));
    expect(gradle,
        contains('val flutterGpuBuildTypes = setOf("debug", "profile")'));
    expect(
        gradle,
        contains('decodedDartDefines()["FLIGHT_PATH_3D_PROTOTYPE"] == "true"'));
    expect(
        gradle,
        contains('if (flightPath3dPrototype && '
            'variant.buildType in flutterGpuBuildTypes)'));
    expect(gradle,
        contains('variant.sources.manifests.addStaticManifestFile(flutterGpuOverlayManifest)'));
    // Exactly one place adds the overlay, and the overlay is not a source set.
    // (MI-PRODUCT-01 adds a second, label-only overlay for its isolated
    // identity; it is covered by test/mi_product01_gating_test.dart.
    // MI-DEVICE-12 adds a third, label-only overlay for the family-test
    // identity; covered by test/mi_device12_family_identity_test.dart.)
    expect('addStaticManifestFile(flutterGpuOverlayManifest)'.allMatchesIn(gradle),
        1);
    expect('addStaticManifestFile'.allMatchesIn(gradle), 3);
    expect(gradle, isNot(contains('sourceSets')));
    // The key itself lives only in the overlay manifest, never in code.
    final code = gradle
        .split('\n')
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');
    expect(code, isNot(contains('EnableFlutterGPU')));
  });

  test('the Gradle flag mirrors BuildFlags (same define name)', () {
    final flags = _read('lib/core/config/build_flags.dart');
    expect(flags, contains("'FLIGHT_PATH_3D_PROTOTYPE'"));
    expect(flags, contains('flightPath3dPrototype && !kReleaseMode'));
  });
}

extension on String {
  int allMatchesIn(String s) => allMatches(s).length;
}
