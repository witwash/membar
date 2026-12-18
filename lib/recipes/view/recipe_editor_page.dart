import 'package:cover_photo_picker/cover_photo_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// The recipe form over the schema of the library carrying [libraryId], on a
/// new recipe unless [recipeId] is given.
class RecipeEditorPage extends StatelessWidget {
  /// Creates a [RecipeEditorPage] in the library carrying [libraryId].
  ///
  /// [recipeId] is null when adding, and the id of the recipe being changed
  /// when editing.
  const RecipeEditorPage({required this.libraryId, this.recipeId, super.key});

  /// The route that pushes the editor in the library carrying [libraryId], on
  /// the recipe carrying [recipeId] or on a new one.
  static Route<void> route({required String libraryId, String? recipeId}) {
    return MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'recipe-editor'),
      builder: (_) =>
          RecipeEditorPage(libraryId: libraryId, recipeId: recipeId),
    );
  }

  /// Pushes the editor in the library carrying [libraryId], on a new recipe
  /// unless [recipeId] is given.
  ///
  /// Every entry point — the list's `+`, its empty state, and details' edit
  /// action — goes through here, so they all push the same route.
  static void open(
    BuildContext context, {
    required String libraryId,
    String? recipeId,
  }) {
    Navigator.of(context).push(route(libraryId: libraryId, recipeId: recipeId));
  }

  /// The id of the library the recipe belongs to.
  final String libraryId;

  /// The id of the recipe being edited, or null when adding a new one.
  final String? recipeId;

  @override
  Widget build(BuildContext context) {
    return RecipesLookup<({Library library, Recipe? recipe})>(
      resolve: (state) {
        final library = state.libraryById(libraryId);
        if (library == null) return null;
        if (recipeId case final recipeId?) {
          final recipe = state.recipeById(recipeId);
          // Saving writes the recipe under [libraryId], so a recipe from
          // another library would be moved there with a foreign schema.
          if (recipe == null || recipe.libraryId != libraryId) return null;
          return (library: library, recipe: recipe);
        }
        return (library: library, recipe: null);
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
