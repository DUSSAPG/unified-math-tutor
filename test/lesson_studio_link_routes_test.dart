import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:unified_math_tutor/app/router.dart';
import 'package:unified_math_tutor/models/lesson/lesson.dart';

/// GCSE-F1F (D-1): every lesson studio link resolves in the app's real
/// router. LC-4.1 shipped a Pitch Coordinates link that matched no route,
/// so it opened "Page Not Found" on the device while every string
/// comparison test passed. This test asks the real `appRouter` to match
/// each committed link, which is how `context.push(link.route)` resolves it.
Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final rows =
      (_json('assets/lessons/index.json')['lessons'] as List).cast<Map>();

  test('the index has lessons with studio links to check', () {
    var links = 0;
    for (final row in rows) {
      final lesson = Lesson.bind(
        _json(row['structureAsset'] as String),
        _json((row['textAssets'] as Map)['en-GB'] as String),
      );
      links += lesson.studioLinks.length;
    }
    expect(links, greaterThanOrEqualTo(4));
  });

  for (final row in rows) {
    final id = row['lessonId'] as String;
    test('$id: every studio link matches a real route', () {
      final lesson = Lesson.bind(
        _json(row['structureAsset'] as String),
        _json((row['textAssets'] as Map)['en-GB'] as String),
      );
      for (final link in lesson.studioLinks) {
        final match =
            appRouter.configuration.findMatch(Uri.parse(link.route));
        expect(match.isError, isFalse,
            reason: '${link.id} → ${link.route}: ${match.error}');
        expect(match.uri.path, link.route, reason: link.id);
      }
    });
  }

  test('control: the LC-4.1 route matches nothing', () {
    expect(
      appRouter.configuration
          .findMatch(
              Uri.parse('/math-studio/applied-maths-studio/pitch-coordinates'))
          .isError,
      isTrue,
    );
  });
}
