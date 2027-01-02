import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/theme/theme.dart';

/// A person's [initials] in a circle.
///
/// It grows with the text scale, so the initials keep fitting inside it.
class LuiAvatar extends StatelessWidget {
  /// Creates an avatar that shows [initials] and reads as [semanticLabel].
  const LuiAvatar({
    required this.initials,
    required this.semanticLabel,
    super.key,
  });

  /// One or two letters.
  final String initials;

  /// Who the avatar stands for, which a screen reader says instead of
  /// [initials].
  final String semanticLabel;

  static const double _dimension = 46;

  @override
  Widget build(BuildContext context) {
    final theme = context.luiTheme;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Container(
          width: MediaQuery.textScalerOf(context).scale(_dimension),
          height: MediaQuery.textScalerOf(context).scale(_dimension),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: theme.colors.track,
            shape: BoxShape.circle,
            boxShadow: theme.shadows.sm,
          ),
          child: Text(
            initials,
            style: theme.typography.bodyStrong.copyWith(
              color: theme.colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
