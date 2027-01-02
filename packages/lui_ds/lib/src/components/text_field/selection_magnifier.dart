import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/theme/theme.dart';
import 'package:lui_ds/src/tokens/radii.dart';
import 'package:lui_ds/src/tokens/spacing.dart';

/// The loupe over the text while a finger drags the caret or a handle, which
/// the finger would otherwise cover.
class SelectionMagnifier extends StatelessWidget {
  /// Creates a loupe that follows [info].
  const SelectionMagnifier({required this.info, super.key});

  /// Shows this loupe from an [EditableText].
  static final TextMagnifierConfiguration configuration =
      TextMagnifierConfiguration(
        shouldDisplayHandlesInMagnifier: false,
        magnifierBuilder: (context, controller, info) =>
            SelectionMagnifier(info: info),
      );

  /// Where the finger and the text it is on are.
  final ValueListenable<MagnifierInfo> info;

  /// The width and height of the loupe.
  static const size = Size(96, 40);

  static const double _scale = 1.25;
  static const double _gap = LuiSpacing.spacing150;

  @override
  Widget build(BuildContext context) {
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    final shadows = context.luiTheme.shadows.md;

    return ValueListenableBuilder(
      valueListenable: info,
      builder: (context, info, _) {
        final line = info.currentLineBoundaries;
        final focus = Offset(
          clampDouble(info.globalGesturePosition.dx, line.left, line.right),
          info.caretRect.center.dy,
        );
        final loupe = MagnifierController.shiftWithinBounds(
          bounds: screen,
          rect: Rect.fromLTWH(
            focus.dx - size.width / 2,
            info.caretRect.top - _gap - size.height,
            size.width,
            size.height,
          ),
        );

        return Positioned(
          left: loupe.left,
          top: loupe.top,
          child: RawMagnifier(
            size: size,
            magnificationScale: _scale,
            focalPointOffset: focus - loupe.center,
            clipBehavior: Clip.hardEdge,
            decoration: MagnifierDecoration(
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(LuiRadii.radius100),
                ),
              ),
              shadows: shadows,
            ),
          ),
        );
      },
    );
  }
}
