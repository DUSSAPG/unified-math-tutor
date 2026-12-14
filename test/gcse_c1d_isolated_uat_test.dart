import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/uat/gcse_c1d/gcse_c1d_assembly.dart';
import 'package:unified_math_tutor/uat/gcse_c1d/gcse_c1d_embedded_sources.g.dart';

import 'support/gcse_c1a_fixture.dart';
import 'support/gcse_c1b_draft.dart';
import 'support/gcse_c1c_overlay.dart';

/// GCSE-C1D: the isolated UAT assembly reuses C1B and C1C unchanged, keeps
/// both review alternatives, and stays out of production.
void main() {
  const en = Locale('en', 'GB');

  group('reuse without rewriting', () {
    test('embedded sources are verbatim copies of the repository files', () {
      expect(allSources, hasLength(5));
      for (final s in allSources) {
        final disk =
            File(s.path).readAsStringSync().replaceAll('\r\n', '\n');
        expect(s.text, disk, reason: '${s.path}: re-run the embed tool');
        expect(sha256.convert(utf8.encode(s.text)).toString(), s.sha256,
            reason: s.path);
      }
    });

    test('the C1B copies are the exact files the C1C overlay pins', () {
      final pins = overlay()['appliesTo'] as Map<String, dynamic>;
      expect(c1bStructure.path, pins['structure']);
      expect(c1bStructure.sha256, pins['structureSha256']);
      expect(c1bText.path, pins['text']);
      expect(c1bText.sha256, pins['textSha256']);
      expect(sha256OfFileLf(draftStructurePath), pins['structureSha256']);
      expect(sha256OfFileLf(draftTextPath), pins['textSha256']);
    });

    test('assembly equals the C1C overlay merge used by the C1C tests', () {
      expect(gcseC1dStructure(), overlaidStructure());
      expect(gcseC1dText(), overlaidText());
    });

    test('the assembled lesson binds with recap, diagrams and spoken text',
        () {
      final lesson = Lesson.bind(gcseC1dStructure(), gcseC1dText());
      expect(lesson.lessonId, gcseC1dLessonId);
      expect(lesson.lessonId, proposedLessonId());
      expect(lesson.usesRecap, isTrue);
      expect(lesson.hasQuestions, isFalse);
      expect(lesson.workedExamples, hasLength(7));
      expect(
          lesson.workedExamples.fold<int>(0, (n, e) => n + e.diagrams.length),
          7);
      expect(lesson.curriculumObjectiveIds, [draftCurriculumMarker]);
      expect(lesson.objectives.map((o) => o.curriculumObjectiveId).toSet(),
          {draftCurriculumMarker});
    });
  });

  group('review alternatives', () {
    final lesson = Lesson.bind(gcseC1dStructure(), gcseC1dText());
    final contract = gcseC1dSlotContract();

    test('both C1C profiles are offered and neither is selected', () {
      expect(gcseC1dProfiles, contract.profiles.keys.toList());
      expect(contract.selectedProfile, isNull);
    });

    test('each alternative applies through the real slot contract', () {
      expect(
          lesson
              .selectWorkedExamples(contract, 'c1a_five_slots')
              .workedExamples
              .map((e) => e.id),
          contract.profiles['c1a_five_slots']);
      expect(
          lesson
              .selectWorkedExamples(contract, 'c1b_seven_examples')
              .workedExamples
              .map((e) => e.id),
          contract.profiles['c1b_seven_examples']);
    });

    test('the profile catalog refuses to load the draft with no choice',
        () async {
      final (catalog, _) = gcseC1dServices(
          parent: DiskBundle(const {}),
          environment: LessonBuildEnvironment.uat);
      expect(catalog.profile, isNull);
      await expectLater(
          catalog.load(gcseC1dLessonId, en), throwsA(isA<StateError>()));
      catalog.profile = 'c1a_five_slots';
      expect((await catalog.load(gcseC1dLessonId, en)).workedExamples,
          hasLength(5));
      catalog.profile = 'c1b_seven_examples';
      expect((await catalog.load(gcseC1dLessonId, en)).workedExamples,
          hasLength(7));
      // Other lessons pass through unchanged.
      final ratio = await catalog.load('lc1_ks3_ratio_foundations', en);
      expect(ratio.lessonId, 'lc1_ks3_ratio_foundations');
    });
  });

  group('availability', () {
    test('only the uat entry of the configuration changes', () {
      final committed = File(configAsset).readAsStringSync();
      final before = jsonDecode(committed) as Map<String, dynamic>;
      final after =
          jsonDecode(gcseC1dConfig(committed)) as Map<String, dynamic>;
      final envBefore = before['environments'] as Map<String, dynamic>;
      final envAfter = after['environments'] as Map<String, dynamic>;
      expect(envAfter['development'], envBefore['development']);
      expect(envAfter['production'], envBefore['production']);
      expect((envAfter['uat'] as Map)['enabledLessons'],
          [...(envBefore['uat'] as Map)['enabledLessons'], gcseC1dLessonId]);
    });

    for (final env in LessonBuildEnvironment.values) {
      test('UAT services in ${env.name}', () async {
        final (_, availability) =
            gcseC1dServices(parent: DiskBundle(const {}), environment: env);
        final d = await availability.decisionFor(gcseC1dLessonId);
        expect(
            d.reason,
            env == LessonBuildEnvironment.uat
                ? LessonAvailabilityReason.enabledForReviewTesting
                : LessonAvailabilityReason.notEnabled);
      });
    }

    test('the real app services never offer the lesson', () async {
      for (final env in LessonBuildEnvironment.values) {
        final a = LessonAvailabilityService(
            bundle: DiskBundle(const {}), environment: env);
        expect((await a.decisionFor(gcseC1dLessonId)).available, isFalse,
            reason: env.name);
      }
    });
  });

  group('production isolation', () {
    Set<String> reachableFrom(String entry) {
      final seen = <String>{};
      final todo = [entry];
      final directive =
          RegExp(r'''^\s*(?:import|export|part)\s+['"]([^'"]+)['"]''',
              multiLine: true);
      while (todo.isNotEmpty) {
        final file = todo.removeLast();
        if (!seen.add(file)) continue;
        final src = File(file).readAsStringSync();
        for (final m in directive.allMatches(src)) {
          final uri = m.group(1)!;
          const pkg = 'package:unified_math_tutor/';
          final String target;
          if (uri.startsWith(pkg)) {
            target = 'lib/${uri.substring(pkg.length)}';
          } else if (!uri.contains(':')) {
            target = Uri.parse(file).resolve(uri).path;
          } else {
            continue; // dart: and other packages
          }
          expect(File(target).existsSync(), isTrue,
              reason: '$file imports $uri, resolved to $target');
          todo.add(target);
        }
      }
      return seen;
    }

    test('lib/main.dart cannot reach anything under lib/uat/', () {
      final reached = reachableFrom('lib/main.dart');
      expect(reached.length, greaterThan(100),
          reason: 'the import walk must actually follow the app');
      expect(reached.where((f) => f.startsWith('lib/uat/')), isEmpty);
    });

    test('the UAT entry point does reach the assembly', () {
      final reached = reachableFrom('lib/uat/gcse_c1d/main_gcse_c1d_uat.dart');
      expect(reached, contains('lib/uat/gcse_c1d/gcse_c1d_assembly.dart'));
      expect(reached,
          contains('lib/uat/gcse_c1d/gcse_c1d_embedded_sources.g.dart'));
    });

    test('nothing outside lib/uat/ imports it', () {
      for (final f in Directory('lib').listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.dart')) continue;
        final p = f.path.replaceAll('\\', '/');
        if (p.startsWith('lib/uat/')) continue;
        expect(f.readAsStringSync().contains('uat/gcse_c1d'), isFalse,
            reason: p);
      }
    });

    test('no lesson asset, index row, config entry or pubspec asset', () {
      final assetsHit = Directory('assets')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.contains('gcse_ks4_counting'));
      expect(assetsHit, isEmpty);
      expect(File(indexAsset).readAsStringSync(),
          isNot(contains(gcseC1dLessonId)));
      expect(File(configAsset).readAsStringSync(),
          isNot(contains(gcseC1dLessonId)));
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, isNot(contains('uat')));
      expect(pubspec, isNot(contains('learning_architecture')));
      expect(File('android/app/build.gradle.kts').readAsStringSync(),
          isNot(contains('applicationIdSuffix')),
          reason: 'the UAT identity is a local, uncommitted build setting');
    });

    test('the release build gate still builds lib/main.dart for prod', () {
      final gate = File('scripts/release_build_gate.py').readAsStringSync();
      expect(
          gate,
          contains('cmd = ["flutter", "build", target, "--release", '
              '"--dart-define=ENV=prod"]'));
      expect(gate, isNot(contains('"-t"')));
      expect(gate, isNot(contains('--target-file')));
      expect(gate, isNot(contains('lib/uat')));
    });
  });
}
