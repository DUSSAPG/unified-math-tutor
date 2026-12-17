// MI-SDK-01 visual comparison sheet: lucide_icons 0.257.0 vs
// lucide_icons_flutter 3.1.24, for the 55 icons the app uses.
//
// Not part of the test suite (outside test/). Run explicitly:
//   flutter test tool/visual/lucide_icon_comparison_test.dart \
//     --dart-define=LUCIDE_OLD_TTF=<pub-cache>/lucide_icons-0.257.0/assets/lucide.ttf
// Writes docs/integration/mi_sdk01/lucide_icon_comparison.png.
// Host rendering only; device acceptance must still compare on screen.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

const _icons = <(String, IconData, int)>[
  ('apple', LucideIcons.apple, 0xf12f),
  ('badgeCheck', LucideIcons.badgeCheck, 0xf179),
  ('barChart2', LucideIcons.barChart2, 0xf186),
  ('bookOpen', LucideIcons.bookOpen, 0xf1b6),
  ('bookmark', LucideIcons.bookmark, 0xf1bd),
  ('bot', LucideIcons.bot, 0xf1c0),
  ('box', LucideIcons.box, 0xf1c1),
  ('boxes', LucideIcons.boxes, 0xf1c3),
  ('brain', LucideIcons.brain, 0xf1c6),
  ('calculator', LucideIcons.calculator, 0xf1d1),
  ('car', LucideIcons.car, 0xf1e5),
  ('clipboardList', LucideIcons.clipboardList, 0xf21c),
  ('clock', LucideIcons.clock, 0xf221),
  ('compass', LucideIcons.compass, 0xf249),
  ('divide', LucideIcons.divide, 0xf27c),
  ('eye', LucideIcons.eye, 0xf29c),
  ('eyeOff', LucideIcons.eyeOff, 0xf29d),
  ('flame', LucideIcons.flame, 0xf2e9),
  ('flaskConical', LucideIcons.flaskConical, 0xf2ec),
  ('functionSquare', LucideIcons.functionSquare, 0xf31f),
  ('goal', LucideIcons.goal, 0xf33c),
  ('graduationCap', LucideIcons.graduationCap, 0xf33e),
  ('grid', LucideIcons.grid, 0xf340),
  ('gripVertical', LucideIcons.gripVertical, 0xf343),
  ('hash', LucideIcons.hash, 0xf34a),
  ('heart', LucideIcons.heart, 0xf354),
  ('helpCircle', LucideIcons.helpCircle, 0xf359),
  ('home', LucideIcons.home, 0xf35e),
  ('layoutGrid', LucideIcons.layoutGrid, 0xf38a),
  ('lightbulb', LucideIcons.lightbulb, 0xf394),
  ('link2', LucideIcons.link2, 0xf398),
  ('messageCircle', LucideIcons.messageCircle, 0xf3cd),
  ('moreHorizontal', LucideIcons.moreHorizontal, 0xf3ed),
  ('move', LucideIcons.move, 0xf3f5),
  ('moveDiagonal', LucideIcons.moveDiagonal, 0xf3f7),
  ('moveHorizontal', LucideIcons.moveHorizontal, 0xf3fc),
  ('pieChart', LucideIcons.pieChart, 0xf44b),
  ('plane', LucideIcons.plane, 0xf454),
  ('planeLanding', LucideIcons.planeLanding, 0xf455),
  ('puzzle', LucideIcons.puzzle, 0xf46d),
  ('rotateCw', LucideIcons.rotateCw, 0xf492),
  ('scale', LucideIcons.scale, 0xf49f),
  ('search', LucideIcons.search, 0xf4ad),
  ('settings', LucideIcons.settings, 0xf4b9),
  ('shield', LucideIcons.shield, 0xf4bf),
  ('shuffle', LucideIcons.shuffle, 0xf4cd),
  ('sigma', LucideIcons.sigma, 0xf4ce),
  ('sparkles', LucideIcons.sparkles, 0xf4e8),
  ('sun', LucideIcons.sun, 0xf50f),
  ('target', LucideIcons.target, 0xf528),
  ('trendingDown', LucideIcons.trendingDown, 0xf54b),
  ('trendingUp', LucideIcons.trendingUp, 0xf54c),
  ('users', LucideIcons.users, 0xf574),
  ('wand2', LucideIcons.wand2, 0xf58d),
  ('zap', LucideIcons.zap, 0xf5a3),
];

Future<void> _font(String family, String path) async {
  final bytes = File(path).readAsBytesSync();
  await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes))))
      .load();
}

String _packageRoot(String name) {
  final config = jsonDecode(
      File('.dart_tool/package_config.json').readAsStringSync()) as Map;
  final p = (config['packages'] as List)
      .cast<Map>()
      .firstWhere((p) => p['name'] == name);
  final uri = Uri.parse('${p['rootUri']}');
  return uri.isAbsolute
      ? uri.toFilePath()
      : Directory.current.uri.resolve('.dart_tool/').resolveUri(uri).toFilePath();
}

void main() {
  testWidgets('render the comparison sheet', (tester) async {
    const oldTtf = String.fromEnvironment('LUCIDE_OLD_TTF');
    expect(oldTtf, isNotEmpty, reason: 'pass --dart-define=LUCIDE_OLD_TTF=...');
    await tester.runAsync(() async {
      await _font('DMSans', 'assets/fonts/DMSans-Variable.ttf');
      await _font('LucideOld', oldTtf);
      // The family name the app itself resolves for LucideIcons.*.
      await _font('packages/lucide_icons_flutter/Lucide',
          '${_packageRoot('lucide_icons_flutter')}/assets/lucide.ttf');
    });

    const ink = Color(0xFF0F172A);
    const label = TextStyle(fontFamily: 'DMSans', fontSize: 13, color: ink);
    final key = GlobalKey();
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: RepaintBoundary(
        key: key,
        child: Material(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text(
                  'lucide_icons 0.257.0 (left)  vs  lucide_icons_flutter 3.1.24 '
                  '(right, via the app\'s LucideIcons constant). 55 icons. Host render.',
                  style: TextStyle(fontFamily: 'DMSans', fontSize: 15, color: ink,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (var i = 0; i < _icons.length; i++)
                  Container(
                    width: 280,
                    height: 72,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFCBD5E1))),
                    child: Row(children: [
                      SizedBox(
                        width: 150,
                        child: Text('${i + 1}. ${_icons[i].$1}',
                            style: label, overflow: TextOverflow.ellipsis),
                      ),
                      Text(String.fromCharCode(_icons[i].$3),
                          style: const TextStyle(
                              fontFamily: 'LucideOld', fontSize: 36, color: ink)),
                      const SizedBox(width: 18),
                      Icon(_icons[i].$2, size: 36, color: const Color(0xFF1D4ED8)),
                    ]),
                  ),
              ]),
            ]),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      final out = File('docs/integration/mi_sdk01/lucide_icon_comparison.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      // ignore: avoid_print
      print('wrote ${out.path} ${image.width}x${image.height}');
    });
  });
}
