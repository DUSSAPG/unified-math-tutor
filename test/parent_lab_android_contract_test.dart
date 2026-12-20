import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/dev/parent_intelligence/parent_lab_storage.dart';

void main() {
  final gradle = File('android/app/build.gradle.kts').readAsStringSync();
  final manifest =
      File('android/app/src/miParent03/AndroidManifest.xml').readAsStringSync();
  final rules = File(
          'android/app/src/miParent03/res/xml/mi_parent03_data_extraction_rules.xml')
      .readAsStringSync();
  final entry =
      File('lib/main_parent_intelligence_lab.dart').readAsStringSync();
  test(
      'independent package and exact target, existing product01 guard retained',
      () {
    expect(gradle, contains('val miParent03AppId = "$parentLabAppId"'));
    expect(gradle, contains('if (miParent03 && miProduct01)'));
    expect(gradle,
        contains('dedicated lib/main_parent_intelligence_lab.dart required'));
    expect(
        gradle,
        contains(
            'val allowedTasks = setOf("assembleDebug", "assembleProfile")'));
    expect(
        gradle,
        contains(
            'if (!miProduct01 && allDartDefines.any { it.startsWith("MI_CURR_") })'));
    expect(gradle, contains('apply(from = "mi_parent03_debug.gradle")'));
    final isolated =
        File('android/app/mi_parent03_debug.gradle').readAsStringSync();
    expect(isolated, contains("project.findProperty('miParent03') != 'true'"));
    expect(isolated,
        contains("manifest.srcFile 'src/miParent03/AndroidManifest.xml'"));
    expect(parentLabAppId, isNot('com.quantumlab.mathtutor.gb'));
    expect(parentLabAppId.endsWith('.product01'), isFalse);
    expect(parentLabAppId.endsWith('.mi19'), isFalse);
    expect(parentLabAppId.endsWith('.mi22'), isFalse);
  });
  test(
      'native manifest blocks backup, transfer and external storage permissions',
      () {
    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('android:fullBackupContent="false"'));
    expect(
        manifest,
        contains(
            'android:dataExtractionRules="@xml/mi_parent03_data_extraction_rules"'));
    expect(manifest, contains('android:usesCleartextTraffic="false"'));
    expect(manifest, contains('<queries tools:node="remove" />'));
    expect(
        manifest,
        contains(
            'android.permission.MANAGE_EXTERNAL_STORAGE" tools:node="remove"'));
    for (final domain in [
      'root',
      'file',
      'sharedpref',
      'database',
      'external'
    ]) {
      expect('domain="$domain"'.allMatches(rules).length, 2);
    }
    expect(manifest, contains('MI Parent Lab 03'));
    expect(manifest, isNot(contains('sharedUserId')));
  });
  test('runtime guard checks native identity before preparing private fixtures',
      () {
    expect(entry.indexOf('if (!BuildFlags.parentAndroidLab'),
        lessThan(entry.indexOf('PackageInfo.fromPlatform')));
    expect(entry.indexOf('PackageInfo.fromPlatform'),
        lessThan(entry.indexOf('.prepare(')));
    expect(entry, isNot(contains("import 'app/router.dart'")));
    expect(entry, isNot(contains('AppBootstrap')));
  });
  test('guard runner is dry-run only and never requests install/device tasks',
      () {
    final runner =
        File('tool/mi_parent03/check_build_guards.ps1').readAsStringSync();
    expect(runner, contains("@('--dry-run')"));
    expect(runner, isNot(contains(":app:install")));
    expect(runner, isNot(contains('adb ')));
  });
}
