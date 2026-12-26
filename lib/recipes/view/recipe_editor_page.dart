import 'package:cover_photo_picker/cover_photo_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// The recipe form over a library's schema: on a new recipe in the library
/// carrying [libraryId], or on the recipe carrying [recipeId] in its own
/// library.
class RecipeEditorPage extends StatelessWidget {
  /// Creates a [RecipeEditorPage] adding a recipe to the library carrying
  /// [libraryId].
  const RecipeEditorPage.add({required String this.libraryId, super.key})
    : recipeId = null;

  /// Creates a [RecipeEditorPage] changing the recipe carrying [recipeId].
  const RecipeEditorPage.edit({required String this.recipeId, super.key})
    : libraryId = null;

  /// The id of the library a new recipe is added to, or null when editing.
  final String? libraryId;

  /// The id of the recipe being edited, or null when adding a new one.
  final String? recipeId;

  @override
  Widget build(BuildContext context) {
    return RecipesLookup<({Library library, Recipe? recipe})>(
      resolve: (state) {
        if (recipeId case final recipeId?) {
          final recipe = state.recipeById(recipeId);
          final library = recipe == null
              ? null
              : state.libraryById(recipe.libraryId);
          return library == null ? null : (library: library, recipe: recipe);
        }
        final library = state.libraryById(libraryId!);
        return library == null ? null : (library: library, recipe: null);
      },
      builder: (_, resolved) => BlocProvider(
        create: (context) => RecipeCoverCubit(
          picker: context.read<CoverPhotoPicker>(),
          keptFileName: resolved.recipe?.imageFileName,
        ),
        child: RecipeEditorView(
          library: resolved.library,
          recipe: resolved.recipe,
        ),
      ),
    );
  }
}
