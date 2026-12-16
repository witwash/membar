import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

Color _hex(int rgb, [double alpha = 1]) =>
    Color(0xFF000000 | rgb).withValues(alpha: alpha);

BoxShadow _ring(int rgb) => BoxShadow(color: _hex(rgb), spreadRadius: 1);

BoxShadow _ambient(double alpha, double y, double blur) => BoxShadow(
  color: _hex(0x000000, alpha),
  offset: Offset(0, y),
  blurRadius: blur,
);

void main() {
  group(LuiShadows, () {
    test('dark matches the shadows in Membar.dc.html', () {
      expect(LuiShadows.dark.sm, equals([_ring(0x403D46)]));
      expect(
        LuiShadows.dark.md,
        equals([_ring(0x5A5762), _ambient(0.55, 6, 18)]),
      );
      expect(
        LuiShadows.dark.lg,
        equals([_ring(0x98948E), _ambient(0.65, 16, 40)]),
      );
    });

    test('light lightens the rings and cuts the ambient black', () {
      expect(LuiShadows.light.sm, equals([_ring(0xD2CEC9)]));
      expect(
        LuiShadows.light.md,
        equals([_ring(0xB8B4AE), _ambient(0.12, 6, 18)]),
      );
      expect(
        LuiShadows.light.lg,
        equals([_ring(0x98948E), _ambient(0.18, 16, 40)]),
      );
    });

    group('copyWith', () {
      test('returns an equal copy when given nothing', () {
        expect(LuiShadows.dark.copyWith(), equals(LuiShadows.dark));
      });

      test('replaces every elevation it is given', () {
        expect(
          LuiShadows.dark.copyWith(
            sm: LuiShadows.light.sm,
            md: LuiShadows.light.md,
            lg: LuiShadows.light.lg,
          ),
          equals(LuiShadows.light),
        );
      });
    });

    group('lerp', () {
      test('returns this set at 0', () {
        expect(
          LuiShadows.dark.lerp(LuiShadows.light, 0),
          equals(LuiShadows.dark),
        );
      });

      test('returns the other set at 1', () {
        expect(
          LuiShadows.dark.lerp(LuiShadows.light, 1),
          equals(LuiShadows.light),
        );
      });

      test('blends each elevation with its own counterpart in between', () {
        const a = LuiShadows.dark;
        const b = LuiShadows.light;

        expect(
          a.lerp(b, 0.5),
          equals(
            LuiShadows(
              sm: BoxShadow.lerpList(a.sm, b.sm, 0.5)!,
              md: BoxShadow.lerpList(a.md, b.md, 0.5)!,
              lg: BoxShadow.lerpList(a.lg, b.lg, 0.5)!,
            ),
          ),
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
