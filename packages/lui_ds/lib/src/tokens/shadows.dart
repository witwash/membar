import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/tokens/ramps.dart';

/// Elevation, drawn as a 1px ring plus, above [sm], a soft ambient shadow.
///
/// The ring replaces a border so a raised surface keeps its size. Unlike CSS
/// `box-shadow`, a `BoxDecoration` paints its shadows under the whole box, so
/// these elevations assume an opaque fill: on a tint they show through.
class LuiShadows extends Equatable {
  /// Creates a set of elevations.
  const LuiShadows({required this.sm, required this.md, required this.lg});

  /// `--shadow-sm`, `--shadow-md` and `--shadow-lg` from `Membar.dc.html`.
  static const dark = LuiShadows(
    sm: [BoxShadow(color: LuiRamps.neutral800, spreadRadius: 1)],
    md: [
      BoxShadow(color: LuiRamps.neutral700, spreadRadius: 1),
      BoxShadow(
        color: Color.fromRGBO(0, 0, 0, 0.55),
        offset: Offset(0, 6),
        blurRadius: 18,
      ),
    ],
    lg: [
      BoxShadow(color: LuiRamps.neutral500, spreadRadius: 1),
      BoxShadow(
        color: Color.fromRGBO(0, 0, 0, 0.65),
        offset: Offset(0, 16),
        blurRadius: 40,
      ),
    ],
  );

  /// [dark] with light rings and the ambient black cut to 12–18%, which
  /// reads as the same depth on a light background.
  static const light = LuiShadows(
    sm: [BoxShadow(color: LuiRamps.neutral300, spreadRadius: 1)],
    md: [
      BoxShadow(color: LuiRamps.neutral400, spreadRadius: 1),
      BoxShadow(
        color: Color.fromRGBO(0, 0, 0, 0.12),
        offset: Offset(0, 6),
        blurRadius: 18,
      ),
    ],
    lg: [
      BoxShadow(color: LuiRamps.neutral500, spreadRadius: 1),
      BoxShadow(
        color: Color.fromRGBO(0, 0, 0, 0.18),
        offset: Offset(0, 16),
        blurRadius: 40,
      ),
    ],
  );

  /// A hairline: cards and inputs at rest.
  final List<BoxShadow> sm;

  /// Raised: menus, popovers and hovered cards.
  final List<BoxShadow> md;

  /// Floating: dialogs and sheets.
  final List<BoxShadow> lg;

  /// Returns a copy with the given elevations replaced.
  LuiShadows copyWith({
    List<BoxShadow>? sm,
    List<BoxShadow>? md,
    List<BoxShadow>? lg,
  }) {
    return LuiShadows(sm: sm ?? this.sm, md: md ?? this.md, lg: lg ?? this.lg);
  }

  /// Interpolates every elevation from this set towards [other] by [t].
  LuiShadows lerp(LuiShadows other, double t) {
    if (identical(this, other)) return this;
    return LuiShadows(
      sm: BoxShadow.lerpList(sm, other.sm, t)!,
      md: BoxShadow.lerpList(md, other.md, t)!,
      lg: BoxShadow.lerpList(lg, other.lg, t)!,
    );
  }

  @override
  List<Object> get props => [sm, md, lg];
}
