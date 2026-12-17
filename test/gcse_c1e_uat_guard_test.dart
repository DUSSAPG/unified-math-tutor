import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';
import 'package:unified_math_tutor/services/lesson_availability_service.dart';
import 'package:unified_math_tutor/uat/gcse_c1d/gcse_c1d_assembly.dart';

import 'support/gcse_c1a_fixture.dart';

/// GCSE-C1E: the UAT isolation guarantees (Phase 3), re-verified after the
/// theme change. Complements test/gcse_c1d_isolated_uat_test.dart.
void main() {
  test('no question bank, practice or assessment in the UAT assembly', () {
    final lesson = Lesson.bind(gcseC1dStructure(), gcseC1dText());
    expect(lesson.hasQuestions, isFalse);
    expect(lesson.practice, isNull);
    expect(lesson.assessment, isNull);
    expect(lesson.practiceSessions, isEmpty);
    final index = jsonDecode(gcseC1dIndex(File(indexAsset).readAsStringSync()))
        as Map<String, dynamic>;
    final row = (index['lessons'] as List)
        .cast<Map<String, dynamic>>()
        .singleWhere((r) => r['lessonId'] == gcseC1dLessonId);
    expect(row.containsKey('assessment'), isFalse);
    // Evidence policy 1 (no assessment pack); policy 4 is not activated.
    expect(row['capabilities'],
        {'inputContractVersion': 2, 'answerFormats': [], 'evidencePolicyVersion': 1});
  });

  test('no production lesson is enabled or approved', () {
    final config = jsonDecode(File(configAsset).readAsStringSync())
        as Map<String, dynamic>;
    final prod = (config['environments'] as Map)['production'] as Map;
    expect(prod['enabledLessons'], isEmpty);
    expect(prod['allowPendingReview'], isFalse);
    final approvals = File('assets/lessons/approvals.json');
    if (approvals.existsSync()) {
      expect(approvals.readAsStringSync(), isNot(contains(gcseC1dLessonId)));
    }
  });

  test('the Topic Hub guard names exactly the hub and the UAT launcher', () {
    final guard =
        File('test/lesson_availability_routes_test.dart')
            .readAsStringSync()
            .replaceAll('\r\n', '\n');
    expect(
        guard,
        contains("    expect(openers..sort(), [\n"
            "      'lib/screens/topics/topic_learning_hub_screen.dart',\n"
            "      'lib/uat/gcse_c1d/gcse_c1d_uat_app.dart',\n"
            "    ]);"));
    // The launcher opens only the draft, through the gated loader routes.
    final launcher =
        File('lib/uat/gcse_c1d/gcse_c1d_uat_app.dart')
            .readAsStringSync()
            .replaceAll('\r\n', '\n');
    expect(RegExp(r'lessonPath\(').allMatches(launcher).length, 1);
    expect(launcher, contains('lessonPath(gcseC1dLessonId)'));
    for (final screen in [
      'lib/screens/lessons/lesson_screen.dart',
      'lib/screens/lessons/lesson_worked_examples_screen.dart',
      'lib/screens/lessons/lesson_practice_screen.dart',
      'lib/screens/lessons/lesson_recap_screen.dart',
    ]) {
      expect(File(screen).readAsStringSync(),
          contains('Widget build(BuildContext context) => LessonLoader('),
          reason: screen);
    }
  });

  test('every entry point other than the UAT one is production-shaped', () {
    final entries = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            RegExp(r'^\s*void main\(', multiLine: true)
                .hasMatch(f.readAsStringSync()))
          f.path.replaceAll('\\', '/'),
    ]..sort();
    expect(entries,
        ['lib/main.dart', 'lib/uat/gcse_c1d/main_gcse_c1d_uat.dart']);
  });

  test('the UAT services decide per environment, failing closed', () async {
    for (final env in LessonBuildEnvironment.values) {
      final (catalog, availability) =
          gcseC1dServices(parent: DiskBundle(const {}), environment: env);
      final d = await availability.decisionFor(gcseC1dLessonId);
      expect(d.available, env == LessonBuildEnvironment.uat, reason: env.name);
      expect(catalog.profile, isNull, reason: 'no default review profile');
      await expectLater(catalog.load(gcseC1dLessonId, const Locale('en', 'GB')),
          throwsA(isA<StateError>()));
    }
  });
}
