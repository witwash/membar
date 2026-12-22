import 'package:flutter/widgets.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// The details of the recipe carrying [recipeId], described by its library's
/// schema.
class RecipeDetailsPage extends StatelessWidget {
  /// Creates a [RecipeDetailsPage] for the recipe carrying [recipeId].
  const RecipeDetailsPage({required this.recipeId, super.key});

  /// The id of the recipe shown.
  final String recipeId;

  @override
  Widget build(BuildContext context) {
    return RecipesLookup<({Recipe recipe, Library library})>(
      resolve: (state) {
        final recipe = state.recipeById(recipeId);
        if (recipe == null) return null;
        final library = state.libraryById(recipe.libraryId);
        return library == null ? null : (recipe: recipe, library: library);
      },
      builder: (_, resolved) =>
          RecipeDetailsView(recipe: resolved.recipe, library: resolved.library),
    );
  }
}
