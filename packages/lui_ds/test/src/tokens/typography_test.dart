import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

Map<String, TextStyle> _styles(LuiTypography t) => {
  'display': t.display,
  'title1': t.title1,
  'title2': t.title2,
  'title3': t.title3,
  'headline': t.headline,
  'bodyStrong': t.bodyStrong,
  'bodyLarge': t.bodyLarge,
  'body': t.body,
  'caption': t.caption,
  'micro': t.micro,
  'overline': t.overline,
};

void main() {
  group(LuiTypography, () {
    group('inter', () {
      test('sets every style in the bundled Inter with even leading', () {
        for (final MapEntry(:key, :value) in _styles(
          LuiTypography.inter,
        ).entries) {
          expect(value.fontFamily, 'packages/lui_ds/Inter', reason: key);
          expect(
            value.leadingDistribution,
            TextLeadingDistribution.even,
            reason: key,
          );
          expect(value.color, isNull, reason: key);
        }
      });

      test('matches the scale read off the design', () {
        expect(
          _styles(LuiTypography.inter).map(
            (key, s) => MapEntry(key, (
              s.fontSize,
              s.height,
              s.letterSpacing == null
                  ? null
                  : double.parse(s.letterSpacing!.toStringAsFixed(4)),
              s.fontWeight,
            )),
          ),
          {
            'display': (30, 1.1, -0.75, FontWeight.w500),
            'title1': (27, 1.15, -0.54, FontWeight.w500),
            'title2': (24, 1.15, -0.48, FontWeight.w500),
            'title3': (21, 1.2, -0.42, FontWeight.w500),
            'headline': (19, 1.25, null, FontWeight.w500),
            'bodyStrong': (15.5, 1.25, null, FontWeight.w500),
            'bodyLarge': (15, 1.35, null, FontWeight.w400),
            'body': (13.5, 1.5, null, FontWeight.w400),
            'caption': (12, 1.4, null, FontWeight.w400),
            'micro': (10.5, 1.2, null, FontWeight.w400),
            'overline': (11, 1, 1.32, FontWeight.w500),
          },
        );
      });
    });

    group('copyWith', () {
      const other = TextStyle(fontSize: 99);

      test('returns an equal copy when given nothing', () {
        expect(LuiTypography.inter.copyWith(), LuiTypography.inter);
      });

      test('replaces every style it is given', () {
        final copy = LuiTypography.inter.copyWith(
          display: other,
          title1: other,
          title2: other,
          title3: other,
          headline: other,
          bodyStrong: other,
          bodyLarge: other,
          body: other,
          caption: other,
          micro: other,
          overline: other,
        );

        expect(_styles(copy).values, everyElement(other));
      });
    });

    group('lerp', () {
      final bigger = LuiTypography.inter.copyWith(
        body: LuiTypography.inter.body.copyWith(fontSize: 23.5),
      );

      test('returns this scale at 0 and the other at 1', () {
        expect(LuiTypography.inter.lerp(bigger, 0), LuiTypography.inter);
        expect(LuiTypography.inter.lerp(bigger, 1), bigger);
      });

      test('blends each style in between', () {
        expect(LuiTypography.inter.lerp(bigger, 0.5).body.fontSize, 18.5);
      });

      test('returns the same instance when lerping to itself', () {
        expect(
          LuiTypography.inter.lerp(LuiTypography.inter, 0.5),
          same(LuiTypography.inter),
        );
      });
    });
  });
}
