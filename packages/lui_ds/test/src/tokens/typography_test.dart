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

LuiTypography _fromStyles(Map<String, TextStyle> s) => LuiTypography(
  display: s['display']!,
  title1: s['title1']!,
  title2: s['title2']!,
  title3: s['title3']!,
  headline: s['headline']!,
  bodyStrong: s['bodyStrong']!,
  bodyLarge: s['bodyLarge']!,
  body: s['body']!,
  caption: s['caption']!,
  micro: s['micro']!,
  overline: s['overline']!,
);

// `inter` with every style given its own size, so no two styles match.
final LuiTypography _distinct = _fromStyles({
  for (final (i, MapEntry(key: name, value: style)) in _styles(
    LuiTypography.inter,
  ).entries.indexed)
    name: style.copyWith(fontSize: 100.0 + i),
});

void main() {
  group(LuiTypography, () {
    group('inter', () {
      test('sets every style in the bundled Inter with even leading', () {
        for (final MapEntry(:key, :value) in _styles(
          LuiTypography.inter,
        ).entries) {
          expect(
            value.fontFamily,
            equals('packages/lui_ds/Inter'),
            reason: key,
          );
          expect(
            value.leadingDistribution,
            equals(TextLeadingDistribution.even),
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
          equals({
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
          }),
        );
      });
    });

    group('copyWith', () {
      test('returns an equal copy when given nothing', () {
        expect(LuiTypography.inter.copyWith(), equals(LuiTypography.inter));
      });

      test('replaces each style with its own argument', () {
        final d = _distinct;

        expect(
          LuiTypography.inter.copyWith(
            display: d.display,
            title1: d.title1,
            title2: d.title2,
            title3: d.title3,
            headline: d.headline,
            bodyStrong: d.bodyStrong,
            bodyLarge: d.bodyLarge,
            body: d.body,
            caption: d.caption,
            micro: d.micro,
            overline: d.overline,
          ),
          equals(d),
        );
      });
    });

    group('lerp', () {
      test('returns this scale at 0', () {
        expect(
          LuiTypography.inter.lerp(_distinct, 0),
          equals(LuiTypography.inter),
        );
      });

      test('returns the other scale at 1', () {
        expect(LuiTypography.inter.lerp(_distinct, 1), equals(_distinct));
      });

      test('blends each style with its own counterpart in between', () {
        final inter = _styles(LuiTypography.inter);
        final other = _styles(_distinct);

        expect(
          _styles(LuiTypography.inter.lerp(_distinct, 0.5)),
          equals({
            for (final name in inter.keys)
              name: TextStyle.lerp(inter[name], other[name], 0.5),
          }),
        );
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
