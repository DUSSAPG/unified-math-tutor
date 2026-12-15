import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_package.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_lesson_bank.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_package_source.dart';

import 'candidate_test_support.dart';

/// MI-PRODUCT-04 Phases 3 and 5: app-private archive delivery and the
/// product01 Gradle build guard (source-level; the real Gradle refusals are
/// recorded in docs/integration/MI_PRODUCT_04_INTEGRATED_READINESS.md).
void main() {
  String read(String p) => File(p).readAsStringSync().replaceAll('\r\n', '\n');
  final gradle = read('android/app/build.gradle.kts');
  final script = read('tool/mi_product04/deliver_candidate_archive.sh');

  group('app-private archive location', () {
    test('the only Android path is product01 app-private storage', () {
      expect(product01AppId, 'com.quantumlab.mathtutor.gb.product01');
      expect(product01CandidateArchivePath,
          '/data/user/0/com.quantumlab.mathtutor.gb.product01/files/mi_curr/candidate-package.zip');
      expect(androidCandidatePathProblem(product01CandidateArchivePath), isNull);
    });

    test('shared, external, temporary and foreign paths are refused', () {
      for (final p in [
        '/sdcard/candidate-package.zip',
        '/storage/emulated/0/Download/candidate-package.zip',
        '/storage/emulated/0/Android/data/com.quantumlab.mathtutor.gb.product01/files/mi_curr/candidate-package.zip',
        '/data/local/tmp/candidate-package.zip',
        '/data/user/0/com.quantumlab.mathtutor.gb/files/mi_curr/candidate-package.zip',
        '/data/user/0/com.quantumlab.mathtutor.gb.product01/files/mi_curr/../x.zip',
        '/data/user/0/com.quantumlab.mathtutor.gb.product01/cache/candidate-package.zip',
        '',
      ]) {
        expect(androidCandidatePathProblem(p), isNotNull, reason: p);
      }
    });

    test('the Gradle-pinned path is the same constant', () {
      expect(gradle, contains('"MI_CURR_CANDIDATE_PACKAGE=/data/user/0/\$miProduct01AppId/files/mi_curr/candidate-package.zip"'));
      expect(gradle, contains('val miProduct01AppId = "$product01AppId"'));
    });
  });

  group('delivery script', () {
    test('targets only product01, pins the archive hash and stages nothing',
        () {
      expect(script, contains('APP_ID="$product01AppId"'));
      expect(script, contains('PIN="$candidateArchiveSha256"'));
      expect(script, contains('exec-in run-as "\$APP_ID"'));
      expect(script, contains('DEST="\$DEST_DIR/candidate-package.zip"'));
      expect(script, contains('DEST_DIR="files/mi_curr"'));
      final code = script
          .split('\n')
          .where((l) => !l.trimLeft().startsWith('#'))
          .join('\n');
      for (final banned in [
        'sdcard',
        '/storage',
        '/data/local/tmp',
        'adb push',
        ' push ',
        ' install ',
        'uninstall',
        'pm clear',
        'logcat',
      ]) {
        expect(code, isNot(contains(banned)), reason: banned);
      }
      // Never the production identity.
      expect(RegExp(r'com\.quantumlab\.mathtutor\.gb(?!\.product01)')
          .hasMatch(code), isFalse);
    });

    test('verifies the hash on the device before moving into place', () {
      final verify = script.indexOf('device_sha=');
      final move = script.indexOf('mv -f "\$PARTIAL" "\$DEST"');
      expect(verify, greaterThan(0));
      expect(move, greaterThan(verify));
      expect(script, contains('rm -f "\$PARTIAL"'));
    });

    test('the host check passes on the repository archive', () {
      final r = Process.runSync(
          'bash', ['tool/mi_product04/deliver_candidate_archive.sh', '--check']);
      expect(r.exitCode, 0, reason: '${r.stdout}${r.stderr}');
      expect('${r.stdout}', contains(candidateArchiveSha256));
    }, skip: Process.runSync('bash', ['-c', 'command -v sha256sum'])
            .exitCode !=
        0);
  });

  group('product01 Gradle guard (source)', () {
    test('viewer defines are accepted only together, only in product01', () {
      expect(gradle, contains('val expectedWithViewer = expected + miCurrViewerDefines'));
      expect(gradle, contains('"MI_CURR_CANDIDATE_VIEWER=true"'));
      expect(gradle,
          contains('if (!miProduct01 && allDartDefines.any { it.startsWith("MI_CURR_") })'));
    });

    test('entrypoint, task, identity and asset checks are present', () {
      expect(gradle, contains('throw GradleException("MI-PRODUCT-01 requires the lib/main.dart entrypoint")'));
      expect(gradle, contains('val allowedTasks = setOf("assembleDebug", "assembleProfile")'));
      expect(gradle, contains('if (miProduct01 && android.defaultConfig.applicationId != miProduct01AppId)'));
      expect(gradle, contains('for (banned in listOf("dev_content", "candidate-package", "lesson_bank"))'));
    });
  });

  group('candidate package integrity (Phase 6)', () {
    test('60 intact candidates: 40 practice, 20 worked, all educator-pending', () {
      final bank = candidatePackage().bank;
      expect(bank.practice, hasLength(40));
      expect(bank.workedExamples, hasLength(20));
      expect({
        ...bank.practice.map((q) => q.id),
        ...bank.workedExamples.map((w) => w.id),
      }, hasLength(60));
      expect(
          bank.practice
              .every((q) => q.educatorReview == EducatorReviewStatus.pending),
          isTrue);
    });

    test('the 16 beyond-GCSE items stay outside the initial KS3 pilot', () {
      final practice = candidatePackage().bank.practice;
      final ks3Pilot =
          practice.where((q) => q.binding!.level == 'KS3 candidate').toList();
      final enrichment =
          practice.where((q) => q.binding!.isEnrichment).toList();
      expect(ks3Pilot, hasLength(24));
      expect(enrichment, hasLength(16));
      expect(ks3Pilot.map((q) => q.binding!.objectiveId).toSet(),
          {'MI.ENG.KS3.ALG.07', 'MI.ENG.KS3.PRB.03'});
      expect(enrichment.map((q) => q.binding!.objectiveId).toSet(),
          {'MI.ENG.ALEVEL.D1'});
      expect(ks3Pilot.toSet().intersection(enrichment.toSet()), isEmpty);
    });
  });
}
