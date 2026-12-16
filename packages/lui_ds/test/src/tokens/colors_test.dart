import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

Map<String, Color> _roles(LuiColors c) => {
  'background': c.background,
  'surface': c.surface,
  'surfaceSunken': c.surfaceSunken,
  'track': c.track,
  'border': c.border,
  'borderStrong': c.borderStrong,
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
  'accentTint': c.accentTint,
  'success': c.success,
  'successText': c.successText,
  'successStrong': c.successStrong,
  'successTint': c.successTint,
  'danger': c.danger,
  'dangerText': c.dangerText,
  'dangerTint': c.dangerTint,
};

Color _hex(int rgb, [double alpha = 1]) =>
    Color(0xFF000000 | rgb).withValues(alpha: alpha);

void main() {
  group(LuiColors, () {
    test('dark matches the values in Membar.dc.html', () {
      expect(_roles(LuiColors.dark), {
        'background': _hex(0x17161B),
        'surface': _hex(0x232228),
        'surfaceSunken': _hex(0x1E1C22),
        'track': _hex(0x2B2930),
        'border': _hex(0x403D46),
        'borderStrong': _hex(0x5A5762),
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
        'accentTint': _hex(0xF2761E, 0.14),
        'success': _hex(0x57A06D),
        'successText': _hex(0xB9DCC4),
        'successStrong': _hex(0x33684A),
        'successTint': _hex(0x57A06D, 0.16),
        'danger': _hex(0xC93F49),
        'dangerText': _hex(0xF0A3A8),
        'dangerTint': _hex(0xC93F49, 0.16),
      });
    });

    test('light matches the proposed derivation', () {
      expect(_roles(LuiColors.light), {
        'background': _hex(0xF6F4F2),
        'surface': _hex(0xFDFCFB),
        'surfaceSunken': _hex(0xE8E5E1),
        'track': _hex(0xE8E5E1),
        'border': _hex(0xD2CEC9),
        'borderStrong': _hex(0xB8B4AE),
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
        'accentTint': _hex(0xF2761E, 0.12),
        'success': _hex(0x33684A),
        'successText': _hex(0x33684A),
        'successStrong': _hex(0x2A5640),
        'successTint': _hex(0x57A06D, 0.14),
        'danger': _hex(0xA83039),
        'dangerText': _hex(0xA83039),
        'dangerTint': _hex(0xC93F49, 0.12),
      });
    });

    group('copyWith', () {
      test('returns an equal copy when given nothing', () {
        expect(LuiColors.dark.copyWith(), LuiColors.dark);
      });

      test('replaces every role it is given', () {
        expect(
          LuiColors.dark.copyWith(
            background: LuiColors.light.background,
            surface: LuiColors.light.surface,
            surfaceSunken: LuiColors.light.surfaceSunken,
            track: LuiColors.light.track,
            border: LuiColors.light.border,
            borderStrong: LuiColors.light.borderStrong,
            divider: LuiColors.light.divider,
            text: LuiColors.light.text,
            textSecondary: LuiColors.light.textSecondary,
            textMuted: LuiColors.light.textMuted,
            textSubtle: LuiColors.light.textSubtle,
            accent: LuiColors.light.accent,
            accentText: LuiColors.light.accentText,
            accentBorder: LuiColors.light.accentBorder,
            focusRing: LuiColors.light.focusRing,
            accentIcon: LuiColors.light.accentIcon,
            accentTint: LuiColors.light.accentTint,
            success: LuiColors.light.success,
            successText: LuiColors.light.successText,
            successStrong: LuiColors.light.successStrong,
            successTint: LuiColors.light.successTint,
            danger: LuiColors.light.danger,
            dangerText: LuiColors.light.dangerText,
            dangerTint: LuiColors.light.dangerTint,
          ),
          LuiColors.light,
        );
      });
    });

    group('lerp', () {
      test('returns this set at 0 and the other at 1', () {
        expect(LuiColors.dark.lerp(LuiColors.light, 0), LuiColors.dark);
        expect(LuiColors.dark.lerp(LuiColors.light, 1), LuiColors.light);
      });

      test('blends each role in between', () {
        expect(
          LuiColors.dark.lerp(LuiColors.light, 0.5).text,
          Color.lerp(LuiColors.dark.text, LuiColors.light.text, 0.5),
        );
      });

      test('returns the same instance when lerping to itself', () {
        expect(LuiColors.dark.lerp(LuiColors.dark, 0.5), same(LuiColors.dark));
      });
    });
  });
}
