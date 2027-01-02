import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Takes up at least 48×48 and centers a smaller [child] in that space.
///
/// It only reserves the space: a gesture detector and a semantics node placed
/// above it cover the whole area. `LuiInteractive` does both, so a component
/// built on it never needs this widget directly.
///
/// The child is laid out with the incoming constraints, so a parent that
/// stretches the target stretches the visual too.
class LuiTapTarget extends SingleChildRenderObjectWidget {
  /// Creates a tap target around [child].
  const LuiTapTarget({required Widget super.child, super.key});

  /// The smallest width and height of a tap target.
  static const double minDimension = 48;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTapTarget();
}

class _RenderTapTarget extends RenderShiftedBox {
  _RenderTapTarget() : super(null);

  static double _atLeastMin(double extent) =>
      math.max(extent, LuiTapTarget.minDimension);

  @override
  double computeMinIntrinsicWidth(double height) =>
      _atLeastMin(super.computeMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _atLeastMin(super.computeMaxIntrinsicWidth(height));

  @override
  double computeMinIntrinsicHeight(double width) =>
      _atLeastMin(super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _atLeastMin(super.computeMaxIntrinsicHeight(width));

  Size _sizeAround(Size child, BoxConstraints constraints) => constraints
      .constrain(Size(_atLeastMin(child.width), _atLeastMin(child.height)));

  static Offset _centered(Size outer, Size inner) =>
      Alignment.center.alongOffset(outer - inner as Offset);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sizeAround(child!.getDryLayout(constraints), constraints);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final childBaseline = child!.getDryBaseline(constraints, baseline);
    if (childBaseline == null) return null;
    final childSize = child!.getDryLayout(constraints);
    final size = _sizeAround(childSize, constraints);
    return childBaseline + _centered(size, childSize).dy;
  }

  @override
  void performLayout() {
    final child = this.child!..layout(constraints, parentUsesSize: true);
    size = _sizeAround(child.size, constraints);
    (child.parentData! as BoxParentData).offset = _centered(size, child.size);
  }
}
