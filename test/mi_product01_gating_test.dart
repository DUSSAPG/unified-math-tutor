import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/core/config/build_flags.dart';
import 'package:unified_math_tutor/dev/verified_practice/verified_practice_boundary.dart';

/// MI-PRODUCT-01 Phase 6: feature gating and production isolation of the
/// consolidated developer build.
void main() {
  String read(String p) => File(p).readAsStringSync().replaceAll('\r\n', '\n');

  List<File> dartFilesUnder(String dir) => Directory(dir)
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  String rel(File f) => f.path.replaceAll('\\', '/');

  group('3D lab and challenges stay developer-only', () {
    // Default-build assertion: meaningless when the product01 defines are
    // passed on purpose (MI-PRODUCT-04 flagged host run).
    test('this host build has no 3D route and no developer entry', skip: BuildFlags.flightPath3dPrototype, () {
      expect(BuildFlags.flightPath3dPrototype, isFalse);
      expect(BuildFlags.flightPath3dDevEntry, isFalse);
      final paths = <String>[];
      void walk(List<RouteBase> routes, String prefix) {
        for (final r in routes) {
          if (r is GoRoute) {
            final p = r.path.startsWith('/') ? r.path : '$prefix/${r.path}';
            paths.add(p);
            walk(r.routes, p);
          } else {
            walk(r.routes, prefix);
          }
        }
      }

      walk(appRouter.configuration.routes, '');
      expect(paths.where((p) => p.contains('flight-path-lab-3d')), isEmpty);
    });

    test('the route is registered only behind flightPath3dDevEntry', () {
      final router = read('lib/app/router.dart');
      final i = router.indexOf('const FlightPathLab3DScreen()');
      expect(i, greaterThan(0));
      final guard = router.lastIndexOf('if (BuildFlags.flightPath3dDevEntry)', i);
      expect(guard, greaterThan(0));
      expect(i - guard, lessThan(200));
    });

    test('release builds can never enable the entry', () {
      expect(
          BuildFlags.flightPath3dDevEntryAllowed(
              prototypeFlag: true, releaseMode: true),
          isFalse);
    });

    test('the challenges are imported only by the 3D lab screen', () {
      final importers = dartFilesUnder('lib')
          .where((f) => f.readAsStringSync().contains('flight_math_challenges'))
          .map(rel)
          .toSet();
      expect(importers, {
        'lib/features/flight_path_3d/flight_math_challenges_panel.dart',
        'lib/features/flight_path_3d/flight_path_lab_3d_screen.dart',
      });
    });
  });

  group('verified tutor boundary is not wired into the product', () {
    test('no lib file imports the boundary or the tutor package', () {
      for (final f in dartFilesUnder('lib')) {
        final src = f.readAsStringSync();
        if (!rel(f).startsWith('lib/dev/verified_practice/')) {
          expect(src, isNot(contains('verified_practice_boundary')),
              reason: rel(f));
        }
        expect(src, isNot(contains('package:mi_verified_tutor')),
            reason: rel(f));
      }
      expect(read('pubspec.yaml'), isNot(contains('mi_verified_tutor')));
      expect(Directory('packages/mi_verified_tutor').existsSync(), isFalse);
      expect(Directory('lib/dev/verified_tutor').existsSync(), isFalse);
    });

    test('no secure storage, keystore or auth dependency was added', () {
      final pubspec = read('pubspec.yaml');
      for (final dep in [
        'flutter_secure_storage',
        'firebase_auth',
        'google_sign_in',
        'local_auth',
        'cryptography',
        'pointycastle',
      ]) {
        expect(pubspec, isNot(contains('$dep:')), reason: dep);
      }
    });
  });

  group('isolated Android identity', () {
    final gradle = read('android/app/build.gradle.kts');

    test('production id stays the default; product01 is opt-in only', () {
      expect(
          gradle,
          contains('if (miProduct01) "com.quantumlab.mathtutor.gb.product01" '
              'else "com.quantumlab.mathtutor.gb"'));
      expect(gradle,
          contains('providers.gradleProperty("miProduct01").orNull'));
      expect(gradle,
          contains('throw GradleException("miProduct01 must be omitted or exactly true")'));
      final code = gradle
          .split('\n')
          .where((l) => !l.trimLeft().startsWith('//'))
          .join('\n');
      expect(code, isNot(contains('.mi19')));
      expect(code, isNot(contains('.mi22')));
    });

    test('product01 is debug/profile only with exactly ENV=prod + 3D flag',
        () {
      expect(gradle,
          contains('val allowedTasks = setOf("assembleDebug", "assembleProfile")'));
      expect(gradle,
          contains('val expected = listOf("ENV=prod", "FLIGHT_PATH_3D_PROTOTYPE=true")'));
      expect(gradle,
          contains('if (miProduct01 && variant.buildType in flutterGpuBuildTypes)'));
    });

    test('the product01 overlay only renames the launcher label', () {
      final overlay = read('android/app/src/miProduct01/AndroidManifest.xml');
      final code = overlay.replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');
      expect(code, contains('android:label="MI Product 01 (dev)"'));
      expect(code, contains('tools:replace="android:label"'));
      for (final banned in [
        '<uses-permission',
        '<activity',
        '<provider',
        '<service',
        '<receiver',
        'intent-filter',
        'EnableFlutterGPU',
      ]) {
        expect(code, isNot(contains(banned)), reason: banned);
      }
      final main = read('android/app/src/main/AndroidManifest.xml');
      expect(main, contains('android:label="Math Intelligence"'));
    });
  });

  group('boundary contract (host only)', () {
    ReviewedProblem problem({
      String topic = 'bearings',
      bool verified = true,
      bool reviewed = true,
      ExplanationReview review = ExplanationReview.pending,
    }) =>
        ReviewedProblem(
          problemId: 'p1',
          topicId: topic,
          prompt: 'Turn clockwise from 000° to 090°.',
          mathematicallyVerified: verified,
          curriculumReviewed: reviewed,
          explanation: const ['A quarter turn clockwise from north is 090°.'],
          explanationReview: review,
        );

    late InMemoryAttemptRecorder recorder;
    late VerifiedPracticeBoundary boundary;
    setUp(() {
      recorder = InMemoryAttemptRecorder();
      boundary = VerifiedPracticeBoundary(
          graders: [_BearingGrader()], recorder: recorder);
    });

    test('unsupported, unverified and unreviewed problems are refused', () {
      expect(boundary.toPracticeItem(problem(topic: 'calculus')).refusal,
          PracticeRefusal.unsupportedTopic);
      expect(boundary.toPracticeItem(problem(verified: false)).refusal,
          PracticeRefusal.notMathematicallyVerified);
      expect(boundary.toPracticeItem(problem(reviewed: false)).refusal,
          PracticeRefusal.notCurriculumReviewed);
      expect(boundary.toPracticeItem(problem()).item, isNotNull);
    });

    test('grades deterministically and records only graded attempts', () {
      final item = boundary.toPracticeItem(problem()).item!;
      expect(boundary.submit(item, '90'), VerifiedGrade.correct);
      expect(boundary.submit(item, '180'), VerifiedGrade.incorrect);
      expect(boundary.submit(item, 'east'), VerifiedGrade.unreadable);
      expect(recorder.attempts.map((a) => a.grade),
          [VerifiedGrade.correct, VerifiedGrade.incorrect]);
    });

    test('pending and rejected explanations are never displayable', () {
      for (final r in [ExplanationReview.pending, ExplanationReview.rejected]) {
        final item = boundary.toPracticeItem(problem(review: r)).item!;
        expect(boundary.displayableExplanation(item), isEmpty);
      }
      final approved =
          boundary.toPracticeItem(problem(review: ExplanationReview.approved));
      expect(boundary.displayableExplanation(approved.item!), hasLength(1));
    });
  });
}

/// Test-only grader backed by the flight Challenge A rules.
class _BearingGrader implements DeterministicGrader {
  @override
  String get topicId => 'bearings';

  @override
  VerifiedGrade grade(PracticeItem item, String learnerInput) {
    final v = double.tryParse(learnerInput.trim());
    if (v == null) return VerifiedGrade.unreadable;
    return v == 90 ? VerifiedGrade.correct : VerifiedGrade.incorrect;
  }
}
