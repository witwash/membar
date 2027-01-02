import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

void main() {
  group(LuiThemeData, () {
    test('dark() maps the dark roles and shadows onto Inter', () {
      expect(
        const LuiThemeData.dark(),
        equals(
          const LuiThemeData(
            colors: LuiColors.dark,
            typography: LuiTypography.inter,
            shadows: LuiShadows.dark,
            keyboardAppearance: Brightness.dark,
          ),
        ),
      );
    });

    test('light() maps the light roles and shadows onto Inter', () {
      expect(
        const LuiThemeData.light(),
        equals(
          const LuiThemeData(
            colors: LuiColors.light,
            typography: LuiTypography.inter,
            shadows: LuiShadows.light,
            keyboardAppearance: Brightness.light,
          ),
        ),
      );
    });

    group('copyWith', () {
      test('returns an equal copy when given nothing', () {
        expect(
          const LuiThemeData.dark().copyWith(),
          equals(const LuiThemeData.dark()),
        );
      });

      test('replaces every part it is given', () {
        final typography = LuiTypography.inter.copyWith(
          body: LuiTypography.inter.caption,
        );

        expect(
          const LuiThemeData.dark().copyWith(
            colors: LuiColors.light,
            typography: typography,
            shadows: LuiShadows.light,
            keyboardAppearance: Brightness.light,
          ),
          equals(
            LuiThemeData(
              colors: LuiColors.light,
              typography: typography,
              shadows: LuiShadows.light,
              keyboardAppearance: Brightness.light,
            ),
          ),
        );
      });
    });

    group('lerp', () {
      const dark = LuiThemeData.dark();
      const light = LuiThemeData.light();

      test('returns this theme at 0', () {
        expect(dark.lerp(light, 0), equals(dark));
      });

      test('returns the other theme at 1', () {
        expect(dark.lerp(light, 1), equals(light));
      });

      test('blends every part in between', () {
        expect(
          dark.lerp(light, 0.5),
          equals(
            LuiThemeData(
              colors: LuiColors.dark.lerp(LuiColors.light, 0.5),
              typography: LuiTypography.inter,
              shadows: LuiShadows.dark.lerp(LuiShadows.light, 0.5),
              keyboardAppearance: Brightness.light,
            ),
          ),
        );
      });

      test('returns the same instance when lerping to itself', () {
        expect(dark.lerp(dark, 0.5), same(dark));
      });
    });
  });
}
