import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/components/progress/progress_semantics.dart';
import 'package:lui_ds/src/foundation/text_scale.dart';
import 'package:lui_ds/src/theme/theme.dart';

/// A ring filled clockwise from the top up to [value], around a [child] such
/// as a score.
///
/// It grows with the text scale, so [child] keeps fitting inside it.
class LuiProgressRing extends StatelessWidget {
  /// Creates a ring filled up to [value].
  const LuiProgressRing({
    required this.value,
    required this.semanticLabel,
    this.child,
    super.key,
  }) : assert(value >= 0 && value <= 1, 'value must be between 0 and 1');

  /// The filled fraction, from 0 to 1. A screen reader hears it as a
  /// percentage.
  final double value;

  /// What the ring measures. It is read instead of [child], so it includes
  /// anything [child] says beyond the percentage.
  final String semanticLabel;

  /// What the ring surrounds.
  final Widget? child;

  static const double _dimension = 104;
  static const double _strokeWidth = 11;

  @override
  Widget build(BuildContext context) {
    final theme = context.luiTheme;
    final colors = theme.colors;

    return ProgressSemantics(
      label: semanticLabel,
      value: value,
      child: CustomPaint(
        painter: _RingPainter(
          value: value,
          track: colors.track,
          fill: colors.accentMark,
        ),
        child: SizedBox.square(
          // The smallest text grows the most, so whatever the child is set in
          // grows no faster than the ring.
          dimension: scaleWithText(
            context,
            _dimension,
            style: theme.typography.micro,
          ),
          child: Padding(
            padding: const EdgeInsets.all(_strokeWidth),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.value,
    required this.track,
    required this.fill,
  });

  final double value;
  final Color track;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(LuiProgressRing._strokeWidth / 2);
    canvas
      ..drawCircle(rect.center, rect.width / 2, _stroke(track))
      ..drawArc(rect, -math.pi / 2, 2 * math.pi * value, false, _stroke(fill));
  }

  static Paint _stroke(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = LuiProgressRing._strokeWidth;

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      value != oldDelegate.value ||
      track != oldDelegate.track ||
      fill != oldDelegate.fill;
}
