import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The turning arc in a busy `LuiButton`.
///
/// It stands still when the platform asks for no animations or reduced
/// motion; the busy label next to it carries the meaning.
class ButtonSpinner extends StatefulWidget {
  /// Creates a spinner [dimension] wide and high.
  const ButtonSpinner({
    required this.color,
    required this.dimension,
    super.key,
  });

  /// The arc's color.
  final Color color;

  /// The width and height.
  final double dimension;

  @override
  State<ButtonSpinner> createState() => _ButtonSpinnerState();
}

class _ButtonSpinnerState extends State<ButtonSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turns = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.reduceMotionOf(context);
    if (still) {
      _turns.reset();
    } else if (!_turns.isAnimating) {
      _turns.repeat();
    }
  }

  @override
  void dispose() {
    _turns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _turns,
      child: CustomPaint(
        size: Size.square(widget.dimension),
        painter: _ArcPainter(widget.color),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter(this.color);

  final Color color;

  static const double _strokeWidth = 2;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawArc(
      (Offset.zero & size).deflate(_strokeWidth / 2),
      -math.pi / 2,
      math.pi * 1.5,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = _strokeWidth,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) => color != oldDelegate.color;
}
