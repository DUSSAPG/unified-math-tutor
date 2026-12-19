import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('production asset codec matches Flutter wire format', () {
    // Independent golden for {"x": [{"asset": "x"}]} from the bounded
    // Python manifest codec. Flutter is the authoritative wire decoder.
    final bytes = Uint8List.fromList([
      13,
      1,
      7,
      1,
      120,
      12,
      1,
      13,
      1,
      7,
      5,
      97,
      115,
      115,
      101,
      116,
      7,
      1,
      120,
    ]);
    const codec = StandardMessageCodec();
    final expected = {
      'x': [
        {'asset': 'x'},
      ],
    };
    expect(codec.decodeMessage(ByteData.sublistView(bytes)), expected);
    expect(Uint8List.sublistView(codec.encodeMessage(expected)!), bytes);
  });

  const artifactManifest = String.fromEnvironment('MI_RELEASE_ASSET_MANIFEST');
  if (artifactManifest.isNotEmpty) {
    test('fresh APK manifest decodes with Flutter and has no draft lessons',
        () {
      final bytes = File(artifactManifest).readAsBytesSync();
      final manifest = const StandardMessageCodec()
          .decodeMessage(ByteData.sublistView(bytes)) as Map;
      expect(manifest, isNotEmpty);
      final lessonKeys = manifest.keys
          .where((key) => (key as String).startsWith('assets/lessons/'));
      expect(lessonKeys.toSet(), {
        'assets/lessons/index.json',
        'assets/lessons/approvals.json',
      });
      for (final variants in manifest.values.cast<List>()) {
        for (final variant in variants.cast<Map>()) {
          final asset = variant['asset'] as String;
          if (asset.startsWith('assets/lessons/')) {
            expect(lessonKeys, contains(asset));
          }
        }
      }
    });
  }
}
