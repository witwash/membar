import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../helpers/contrast.dart';

Map<String, Color> _roles(LuiColors c) => {
  'background': c.background,
  'surface': c.surface,
  'surfaceSunken': c.surfaceSunken,
  'track': c.track,
  'border': c.border,
  'borderStrong': c.borderStrong,
  'inputBorder': c.inputBorder,
  'inputBorderStrong': c.inputBorderStrong,
  'divider': c.divider,
  'text': c.text,
  'textSecondary': c.textSecondary,
  'textMuted': c.textMuted,
  'textSubtle': c.textSubtle,
  'accent': c.accent,
  'accentText': c.accentText,
  'accentBorder': c.accentBorder,
  'focusRing': c.focusRing,
  'accentIcon': c.accentIcon,
  'accentMark': c.accentMark,
  'accentTint': c.accentTint,
  'success': c.success,
  'successText': c.successText,
  'successStrong': c.successStrong,
  'successTint': c.successTint,
  'danger': c.danger,
  'dangerText': c.dangerText,
  'dangerTint': c.dangerTint,
};

LuiColors _fromRoles(Map<String, Color> r) => LuiColors(
  background: r['background']!,
  surface: r['surface']!,
  surfaceSunken: r['surfaceSunken']!,
  track: r['track']!,
  border: r['border']!,
  borderStrong: r['borderStrong']!,
  inputBorder: r['inputBorder']!,
  inputBorderStrong: r['inputBorderStrong']!,
  divider: r['divider']!,
  text: r['text']!,
  textSecondary: r['textSecondary']!,
  textMuted: r['textMuted']!,
  textSubtle: r['textSubtle']!,
  accent: r['accent']!,
  accentText: r['accentText']!,
  accentBorder: r['accentBorder']!,
  focusRing: r['focusRing']!,
  accentIcon: r['accentIcon']!,
  accentMark: r['accentMark']!,
  accentTint: r['accentTint']!,
  success: r['success']!,
  successText: r['successText']!,
  successStrong: r['successStrong']!,
  successTint: r['successTint']!,
  danger: r['danger']!,
  dangerText: r['dangerText']!,
  dangerTint: r['dangerTint']!,
);

Color _hex(int rgb, [double alpha = 1]) =>
    Color(0xFF000000 | rgb).withValues(alpha: alpha);

void main() {
  group(LuiColors, () {
    test('dark matches the design, but for the input borders', () {
      expect(
        _roles(LuiColors.dark),
        equals({
          'background': _hex(0x17161B),
          'surface': _hex(0x232228),
          'surfaceSunken': _hex(0x1E1C22),
          'track': _hex(0x2B2930),
          'border': _hex(0x403D46),
          'borderStrong': _hex(0x5A5762),
          'inputBorder': _hex(0x7D7987),
          'inputBorderStrong': _hex(0x98948E),
          'divider': _hex(0xE9E7E4, 0.16),
          'text': _hex(0xE9E7E4),
          'textSecondary': _hex(0xBAB4BD),
          'textMuted': _hex(0x9B96A6),
          'textSubtle': _hex(0x7D7987),
          'accent': _hex(0xF2761E),
          'accentText': _hex(0xFFC9A3),
          'accentBorder': _hex(0xF2761E),
          'focusRing': _hex(0xF2761E),
          'accentIcon': _hex(0xFFB078),
          'accentMark': _hex(0xF2761E),
          'accentTint': _hex(0xF2761E, 0.14),
          'success': _hex(0x57A06D),
          'successText': _hex(0xB9DCC4),
          'successStrong': _hex(0x33684A),
          'successTint': _hex(0x57A06D, 0.16),
          'danger': _hex(0xC93F49),
          'dangerText': _hex(0xF0A3A8),
          'dangerTint': _hex(0xC93F49, 0.16),
        }),
      );
    });

    test('light matches the proposed derivation', () {
      expect(
        _roles(LuiColors.light),
        equals({
          'background': _hex(0xF6F4F2),
          'surface': _hex(0xFDFCFB),
          'surfaceSunken': _hex(0xE8E5E1),
          'track': _hex(0xE8E5E1),
          'border': _hex(0xD2CEC9),
          'borderStrong': _hex(0xB8B4AE),
          'inputBorder': _hex(0x7D7987),
          'inputBorderStrong': _hex(0x5A5762),
          'divider': _hex(0x17161B, 0.14),
          'text': _hex(0x17161B),
          'textSecondary': _hex(0x403D46),
          'textMuted': _hex(0x5A5762),
          'textSubtle': _hex(0x7D7987),
          'accent': _hex(0xF2761E),
          'accentText': _hex(0x8F4310),
          'accentBorder': _hex(0xC25A15),
          'focusRing': _hex(0xC25A15),
          'accentIcon': _hex(0xC25A15),
          'accentMark': _hex(0xC25A15),
          'accentTint': _hex(0xF2761E, 0.12),
          'success': _hex(0x33684A),
          'successText': _hex(0x33684A),
          'successStrong': _hex(0x2A5640),
          'successTint': _hex(0x57A06D, 0.14),
          'danger': _hex(0xA83039),
          'dangerText': _hex(0xA83039),
          'dangerTint': _hex(0xC93F49, 0.12),
        }),
      );
    });

    for (final (name, colors) in [
      ('dark', LuiColors.dark),
      ('light', LuiColors.light),
    ]) {
      group('$name contrast', () {
        final surfaces = {
          'background': colors.background,
          'surface': colors.surface,
          'surfaceSunken': colors.surfaceSunken,
        };

        test('text roles reach 4.5:1 on every surface', () {
          for (final (role, color) in [
            ('text', colors.text),
            ('textSecondary', colors.textSecondary),
            ('textMuted', colors.textMuted),
            ('accentText', colors.accentText),
            ('successText', colors.successText),
            ('dangerText', colors.dangerText),
          ]) {
            for (final MapEntry(key: surface, value: bg) in surfaces.entries) {
              expect(
                contrast(color, bg),
                greaterThanOrEqualTo(4.5),
                reason: '$role on $surface',
              );
            }
          }
        });

        test('icon, border and mark roles reach 3:1 on every surface', () {
          for (final (role, color) in [
            ('textSubtle', colors.textSubtle),
            ('inputBorder', colors.inputBorder),
            ('inputBorderStrong', colors.inputBorderStrong),
            ('accentBorder', colors.accentBorder),
            ('focusRing', colors.focusRing),
            ('accentIcon', colors.accentIcon),
            ('accentMark', colors.accentMark),
          ]) {
            for (final MapEntry(key: surface, value: bg) in surfaces.entries) {
              expect(
                contrast(color, bg),
                greaterThanOrEqualTo(3),
                reason: '$role on $surface',
              );
            }
          }
        });
      });
    }

    group('copyWith', () {
      test('returns an equal copy when given nothing', () {
        expect(LuiColors.dark.copyWith(), equals(LuiColors.dark));
      });

      test('replaces each role with its own argument', () {
        final d = _fromRoles({
          for (final (i, role) in _roles(LuiColors.dark).keys.indexed)
            role: Color(0xFF000001 + i),
        });

        expect(
          LuiColors.dark.copyWith(
            background: d.background,
            surface: d.surface,
            surfaceSunken: d.surfaceSunken,
            track: d.track,
            border: d.border,
            borderStrong: d.borderStrong,
            inputBorder: d.inputBorder,
            inputBorderStrong: d.inputBorderStrong,
            divider: d.divider,
            text: d.text,
            textSecondary: d.textSecondary,
            textMuted: d.textMuted,
            textSubtle: d.textSubtle,
            accent: d.accent,
            accentText: d.accentText,
            accentBorder: d.accentBorder,
            focusRing: d.focusRing,
            accentIcon: d.accentIcon,
            accentMark: d.accentMark,
            accentTint: d.accentTint,
            success: d.success,
            successText: d.successText,
            successStrong: d.successStrong,
            successTint: d.successTint,
            danger: d.danger,
            dangerText: d.dangerText,
            dangerTint: d.dangerTint,
          ),
          equals(d),
        );
      });
    });

    group('lerp', () {
      test('returns this set at 0', () {
        expect(LuiColors.dark.lerp(LuiColors.light, 0), equals(LuiColors.dark));
      });

      test('returns the other set at 1', () {
        expect(
          LuiColors.dark.lerp(LuiColors.light, 1),
          equals(LuiColors.light),
        );
      });

      test('blends each role with its own counterpart in between', () {
        final distinct = _fromRoles({
          for (final (i, role) in _roles(LuiColors.dark).keys.indexed)
            role: Color(0xFF000000 + 0x090909 * (i + 1)),
        });
        final dark = _roles(LuiColors.dark);
        final other = _roles(distinct);

        expect(
          _roles(LuiColors.dark.lerp(distinct, 0.5)),
          equals({
            for (final role in dark.keys)
              role: Color.lerp(dark[role], other[role], 0.5),
          }),
        );
      });

      test('returns the same instance when lerping to itself', () {
        expect(LuiColors.dark.lerp(LuiColors.dark, 0.5), same(LuiColors.dark));
      });
    });
  });
}
