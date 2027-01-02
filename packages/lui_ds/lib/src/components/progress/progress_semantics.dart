import 'dart:ui';

import 'package:flutter/widgets.dart';

/// Announces [child] as a progress bar at [value], and silences whatever
/// [child] itself would say.
class ProgressSemantics extends StatelessWidget {
  /// Creates the semantics of a progress bar called [label].
  const ProgressSemantics({
    required this.label,
    required this.value,
    required this.child,
    super.key,
  });

  /// What is progressing.
  final String label;

  /// The progress, from 0 to 1.
  final double value;

  /// The visual.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      role: SemanticsRole.progressBar,
      label: label,
      // The role only accepts a plain number or percentage here, so this is
      // not a string the app could translate.
      value: '${(value * 100).round()}%',
      minValue: '0',
      maxValue: '100',
      child: ExcludeSemantics(child: child),
    );
  }
}
