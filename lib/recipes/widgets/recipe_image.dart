import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:membar/recipes/recipes.dart';

/// A recipe's cover photo, center-filled and clipped to the placeholder's
/// rounded square, or [RecipePlaceholderImage] when there is no photo or its
/// file cannot be read.
class RecipeImage extends StatelessWidget {
  /// Creates a [RecipeImage] of the file at [path], [size] logical pixels
  /// square.
  const RecipeImage({
    required this.path,
    required this.semanticLabel,
    this.size = 48,
    this.excludeFromSemantics = false,
    super.key,
  });

  /// The absolute path of the photo, or null when the recipe has none.
  final String? path;

  /// What a screen reader says for the photo.
  final String semanticLabel;

  /// The width and height of the slot, in logical pixels.
  final double size;

  /// Whether the photo is left out of the semantics tree, for a parent that
  /// already names the recipe. The placeholder keeps its own label.
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) {
    final path = this.path;
    if (path == null) return RecipePlaceholderImage(size: size);

    return ClipRRect(
      borderRadius: context.theme.style.borderRadius.md,
      child: Image.file(
        File(path),
        width: size,
        height: size,
        fit: BoxFit.cover,
        // Decoding at the slot's size keeps a list of thumbnails from holding
        // full-size photos in memory.
        cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
        semanticLabel: semanticLabel,
        excludeFromSemantics: excludeFromSemantics,
        errorBuilder: (_, _, _) => RecipePlaceholderImage(size: size),
      ),
    );
  }
}
