import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/theme/theme.dart';
import 'package:lui_ds/src/tokens/radii.dart';
import 'package:lui_ds/src/tokens/spacing.dart';

/// A rounded surface with a hairline edge that groups its [child].
class LuiCard extends StatelessWidget {
  /// Creates a card around [child].
  const LuiCard({
    required this.child,
    this.sunken = false,
    this.padding = const EdgeInsets.all(LuiSpacing.spacing200),
    super.key,
  });

  /// The card's content.
  final Widget child;

  /// Whether the card sits below the screen rather than on it, such as a
  /// flashcard whose answer is still hidden.
  final bool sunken;

  /// The space between the edge and [child]. A child that scrolls takes zero
  /// and pads its own content, so the content scrolls to the card's edge.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = context.luiTheme;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: sunken ? theme.colors.surfaceSunken : theme.colors.surface,
        borderRadius: BorderRadius.circular(LuiRadii.radius175),
        boxShadow: theme.shadows.sm,
      ),
      child: child,
    );
  }
}
