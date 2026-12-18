import 'package:material_ui/material_ui.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// The details of the recipe carrying [recipeId], described by its library's
/// schema.
class RecipeDetailsPage extends StatelessWidget {
  /// Creates a [RecipeDetailsPage] for the recipe carrying [recipeId].
  const RecipeDetailsPage({required this.recipeId, super.key});

  /// The route that pushes the details of the recipe carrying [recipeId].
  static Route<void> route({required String recipeId}) {
    return MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'recipe-details'),
      builder: (_) => RecipeDetailsPage(recipeId: recipeId),
    );
  }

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
