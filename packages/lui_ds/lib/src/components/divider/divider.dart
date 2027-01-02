import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/theme/theme.dart';
import 'package:lui_ds/src/tokens/spacing.dart';

/// A horizontal hairline, as wide as its parent allows, that fades out at both
/// ends.
class LuiDivider extends StatelessWidget {
  /// Creates a divider.
  const LuiDivider({super.key});

  static const double _fade = LuiSpacing.spacing400;

  @override
  Widget build(BuildContext context) {
    final color = context.luiTheme.colors.divider;
    return SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(painter: _DividerPainter(color)),
    );
  }
}

class _DividerPainter extends CustomPainter {
  const _DividerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // On a divider shorter than both fades, they meet in the middle.
    final fade = math.min(LuiDivider._fade / size.width, 0.5);
    final transparent = color.withValues(alpha: 0);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [transparent, color, color, transparent],
          stops: [0, fade, 1 - fade, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_DividerPainter oldDelegate) => color != oldDelegate.color;
}
