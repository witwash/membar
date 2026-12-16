import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/tokens/ramps.dart';

/// The color roles every `lui_ds` component paints with.
///
/// Components read roles, never ramps and never the platform brightness, so
/// [dark] and [light] are two mappings of the same roles onto the ramps.
@immutable
class LuiColors extends Equatable {
  /// Creates a set of color roles.
  const LuiColors({
    required this.background,
    required this.surface,
    required this.surfaceSunken,
    required this.track,
    required this.border,
    required this.borderStrong,
    required this.divider,
    required this.text,
    required this.textSecondary,
    required this.textMuted,
    required this.textSubtle,
    required this.accent,
    required this.accentText,
    required this.accentBorder,
    required this.focusRing,
    required this.accentIcon,
    required this.accentTint,
    required this.success,
    required this.successText,
    required this.successStrong,
    required this.successTint,
    required this.danger,
    required this.dangerText,
    required this.dangerTint,
  });

  /// The roles transcribed from `Membar.dc.html`, which is dark throughout.
  static const dark = LuiColors(
    background: Color(0xFF17161B),
    surface: Color(0xFF232228),
    surfaceSunken: Color(0xFF1E1C22),
    track: LuiRamps.neutral900,
    border: LuiRamps.neutral800,
    borderStrong: LuiRamps.neutral700,
    divider: Color.fromRGBO(0xE9, 0xE7, 0xE4, 0.16),
    text: Color(0xFFE9E7E4),
    textSecondary: Color(0xFFBAB4BD),
    textMuted: Color(0xFF9B96A6),
    textSubtle: LuiRamps.neutral600,
    accent: LuiRamps.accent500,
    accentText: LuiRamps.accent300,
    accentBorder: LuiRamps.accent500,
    focusRing: LuiRamps.accent500,
    accentIcon: LuiRamps.accent400,
    accentTint: Color.fromRGBO(0xF2, 0x76, 0x1E, 0.14),
    success: LuiRamps.success500,
    successText: LuiRamps.success300,
    successStrong: LuiRamps.success700,
    successTint: Color.fromRGBO(0x57, 0xA0, 0x6D, 0.16),
    danger: LuiRamps.danger500,
    dangerText: LuiRamps.danger300,
    dangerTint: Color.fromRGBO(0xC9, 0x3F, 0x49, 0.16),
  );

  /// The roles derived from [dark] for a light surface.
  ///
  /// Orenji on a light background is 2.85:1, so text, borders and icons step
  /// down the accent ramp to clear WCAG; fills keep the base hue.
  static const light = LuiColors(
    background: LuiRamps.neutral100,
    surface: LuiRamps.neutral50,
    surfaceSunken: LuiRamps.neutral200,
    track: LuiRamps.neutral200,
    border: LuiRamps.neutral300,
    borderStrong: LuiRamps.neutral400,
    divider: Color.fromRGBO(0x17, 0x16, 0x1B, 0.14),
    text: Color(0xFF17161B),
    textSecondary: LuiRamps.neutral800,
    textMuted: LuiRamps.neutral700,
    // 3:1 on the light background: icons and decoration only, never text.
    textSubtle: LuiRamps.neutral600,
    accent: LuiRamps.accent500,
    accentText: LuiRamps.accent700,
    accentBorder: LuiRamps.accent600,
    focusRing: LuiRamps.accent600,
    accentIcon: LuiRamps.accent600,
    accentTint: Color.fromRGBO(0xF2, 0x76, 0x1E, 0.12),
    success: LuiRamps.success700,
    successText: LuiRamps.success700,
    successStrong: LuiRamps.success800,
    successTint: Color.fromRGBO(0x57, 0xA0, 0x6D, 0.14),
    danger: LuiRamps.danger600,
    dangerText: LuiRamps.danger600,
    dangerTint: Color.fromRGBO(0xC9, 0x3F, 0x49, 0.12),
  );

  /// The screen behind everything else.
  final Color background;

  /// Cards and inputs.
  final Color surface;

  /// Surfaces set below [background]: the tab bar, rows, a flashcard's back.
  final Color surfaceSunken;

  /// The unfilled part of a progress bar or ring, and the avatar fill.
  final Color track;

  /// The hairline around a surface.
  final Color border;

  /// The hairline around a raised or hovered surface.
  final Color borderStrong;

  /// The rule between list rows; it fades out over its ends.
  final Color divider;

  /// Primary text.
  final Color text;

  /// Supporting text next to [text].
  final Color textSecondary;

  /// Labels and metadata.
  final Color textMuted;

  /// The quietest ink. In light it only clears 3:1, so it marks icons and
  /// decoration, never text.
  final Color textSubtle;

  /// Orenji fills and marks.
  final Color accent;

  /// Text set in the accent hue.
  final Color accentText;

  /// The outline of a primary button or a selected control.
  final Color accentBorder;

  /// The keyboard focus ring.
  final Color focusRing;

  /// Icons set in the accent hue.
  final Color accentIcon;

  /// The wash behind a selected chip, tab or row.
  final Color accentTint;

  /// Correct-answer marks.
  final Color success;

  /// Text that reports a correct answer.
  final Color successText;

  /// A solid correct-answer fill.
  final Color successStrong;

  /// The wash behind a correct answer.
  final Color successTint;

  /// Destructive actions and errors. A missed quiz answer is not an error and
  /// stays neutral.
  final Color danger;

  /// Error and destructive text.
  final Color dangerText;

  /// The wash behind an error.
  final Color dangerTint;

  /// Returns a copy with the given roles replaced.
  LuiColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceSunken,
    Color? track,
    Color? border,
    Color? borderStrong,
    Color? divider,
    Color? text,
    Color? textSecondary,
    Color? textMuted,
    Color? textSubtle,
    Color? accent,
    Color? accentText,
    Color? accentBorder,
    Color? focusRing,
    Color? accentIcon,
    Color? accentTint,
    Color? success,
    Color? successText,
    Color? successStrong,
    Color? successTint,
    Color? danger,
    Color? dangerText,
    Color? dangerTint,
  }) {
    return LuiColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      track: track ?? this.track,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      divider: divider ?? this.divider,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textSubtle: textSubtle ?? this.textSubtle,
      accent: accent ?? this.accent,
      accentText: accentText ?? this.accentText,
      accentBorder: accentBorder ?? this.accentBorder,
      focusRing: focusRing ?? this.focusRing,
      accentIcon: accentIcon ?? this.accentIcon,
      accentTint: accentTint ?? this.accentTint,
      success: success ?? this.success,
      successText: successText ?? this.successText,
      successStrong: successStrong ?? this.successStrong,
      successTint: successTint ?? this.successTint,
      danger: danger ?? this.danger,
      dangerText: dangerText ?? this.dangerText,
      dangerTint: dangerTint ?? this.dangerTint,
    );
  }

  /// Interpolates every role from this set towards [other] by [t].
  LuiColors lerp(LuiColors other, double t) {
    if (identical(this, other)) return this;
    final a = this;
    final b = other;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return LuiColors(
      background: c(a.background, b.background),
      surface: c(a.surface, b.surface),
      surfaceSunken: c(a.surfaceSunken, b.surfaceSunken),
      track: c(a.track, b.track),
      border: c(a.border, b.border),
      borderStrong: c(a.borderStrong, b.borderStrong),
      divider: c(a.divider, b.divider),
      text: c(a.text, b.text),
      textSecondary: c(a.textSecondary, b.textSecondary),
      textMuted: c(a.textMuted, b.textMuted),
      textSubtle: c(a.textSubtle, b.textSubtle),
      accent: c(a.accent, b.accent),
      accentText: c(a.accentText, b.accentText),
      accentBorder: c(a.accentBorder, b.accentBorder),
      focusRing: c(a.focusRing, b.focusRing),
      accentIcon: c(a.accentIcon, b.accentIcon),
      accentTint: c(a.accentTint, b.accentTint),
      success: c(a.success, b.success),
      successText: c(a.successText, b.successText),
      successStrong: c(a.successStrong, b.successStrong),
      successTint: c(a.successTint, b.successTint),
      danger: c(a.danger, b.danger),
      dangerText: c(a.dangerText, b.dangerText),
      dangerTint: c(a.dangerTint, b.dangerTint),
    );
  }

  @override
  List<Object> get props => [
    background,
    surface,
    surfaceSunken,
    track,
    border,
    borderStrong,
    divider,
    text,
    textSecondary,
    textMuted,
    textSubtle,
    accent,
    accentText,
    accentBorder,
    focusRing,
    accentIcon,
    accentTint,
    success,
    successText,
    successStrong,
    successTint,
    danger,
    dangerText,
    dangerTint,
  ];
}
