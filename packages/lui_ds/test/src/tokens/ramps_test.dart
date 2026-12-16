import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/src/tokens/ramps.dart';

void main() {
  group(LuiRamps, () {
    test('accent matches --color-accent-* in Membar.dc.html', () {
      expect(
        [
          LuiRamps.accent100,
          LuiRamps.accent200,
          LuiRamps.accent300,
          LuiRamps.accent400,
          LuiRamps.accent500,
          LuiRamps.accent600,
          LuiRamps.accent700,
          LuiRamps.accent800,
          LuiRamps.accent900,
        ],
        equals(const [
          Color(0xFFFFF5EE),
          Color(0xFFFFE6D4),
          Color(0xFFFFC9A3),
          Color(0xFFFFB078),
          Color(0xFFF2761E),
          Color(0xFFC25A15),
          Color(0xFF8F4310),
          Color(0xFF5E2D0D),
          Color(0xFF3A1F0E),
        ]),
      );
    });

    test('neutral matches --color-neutral-* in Membar.dc.html', () {
      expect(
        [
          LuiRamps.neutral100,
          LuiRamps.neutral200,
          LuiRamps.neutral300,
          LuiRamps.neutral400,
          LuiRamps.neutral500,
          LuiRamps.neutral600,
          LuiRamps.neutral700,
          LuiRamps.neutral800,
          LuiRamps.neutral900,
        ],
        equals(const [
          Color(0xFFF6F4F2),
          Color(0xFFE8E5E1),
          Color(0xFFD2CEC9),
          Color(0xFFB8B4AE),
          Color(0xFF98948E),
          Color(0xFF7D7987),
          Color(0xFF5A5762),
          Color(0xFF403D46),
          Color(0xFF2B2930),
        ]),
      );
    });

    test('success matches the state colors in Membar.dc.html', () {
      expect(
        [LuiRamps.success300, LuiRamps.success500, LuiRamps.success700],
        equals(const [Color(0xFFB9DCC4), Color(0xFF57A06D), Color(0xFF33684A)]),
      );
    });

    test('danger matches the cherries of the app icon', () {
      expect([
        LuiRamps.danger500,
        LuiRamps.danger600,
      ], equals(const [Color(0xFFC93F49), Color(0xFFA83039)]));
    });

    test('the derived steps hold their proposed values', () {
      expect(
        [LuiRamps.neutral50, LuiRamps.success800, LuiRamps.danger300],
        equals(const [Color(0xFFFDFCFB), Color(0xFF2A5640), Color(0xFFF0A3A8)]),
      );
    });
  });
}
