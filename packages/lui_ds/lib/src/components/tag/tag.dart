import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/theme/theme.dart';
import 'package:lui_ds/src/tokens/radii.dart';
import 'package:lui_ds/src/tokens/spacing.dart';

/// How much a [LuiTag] stands out.
enum LuiTagVariant {
  /// A fact about an item, such as its glassware.
  neutral,

  /// A label worth noticing, such as a keyword or a recipe to practice.
  accent,

  /// An accent outline with no fill, such as a tag that is switched on.
  outline,
}

/// A small, static label.
///
/// It cannot be pressed: a control that looks like a tag puts one inside
/// something that can.
class LuiTag extends StatelessWidget {
  /// Creates a tag that reads [label].
  const LuiTag({
    required this.label,
    this.variant = LuiTagVariant.neutral,
    super.key,
  });

  /// The tag's text.
  final String label;

  /// The tag's emphasis.
  final LuiTagVariant variant;

  @override
  Widget build(BuildContext context) {
    final theme = context.luiTheme;
    final colors = theme.colors;
    final (foreground, fill) = switch (variant) {
      LuiTagVariant.neutral => (colors.textSecondary, colors.track),
      LuiTagVariant.accent => (colors.accentText, colors.accentTint),
      LuiTagVariant.outline => (colors.accentText, null),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: LuiSpacing.spacing100,
        vertical: LuiSpacing.spacing50,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(LuiRadii.radius75),
        border: variant == LuiTagVariant.outline
            ? Border.all(
                color: colors.accentBorder,
                // Inset, it would make this variant larger than the others.
                strokeAlign: BorderSide.strokeAlignOutside,
              )
            : null,
      ),
      child: Text(
        label,
        style: theme.typography.caption.copyWith(color: foreground),
      ),
    );
  }
}
