import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// MI-SDK-01: the lucide_icons 0.257.0 -> lucide_icons_flutter 3.1.24 icon
/// migration. Flutter 3.47 made IconData final, so the old package (which
/// subclasses it) no longer compiles.
///
/// Each of the 55 icon names the app uses is pinned to the successor's code
/// point and font. The old 0.257.0 code point is kept alongside for the
/// visual comparison sheet (docs/integration/mi_sdk01/). A name match does
/// not prove the same picture: the glyphs await visual device acceptance.
const _pinned = <String, (IconData icon, int newCodePoint, int oldCodePoint)>{
  'apple': (LucideIcons.apple, 58190, 0xf12f),
  'badgeCheck': (LucideIcons.badgeCheck, 57921, 0xf179),
  'barChart2': (LucideIcons.barChart2, 57448, 0xf186),
  'bookOpen': (LucideIcons.bookOpen, 57439, 0xf1b6),
  'bookmark': (LucideIcons.bookmark, 57440, 0xf1bd),
  'bot': (LucideIcons.bot, 57787, 0xf1c0),
  'box': (LucideIcons.box, 57441, 0xf1c1),
  'boxes': (LucideIcons.boxes, 58064, 0xf1c3),
  'brain': (LucideIcons.brain, 58310, 0xf1c6),
  'calculator': (LucideIcons.calculator, 57788, 0xf1d1),
  'car': (LucideIcons.car, 57813, 0xf1e5),
  'clipboardList': (LucideIcons.clipboardList, 57478, 0xf21c),
  'clock': (LucideIcons.clock, 57479, 0xf221),
  'compass': (LucideIcons.compass, 57499, 0xf249),
  'divide': (LucideIcons.divide, 57520, 0xf27c),
  'eye': (LucideIcons.eye, 57530, 0xf29c),
  'eyeOff': (LucideIcons.eyeOff, 57531, 0xf29d),
  'flame': (LucideIcons.flame, 57554, 0xf2e9),
  'flaskConical': (LucideIcons.flaskConical, 57557, 0xf2ec),
  'functionSquare': (LucideIcons.functionSquare, 57901, 0xf31f),
  'goal': (LucideIcons.goal, 58533, 0xf33c),
  'graduationCap': (LucideIcons.graduationCap, 57908, 0xf33e),
  'grid': (LucideIcons.grid, 57577, 0xf340),
  'gripVertical': (LucideIcons.gripVertical, 57579, 0xf343),
  'hash': (LucideIcons.hash, 57583, 0xf34a),
  'heart': (LucideIcons.heart, 57586, 0xf354),
  'helpCircle': (LucideIcons.helpCircle, 57474, 0xf359),
  'home': (LucideIcons.home, 57589, 0xf35e),
  'layoutGrid': (LucideIcons.layoutGrid, 57599, 0xf38a),
  'lightbulb': (LucideIcons.lightbulb, 57794, 0xf394),
  'link2': (LucideIcons.link2, 57603, 0xf398),
  'messageCircle': (LucideIcons.messageCircle, 57622, 0xf3cd),
  'moreHorizontal': (LucideIcons.moreHorizontal, 57526, 0xf3ed),
  'move': (LucideIcons.move, 57633, 0xf3f5),
  'moveDiagonal': (LucideIcons.moveDiagonal, 57796, 0xf3f7),
  'moveHorizontal': (LucideIcons.moveHorizontal, 57798, 0xf3fc),
  'pieChart': (LucideIcons.pieChart, 57451, 0xf44b),
  'plane': (LucideIcons.plane, 57822, 0xf454),
  'planeLanding': (LucideIcons.planeLanding, 58317, 0xf455),
  'puzzle': (LucideIcons.puzzle, 58012, 0xf46d),
  'rotateCw': (LucideIcons.rotateCw, 57673, 0xf492),
  'scale': (LucideIcons.scale, 57874, 0xf49f),
  'search': (LucideIcons.search, 57681, 0xf4ad),
  'settings': (LucideIcons.settings, 57684, 0xf4b9),
  'shield': (LucideIcons.shield, 57688, 0xf4bf),
  'shuffle': (LucideIcons.shuffle, 57694, 0xf4cd),
  'sigma': (LucideIcons.sigma, 57857, 0xf4ce),
  'sparkles': (LucideIcons.sparkles, 58386, 0xf4e8),
  'sun': (LucideIcons.sun, 57720, 0xf50f),
  'target': (LucideIcons.target, 57728, 0xf528),
  'trendingDown': (LucideIcons.trendingDown, 57744, 0xf54b),
  'trendingUp': (LucideIcons.trendingUp, 57745, 0xf54c),
  'users': (LucideIcons.users, 57764, 0xf574),
  'wand2': (LucideIcons.wand2, 58199, 0xf58d),
  'zap': (LucideIcons.zap, 57780, 0xf5a3),
};

Set<String> _namesUsedIn(String dir) => {
      for (final f in Directory(dir).listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart'))
          for (final m in RegExp(r'LucideIcons\.([A-Za-z0-9_]+)')
              .allMatches(f.readAsStringSync()))
            m[1]!,
    };

Iterable<File> _dartFiles(String dir) => Directory(dir)
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart'));

void main() {
  test('the app uses exactly the 55 pinned icon names', () {
    expect(_pinned.length, 55);
    final used = _namesUsedIn('lib');
    expect(used.difference(_pinned.keys.toSet()), isEmpty,
        reason: 'a new LucideIcons name must be pinned here and reviewed visually');
    expect(_pinned.keys.toSet().difference(used), isEmpty,
        reason: 'an icon no longer used should be removed from the pin list');
    expect(_namesUsedIn('test').difference(used), isEmpty);
  });

  test('every icon maps to the successor font and pinned code point', () {
    _pinned.forEach((name, v) {
      final (icon, cp, _) = v;
      expect(icon.fontFamily, 'Lucide', reason: name);
      expect(icon.fontPackage, 'lucide_icons_flutter', reason: name);
      expect(icon.codePoint, cp, reason: name);
      expect(icon.matchTextDirection, isFalse, reason: name);
    });
  });

  test('55 distinct names keep 55 distinct glyphs, as before', () {
    expect({for (final v in _pinned.values) v.$2}.length, 55,
        reason: 'two names would now draw the same glyph');
    expect({for (final v in _pinned.values) v.$3}.length, 55);
  });

  test('the old package is gone and the successor is pinned exactly', () {
    // Built at runtime so this file does not match itself.
    final oldImport = ['package:', 'lucide_icons', '/'].join();
    for (final f in [..._dartFiles('lib'), ..._dartFiles('test')]) {
      expect(f.readAsStringSync().contains(oldImport), isFalse,
          reason: f.path);
    }
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(RegExp(r'^  lucide_icons_flutter: 3\.1\.24\s*$', multiLine: true)
        .hasMatch(pubspec), isTrue);
    expect(RegExp(r'^  lucide_icons:', multiLine: true).hasMatch(pubspec),
        isFalse);
  });

  test('none of the pinned names is deprecated in the successor', () {
    final config = jsonDecode(
        File('.dart_tool/package_config.json').readAsStringSync()) as Map;
    final pkg = (config['packages'] as List)
        .cast<Map>()
        .firstWhere((p) => p['name'] == 'lucide_icons_flutter');
    final root = Uri.parse('${pkg['rootUri']}'.endsWith('/')
            ? '${pkg['rootUri']}'
            : '${pkg['rootUri']}/')
        .resolve('lib/lucide_icons.dart');
    final file = File.fromUri(root.isAbsolute
        ? root
        : Uri.file('${Directory.current.path}/.dart_tool/').resolveUri(root));
    final lines = file.readAsLinesSync();
    for (final name in _pinned.keys) {
      final i = lines.indexWhere(
          (l) => l.contains('static const IconData $name = '));
      expect(i, greaterThan(0), reason: '$name declared');
      final before = lines.sublist(i - 3 < 0 ? 0 : i - 3, i).join('\n');
      expect(before.contains('@Deprecated'), isFalse, reason: name);
    }
  });
}
