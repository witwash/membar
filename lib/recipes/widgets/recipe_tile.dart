import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// One row of the recipe list: the recipe's photo, its name, and its tags.
class RecipeTile extends StatelessWidget {
  /// Creates a [RecipeTile] for [recipe], calling [onPress] when it is tapped.
  const RecipeTile({
    required this.recipe,
    required this.onPress,
    this.imagePath,
    this.problematic = false,
    super.key,
  });

  /// The recipe this tile stands for.
  final Recipe recipe;

  /// Called when the tile is tapped.
  final VoidCallback onPress;

  /// The absolute path of the recipe's photo, or null when it has none.
  final String? imagePath;

  /// Whether the recipe was missed recently enough to need practice, which
  /// the tile flags with a tag.
  final bool problematic;

  @override
  Widget build(BuildContext context) {
    return FTile(
      // The title already names the recipe, so the photo stays silent.
      prefix: RecipeImage(
        path: imagePath,
        semanticLabel: context.l10n.recipePhotoLabel(recipe.name),
        excludeFromSemantics: true,
      ),
      title: Text(recipe.name),
      subtitle: recipe.tags.isEmpty ? null : Text(recipe.tags.join(' · ')),
      suffix: problematic
          ? LuiTag(
              label: context.l10n.recipeProblematicBadge,
              variant: LuiTagVariant.accent,
            )
          : null,
      onPress: onPress,
    );
  }
}
