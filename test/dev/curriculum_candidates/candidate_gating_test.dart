import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/core/config/build_flags.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/candidate_package.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/curriculum_candidates_dev_entry.dart';
import 'package:unified_math_tutor/dev/curriculum_candidates/curriculum_candidates_screen.dart';
import 'package:unified_math_tutor/shared/theme/app_theme.dart';

import 'candidate_test_support.dart';

/// MI-CURR-04 Phases 3, 5 and 6: developer-only gating, independence from
/// learner systems, and keeping the package out of the app bundle.
void main() {
  String read(String p) => File(p).readAsStringSync().replaceAll('\r\n', '\n');
  String rel(File f) => f.path.replaceAll('\\', '/');
  List<File> dartFilesUnder(String dir) => Directory(dir)
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  const dir = 'lib/dev/curriculum_candidates/';

  group('developer-only gating', () {
    test('the route exists exactly when the gate is open', () {
      // Default host runs: closed. Re-run with
      // --dart-define=MI_CURR_CANDIDATE_VIEWER=true for the open case.
      expect(BuildFlags.curriculumCandidateViewer,
          BuildFlags.curriculumCandidateViewerFlag);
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
      expect(paths.where((p) => p.contains('curriculum-candidates')).toList(),
          BuildFlags.curriculumCandidateViewer
              ? [curriculumCandidatesLocation]
              : isEmpty);
    });

    testWidgets('with the gate open, the viewer opens from its route',
        (tester) async {
      appRouter.go(curriculumCandidatesLocation);
      await tester.pumpWidget(MaterialApp.router(
          theme: AppTheme.light(), routerConfig: appRouter));
      for (var i = 0; i < 20; i++) {
        // With a package path defined (the MI-PRODUCT-04 product01 run) the
        // screen does real file I/O, which fake time alone never completes.
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Curriculum candidates'), findsOneWidget);
      // No package exists at the path (none, or the Android app-private path
      // on the host), so nothing is shown.
      expect(find.text('No candidate package'), findsOneWidget);
      expect(find.byKey(const Key('curriculumCandidatesList')), findsNothing);
      appRouter.go('/home');
    }, skip: !BuildFlags.curriculumCandidateViewer);

    test('the route is registered only behind the viewer gate', () {
      final router = read('lib/app/router.dart');
      final i = router.indexOf('const CurriculumCandidatesScreen()');
      expect(i, greaterThan(0));
      final guard =
          router.lastIndexOf('if (BuildFlags.curriculumCandidateViewer)', i);
      expect(guard, greaterThan(0));
      expect(i - guard, lessThan(200));
      expect('const CurriculumCandidatesScreen()'.allMatches(router), hasLength(1));
    });

    test('release builds can never enable the viewer', () {
      expect(
          BuildFlags.curriculumCandidateViewerAllowed(
              optInFlag: true, releaseMode: true),
          isFalse);
      expect(
          BuildFlags.curriculumCandidateViewerAllowed(
              optInFlag: false, releaseMode: false),
          isFalse);
      expect(
          BuildFlags.curriculumCandidateViewerAllowed(
              optInFlag: true, releaseMode: false),
          isTrue);
      expect(read('lib/core/config/build_flags.dart'),
          contains('curriculumCandidateViewerFlag && !kReleaseMode'));
    });

    testWidgets('the entry renders nothing without the gate', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: CurriculumCandidatesDevEntry()),
      ));
      expect(find.byKey(const Key('curriculumCandidatesDevEntryCard')),
          BuildFlags.curriculumCandidateViewer ? findsOneWidget : findsNothing);
      expect(find.textContaining('curriculum candidates'),
          BuildFlags.curriculumCandidateViewer ? findsOneWidget : findsNothing);
    });

    test('only the router and the Profile screen reach the viewer', () {
      final importers = dartFilesUnder('lib')
          .where((f) => !rel(f).startsWith(dir))
          .where((f) => f.readAsStringSync().contains('dev/curriculum_candidates/'))
          .map(rel)
          .toSet();
      expect(importers, {
        'lib/app/router.dart',
        'lib/screens/settings/profile_screen.dart',
      });
      final profile = read('lib/screens/settings/profile_screen.dart');
      expect(profile, contains('const CurriculumCandidatesDevEntry()'));
      expect(profile, isNot(contains('CurriculumCandidatesScreen')));
    });
  });

  group('independent of learner systems', () {
    test('viewer code imports only Flutter, crypto, routing and its own files',
        () {
      const allowed = {
        'package:flutter/foundation.dart',
        'package:flutter/material.dart',
        'package:crypto/crypto.dart',
        'package:go_router/go_router.dart',
        'dart:convert',
        'dart:io',
        'dart:typed_data',
        '../../shared/theme/app_theme.dart',
        '../../core/config/build_flags.dart',
        '../../widgets/shared/route_link_card.dart',
      };
      final importRe = RegExp(r'''^import\s+'([^']+)'(?:\s+if\s*\([^)]*\)\s*'([^']+)')?''',
          multiLine: true);
      for (final f in dartFilesUnder(dir)) {
        for (final m in importRe.allMatches(read(f.path))) {
          for (final target in [m.group(1), m.group(2)].whereType<String>()) {
            final local = !target.contains(':') && !target.startsWith('../');
            expect(local || allowed.contains(target), isTrue,
                reason: '${rel(f)} imports $target');
          }
        }
      }
    });

    test('no auth, progress, tutor, 3D-lab or storage code is referenced', () {
      for (final f in dartFilesUnder(dir)) {
        final src = read(f.path);
        for (final banned in [
          'shared_preferences',
          'SharedPreferences',
          'services/',
          'learner_profiles',
          'local_account',
          'verified_practice',
          'mi_verified_tutor',
          'verified_tutor',
          'flight_path_3d',
          'flutter_scene',
          'secure_storage',
          'path_provider',
        ]) {
          expect(src, isNot(contains(banned)), reason: '${rel(f)}: $banned');
        }
      }
    });
  });

  group('package stays out of the app bundle', () {
    test('the repository copy is the pinned archive, outside assets', () {
      expect(sha(File(candidateFixturePath).readAsBytesSync()),
          candidateArchiveSha256);
      final pubspec = read('pubspec.yaml');
      expect(pubspec, isNot(contains('dev_content')));
      expect(pubspec, isNot(contains('candidate-package')));
      expect(pubspec, isNot(contains('lesson_bank')));
    });

    test('no asset contains the bank, the archive or private research', () {
      final banned = [
        'candidate-package.zip',
        'lesson_bank.json',
        'contract.schema.json',
        'private_evidence',
      ];
      for (final f in Directory('assets')
          .listSync(recursive: true)
          .whereType<File>()) {
        final path = rel(f);
        for (final b in banned) {
          expect(path, isNot(contains(b)));
        }
        if (path.endsWith('.json')) {
          final text = f.readAsStringSync();
          expect(text, isNot(contains('mi_lesson_bank.candidate')), reason: path);
          expect(text, isNot(contains('research_private')), reason: path);
        }
      }
    });

    test('dev_content holds only the five-file archive', () {
      final files = Directory('dev_content')
          .listSync(recursive: true)
          .whereType<File>()
          .map(rel)
          .toList();
      expect(files, ['dev_content/mi_curr_03/candidate-package.zip']);
      expect(candidateFiles().keys, candidateArchiveEntries);
    });
  });
}
