import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

const Map<String, IconData> _icons = {
  'arrowDown': LuiIcons.arrowDown,
  'arrowUp': LuiIcons.arrowUp,
  'arrowsDownUp': LuiIcons.arrowsDownUp,
  'bookOpen': LuiIcons.bookOpen,
  'camera': LuiIcons.camera,
  'caretUpDown': LuiIcons.caretUpDown,
  'carrot': LuiIcons.carrot,
  'check': LuiIcons.check,
  'image': LuiIcons.image,
  'pencilSimple': LuiIcons.pencilSimple,
  'plus': LuiIcons.plus,
  'stack': LuiIcons.stack,
  'trash': LuiIcons.trash,
  'x': LuiIcons.x,
};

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
  expect(font.getUint16(subtable), 4, reason: 'the cmap is not format 4');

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

    setUpAll(() {
      font = ByteData.sublistView(
        File('assets/fonts/Phosphor-Regular.ttf').readAsBytesSync(),
      );
    });

    for (final MapEntry(key: name, value: icon) in _icons.entries) {
      test('$name draws from the bundled Phosphor font', () {
        expect(icon.fontFamily, 'Phosphor');
        expect(icon.fontPackage, 'lui_ds');
      });

      test('$name has a glyph in the font', () {
        expect(_glyphId(font, icon.codePoint), isNot(0));
      });
    }

    test('a codepoint outside the font has no glyph', () {
      expect(_glyphId(font, 0x41), 0);
    });
  });
}
