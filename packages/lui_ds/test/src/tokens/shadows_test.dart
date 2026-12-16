import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

Color _hex(int rgb, [double alpha = 1]) =>
    Color(0xFF000000 | rgb).withValues(alpha: alpha);

BoxShadow _ring(int rgb) => BoxShadow(color: _hex(rgb), spreadRadius: 1);

void main() {
  group(LuiShadows, () {
    test('dark matches the shadows in Membar.dc.html', () {
      expect(LuiShadows.dark.sm, [_ring(0x403D46)]);
      expect(LuiShadows.dark.md, [
        _ring(0x5A5762),
        BoxShadow(
          color: _hex(0x000000, 0.55),
          offset: const Offset(0, 6),
          blurRadius: 18,
        ),
      ]);
      expect(LuiShadows.dark.lg, [
        _ring(0x98948E),
        BoxShadow(
          color: _hex(0x000000, 0.65),
          offset: const Offset(0, 16),
          blurRadius: 40,
        ),
      ]);
    });

    test('light lightens the rings and cuts the ambient black', () {
      expect(LuiShadows.light.sm, [_ring(0xD2CEC9)]);
      expect(LuiShadows.light.md.first, _ring(0xB8B4AE));
      expect(LuiShadows.light.md.last.color, _hex(0x000000, 0.12));
      expect(LuiShadows.light.lg.first, _ring(0x98948E));
      expect(LuiShadows.light.lg.last.color, _hex(0x000000, 0.18));
    });

    group('copyWith', () {
      test('returns an equal copy when given nothing', () {
        expect(LuiShadows.dark.copyWith(), LuiShadows.dark);
      });

      test('replaces every elevation it is given', () {
        expect(
          LuiShadows.dark.copyWith(
            sm: LuiShadows.light.sm,
            md: LuiShadows.light.md,
            lg: LuiShadows.light.lg,
          ),
          LuiShadows.light,
        );
      });
    });

    group('lerp', () {
      test('returns this set at 0 and the other at 1', () {
        expect(LuiShadows.dark.lerp(LuiShadows.light, 0), LuiShadows.dark);
        expect(LuiShadows.dark.lerp(LuiShadows.light, 1), LuiShadows.light);
      });

      test('blends each elevation in between', () {
        expect(
          LuiShadows.dark.lerp(LuiShadows.light, 0.5).sm,
          BoxShadow.lerpList(LuiShadows.dark.sm, LuiShadows.light.sm, 0.5),
        );
      });

      test('returns the same instance when lerping to itself', () {
        expect(
          LuiShadows.dark.lerp(LuiShadows.dark, 0.5),
          same(LuiShadows.dark),
        );
      });
    });
  });
}
