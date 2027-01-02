import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

/// Phosphor's codepoints by icon name, from the stylesheet of the release the
/// bundled font came from.
Map<String, int> _upstreamCodePoints() {
  final css = File('test/fixtures/phosphor-2.1.2-regular.css')
      .readAsStringSync();
  final rule = RegExp(
    r'\.ph-([a-z0-9-]+):before \{\s*content: "\\([0-9a-f]+)"',
  );
  return {
    for (final match in rule.allMatches(css))
      match[1]!: int.parse(match[2]!, radix: 16),
  };
}

String _kebabCase(String camelCase) => camelCase.replaceAllMapped(
  RegExp('[A-Z]'),
  (match) => '-${match[0]!.toLowerCase()}',
);

/// The glyph id the font's Windows Unicode BMP cmap (format 4) gives
/// [codePoint], or 0 when the font has no glyph for it.
int _glyphId(ByteData font, int codePoint) {
  final numTables = font.getUint16(4);
  var cmap = -1;
  for (var i = 0; i < numTables; i++) {
    final record = 12 + 16 * i;
    if (String.fromCharCodes(font.buffer.asUint8List(record, 4)) == 'cmap') {
      cmap = font.getUint32(record + 8);
    }
  }
  expect(cmap, isNot(-1), reason: 'the font has no cmap table');

  var subtable = -1;
  for (var i = 0; i < font.getUint16(cmap + 2); i++) {
    final record = cmap + 4 + 8 * i;
    if (font.getUint16(record) == 3 && font.getUint16(record + 2) == 1) {
      subtable = cmap + font.getUint32(record + 4);
    }
  }
  expect(subtable, isNot(-1), reason: 'the font has no Windows BMP cmap');
  expect(
    font.getUint16(subtable),
    equals(4),
    reason: 'the cmap is not format 4',
  );

  final segments = font.getUint16(subtable + 6) ~/ 2;
  final ends = subtable + 14;
  final starts = ends + 2 * segments + 2;
  final deltas = starts + 2 * segments;
  final rangeOffsets = deltas + 2 * segments;
  for (var i = 0; i < segments; i++) {
    final start = font.getUint16(starts + 2 * i);
    if (codePoint < start || codePoint > font.getUint16(ends + 2 * i)) {
      continue;
    }
    final delta = font.getUint16(deltas + 2 * i);
    final rangeOffset = font.getUint16(rangeOffsets + 2 * i);
    if (rangeOffset == 0) return (codePoint + delta) & 0xffff;
    final glyph = font.getUint16(
      rangeOffsets + 2 * i + rangeOffset + 2 * (codePoint - start),
    );
    return glyph == 0 ? 0 : (glyph + delta) & 0xffff;
  }
  return 0;
}

void main() {
  group(LuiIcons, () {
    late ByteData font;
    late Map<String, int> upstreamCodePoints;

    setUp(() {
      font = ByteData.sublistView(
        File('assets/fonts/Phosphor-Regular.ttf').readAsBytesSync(),
      );
      upstreamCodePoints = _upstreamCodePoints();
    });

    test('byName lists every declared icon', () {
      final source = File('lib/src/icons/icons.dart').readAsStringSync();
      final declared = [
        for (final match in RegExp(
          r'static const (\w+) = IconData\(',
        ).allMatches(source))
          match[1],
      ];

      expect(declared, isNotEmpty);
      expect(LuiIcons.byName.keys, unorderedEquals(declared));
    });

    test('every icon draws from the font the pubspec bundles', () {
      final family = RegExp(
        r'- family: (\w+)\s+fonts:\s+- asset: assets/fonts/Phosphor-Regular\.ttf',
      ).firstMatch(File('pubspec.yaml').readAsStringSync())?[1];

      expect(family, isNotNull);
      for (final icon in LuiIcons.byName.values) {
        expect(icon.fontFamily, equals(family));
        expect(icon.fontPackage, equals('lui_ds'));
      }
    });

    for (final MapEntry(key: name, value: icon) in LuiIcons.byName.entries) {
      test("$name has the codepoint of Phosphor's ${_kebabCase(name)}", () {
        expect(icon.codePoint, equals(upstreamCodePoints[_kebabCase(name)]));
      });

      test('$name has a glyph in the font', () {
        expect(_glyphId(font, icon.codePoint), isNot(0));
      });
    }

    test('a codepoint outside the font has no glyph', () {
      expect(_glyphId(font, 0x41), isZero);
    });
  });
}
