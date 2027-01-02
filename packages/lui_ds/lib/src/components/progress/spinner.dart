import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/foundation/spinner_arc.dart';
import 'package:lui_ds/src/theme/theme.dart';

/// A turning arc for work whose progress is not known.
///
/// It is a live region, so a screen reader announces it when it appears. It
/// stands still when the platform asks for no animations or reduced motion.
class LuiSpinner extends StatelessWidget {
  /// Creates a spinner that reads as [busyLabel].
  const LuiSpinner({required this.busyLabel, super.key});

  /// What a screen reader says is going on, since the spinner has no text.
  final String busyLabel;

  static const double _dimension = 24;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      role: SemanticsRole.loadingSpinner,
      label: busyLabel,
      child: SpinnerArc(
        color: context.luiTheme.colors.accentMark,
        dimension: _dimension,
      ),
    );
  }
}
