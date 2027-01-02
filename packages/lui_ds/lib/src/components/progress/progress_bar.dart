import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/components/progress/progress_semantics.dart';
import 'package:lui_ds/src/theme/theme.dart';
import 'package:lui_ds/src/tokens/radii.dart';

/// What the filled part of a [LuiProgressBar] stands for.
enum LuiProgressTone {
  /// Progress through something.
  accent,

  /// Answers that were correct.
  success,
}

/// A thin bar, as wide as its parent allows, filled up to [value].
///
/// For work whose progress is not known, use `LuiSpinner`.
class LuiProgressBar extends StatelessWidget {
  /// Creates a bar filled up to [value].
  const LuiProgressBar({
    required this.value,
    required this.semanticLabel,
    this.tone = LuiProgressTone.accent,
    super.key,
  }) : assert(value >= 0 && value <= 1, 'value must be between 0 and 1');

  /// The filled fraction, from 0 to 1. A screen reader hears it as a
  /// percentage.
  final double value;

  /// What is progressing, since the bar has no text.
  final String semanticLabel;

  /// The fill's meaning.
  final LuiProgressTone tone;

  static const double _height = 5;

  @override
  Widget build(BuildContext context) {
    final colors = context.luiTheme.colors;
    final radius = BorderRadius.circular(LuiRadii.radiusFull);

    return ProgressSemantics(
      label: semanticLabel,
      value: value,
      child: Container(
        height: _height,
        alignment: AlignmentDirectional.centerStart,
        decoration: BoxDecoration(color: colors.track, borderRadius: radius),
        child: FractionallySizedBox(
          widthFactor: value,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: switch (tone) {
                LuiProgressTone.accent => colors.accentMark,
                LuiProgressTone.success => colors.success,
              },
              borderRadius: radius,
            ),
          ),
        ),
      ),
    );
  }
}
