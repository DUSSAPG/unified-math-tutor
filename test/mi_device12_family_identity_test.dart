import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// MI-DEVICE-12: source-level contract for the isolated family-test Android
/// identity. The real refusals run in Gradle; these checks stop the guards
/// from being weakened unnoticed.
void main() {
  final gradle = File('android/app/build.gradle.kts').readAsStringSync();
  final label =
      File('android/app/src/miFamily01/AndroidManifest.xml').readAsStringSync();

  test('family identity is opt-in, distinct and mutually exclusive', () {
    expect(gradle, contains('providers.gradleProperty("miFamily01")'));
    expect(gradle,
        contains('val miFamily01AppId = "com.quantumlab.mathtutor.gb.family01"'));
    expect(gradle, contains('if (miFamily01 && (miProduct01 || miParent03))'));
    expect(gradle, contains('else if (miFamily01) miFamily01AppId else if (miProduct01)'));
    expect(
        gradle,
        contains(
            'if (miFamily01 && android.defaultConfig.applicationId != miFamily01AppId)'));
  });

  test('family build is debug-only main.dart with exactly ENV=prod', () {
    expect(gradle, contains('!= "assembleDebug"'));
    expect(gradle, contains('rootProject.file("../lib/main.dart")'));
    expect(gradle, contains('if (allDartDefines != listOf("ENV=prod"))'));
    // Developer-only defines stay refused outside their own identities.
    expect(gradle,
        contains('if (!miProduct01 && allDartDefines.any { it.startsWith("MI_CURR_") })'));
    expect(gradle,
        contains('if (!miParent03 && allDartDefines.any { it.startsWith("MI_PARENT_") })'));
  });

  test('family label overlay is label-only and debug-only', () {
    expect(gradle, contains('if (miFamily01 && variant.buildType == "debug")'));
    expect(label, contains('android:label="MI Family Test"'));
    expect(label, isNot(contains('<activity')));
    expect(label, isNot(contains('uses-permission')));
    expect(label, isNot(contains('intent-filter')));
  });
}
