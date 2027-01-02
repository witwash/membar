import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/l10n/l10n.dart';

/// The image slot of a recipe with no photo, or with one that cannot be read.
class RecipePlaceholderImage extends StatelessWidget {
  /// Creates a [RecipePlaceholderImage] of [size] logical pixels square.
  const RecipePlaceholderImage({this.size = 48, super.key});

  /// The width and height of the slot, in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Semantics(
      label: context.l10n.recipeImagePlaceholderLabel,
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: theme.colors.muted,
          borderRadius: theme.style.borderRadius.md,
        ),
        child: Icon(
          LuiIcons.image,
          size: size / 2,
          color: theme.colors.mutedForeground,
        ),
      ),
    );
  }
}
