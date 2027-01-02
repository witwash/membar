import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/theme/theme.dart';
import 'package:lui_ds/src/tokens/spacing.dart';

/// Draws the 2dp keyboard focus ring around [child], 2dp clear of its edge.
///
/// The ring is painted outside the child and takes no space, so showing it
/// moves nothing. An ancestor that clips to the child's bounds hides it.
class LuiFocusRing extends StatelessWidget {
  /// Creates a focus ring around [child], drawn while [visible].
  const LuiFocusRing({
    required this.visible,
    required this.borderRadius,
    required this.child,
    super.key,
  });

  /// Whether the ring is drawn.
  ///
  /// Pass whether `LuiInteractive` reports [WidgetState.focused], which it
  /// does only in keyboard highlight mode.
  final bool visible;

  /// The corner radius of [child]; the ring follows it at its offset.
  final double borderRadius;

  /// The control the ring surrounds.
  final Widget child;

  static const double _width = 2;
  static const double _gap = LuiSpacing.spacing25;

  // BorderSide paints from -width * (1 - align) / 2 to width * (1 + align) / 2
  // outside the edge, so an align above 1 leaves a gap.
  static const double _strokeAlign = 1 + 2 * _gap / _width;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: visible
            ? Border.all(
                color: context.luiTheme.colors.focusRing,
                width: _width,
                strokeAlign: _strokeAlign,
              )
            : null,
      ),
      child: child,
    );
  }
}
