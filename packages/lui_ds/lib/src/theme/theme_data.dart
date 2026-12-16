import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/tokens/colors.dart';
import 'package:lui_ds/src/tokens/shadows.dart';
import 'package:lui_ds/src/tokens/typography.dart';

/// Everything a `lui_ds` component reads from the theme: color roles, the
/// type scale and elevations.
///
/// Spacing and radii do not change with the theme, so they are constants on
/// `LuiSpacing` and `LuiRadii` instead.
@immutable
class LuiThemeData extends Equatable {
  /// Creates a theme from its parts.
  const LuiThemeData({
    required this.colors,
    required this.typography,
    required this.shadows,
  });

  /// The theme transcribed from the design, which is dark throughout.
  const LuiThemeData.dark()
    : colors = LuiColors.dark,
      typography = LuiTypography.inter,
      shadows = LuiShadows.dark;

  /// The theme derived from [LuiThemeData.dark] for a light surface.
  const LuiThemeData.light()
    : colors = LuiColors.light,
      typography = LuiTypography.inter,
      shadows = LuiShadows.light;

  /// The color roles.
  final LuiColors colors;

  /// The type scale.
  final LuiTypography typography;

  /// The elevations.
  final LuiShadows shadows;

  /// Returns a copy with the given parts replaced.
  LuiThemeData copyWith({
    LuiColors? colors,
    LuiTypography? typography,
    LuiShadows? shadows,
  }) {
    return LuiThemeData(
      colors: colors ?? this.colors,
      typography: typography ?? this.typography,
      shadows: shadows ?? this.shadows,
    );
  }

  /// Interpolates every part from this theme towards [other] by [t].
  LuiThemeData lerp(LuiThemeData other, double t) {
    if (identical(this, other)) return this;
    return LuiThemeData(
      colors: colors.lerp(other.colors, t),
      typography: typography.lerp(other.typography, t),
      shadows: shadows.lerp(other.shadows, t),
    );
  }

  @override
  List<Object> get props => [colors, typography, shadows];
}
