import 'package:flutter/widgets.dart';

/// The raw palette the color roles in `LuiColors` are picked from.
///
/// Components never read a ramp: they read roles, so a theme can remap a role
/// without touching a component. The accent and neutral steps are transcribed
/// from `Membar.dc.html`'s `:root`; success comes from its script's state
/// colors; danger and `neutral50` are additions the design does not draw.
abstract final class LuiRamps {
  /// `--color-accent-100`.
  static const accent100 = Color(0xFFFFF5EE);

  /// `--color-accent-200`.
  static const accent200 = Color(0xFFFFE6D4);

  /// `--color-accent-300`.
  static const accent300 = Color(0xFFFFC9A3);

  /// `--color-accent-400`.
  static const accent400 = Color(0xFFFFB078);

  /// `--color-accent-500`, Orenji: the one accent hue.
  static const accent500 = Color(0xFFF2761E);

  /// `--color-accent-600`.
  static const accent600 = Color(0xFFC25A15);

  /// `--color-accent-700`.
  static const accent700 = Color(0xFF8F4310);

  /// `--color-accent-800`.
  static const accent800 = Color(0xFF5E2D0D);

  /// `--color-accent-900`.
  static const accent900 = Color(0xFF3A1F0E);

  /// Not in the design: Nocturne forbids pure white, so the light surface
  /// needs a step above `neutral100`.
  static const neutral50 = Color(0xFFFDFCFB);

  /// `--color-neutral-100`.
  static const neutral100 = Color(0xFFF6F4F2);

  /// `--color-neutral-200`.
  static const neutral200 = Color(0xFFE8E5E1);

  /// `--color-neutral-300`.
  static const neutral300 = Color(0xFFD2CEC9);

  /// `--color-neutral-400`.
  static const neutral400 = Color(0xFFB8B4AE);

  /// `--color-neutral-500`.
  static const neutral500 = Color(0xFF98948E);

  /// `--color-neutral-600`.
  static const neutral600 = Color(0xFF7D7987);

  /// `--color-neutral-700`.
  static const neutral700 = Color(0xFF5A5762);

  /// `--color-neutral-800`.
  static const neutral800 = Color(0xFF403D46);

  /// `--color-neutral-900`.
  static const neutral900 = Color(0xFF2B2930);

  /// The design's correct-answer text.
  static const success300 = Color(0xFFB9DCC4);

  /// The design's correct-answer mark.
  static const success500 = Color(0xFF57A06D);

  /// The design's strong correct-answer fill.
  static const success700 = Color(0xFF33684A);

  /// Derived one step past [success700], so light keeps a strong fill that
  /// stays darker than its success text.
  static const success800 = Color(0xFF2A5640);

  /// Derived for danger text on dark surfaces.
  static const danger300 = Color(0xFFF0A3A8);

  /// The cherry from the app icon; destructive actions and errors only.
  static const danger500 = Color(0xFFC93F49);

  /// The icon's darker cherry.
  static const danger600 = Color(0xFFA83039);
}
