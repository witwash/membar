import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/theme/theme.dart';

/// The drag handles at the ends of a text selection, and under the caret.
///
/// It draws only the handles. The menu comes from
/// [EditableText.contextMenuBuilder], which [TextSelectionHandleControls]
/// leaves in charge.
class SelectionHandles extends TextSelectionControls
    with TextSelectionHandleControls {
  /// The width and height of a handle. The overlay that shows it adds the rest
  /// of a 48dp drag area around it.
  static const double dimension = 22;

  static const _round = Radius.circular(dimension / 2);

  @override
  Size getHandleSize(double textLineHeight) => const Size.square(dimension);

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) =>
      switch (type) {
        TextSelectionHandleType.left => const Offset(dimension, 0),
        TextSelectionHandleType.right => Offset.zero,
        // Rotating the handle lifts its point above its box.
        TextSelectionHandleType.collapsed => const Offset(dimension / 2, -4),
      };

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    final collapsed = type == TextSelectionHandleType.collapsed;
    // iOS moves the caret by dragging the text itself, with no handle.
    if (collapsed && defaultTargetPlatform == TargetPlatform.iOS) {
      return const SizedBox.shrink();
    }

    // A circle with one square corner, which points at the text.
    final handle = GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.luiTheme.colors.accentBorder,
          borderRadius: type == TextSelectionHandleType.left
              ? const BorderRadius.all(_round).copyWith(topRight: Radius.zero)
              : const BorderRadius.all(_round).copyWith(topLeft: Radius.zero),
        ),
        child: const SizedBox.square(dimension: dimension),
      ),
    );
    return collapsed
        ? Transform.rotate(angle: math.pi / 4, child: handle)
        : handle;
  }
}
