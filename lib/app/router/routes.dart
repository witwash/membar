import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:membar/ingredients/ingredients.dart';
import 'package:membar/libraries/libraries.dart';
import 'package:membar/quiz/quiz.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/starter_catalog/starter_catalog.dart';

part 'routes.g.dart';

/// The recipe list of the active library, under which every other screen
/// sits.
@TypedGoRoute<RecipesRoute>(
  path: '/',
  name: 'recipes',
  routes: [
    // Ahead of `recipes/:recipeId`, which would otherwise read `new` as an id.
    TypedGoRoute<RecipeNewRoute>(path: 'recipes/new', name: 'recipe-new'),
    TypedGoRoute<RecipeDetailsRoute>(
      path: 'recipes/:recipeId',
      name: 'recipe-details',
      routes: [
        TypedGoRoute<RecipeEditRoute>(path: 'edit', name: 'recipe-edit'),
      ],
    ),
    TypedGoRoute<LibrariesRoute>(
      path: 'libraries',
      name: 'libraries',
      routes: [
        TypedGoRoute<LibraryFieldsRoute>(
          path: ':libraryId/fields',
          name: 'library-fields',
        ),
        TypedGoRoute<StarterCatalogRoute>(
          path: ':libraryId/starters',
          name: 'starter-catalog',
        ),
      ],
    ),
    TypedGoRoute<IngredientsRoute>(path: 'ingredients', name: 'ingredients'),
    TypedGoRoute<QuizRoute>(path: 'quiz', name: 'quiz'),
    TypedGoRoute<QuizStatsRoute>(path: 'stats', name: 'quiz-stats'),
  ],
)
@immutable
class RecipesRoute extends GoRouteData with $RecipesRoute {
  /// Creates a [RecipesRoute].
  const RecipesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const RecipesPage();
}

/// The editor on a new recipe in the library carrying [libraryId].
@immutable
class RecipeNewRoute extends GoRouteData with $RecipeNewRoute {
  /// Creates a [RecipeNewRoute] adding to the library carrying [libraryId].
  const RecipeNewRoute({required this.libraryId});

  /// The id of the library the new recipe is added to.
  final String libraryId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      RecipeEditorPage.add(libraryId: libraryId);
}

/// The details of the recipe carrying [recipeId].
@immutable
class RecipeDetailsRoute extends GoRouteData with $RecipeDetailsRoute {
  /// Creates a [RecipeDetailsRoute] for the recipe carrying [recipeId].
  const RecipeDetailsRoute({required this.recipeId});

  /// The id of the recipe shown.
  final String recipeId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      RecipeDetailsPage(recipeId: recipeId);
}

/// The editor on the recipe carrying [recipeId], above its details.
@immutable
class RecipeEditRoute extends GoRouteData with $RecipeEditRoute {
  /// Creates a [RecipeEditRoute] for the recipe carrying [recipeId].
  const RecipeEditRoute({required this.recipeId});

  /// The id of the recipe being changed.
  final String recipeId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      RecipeEditorPage.edit(recipeId: recipeId);
}

/// The screen that creates, renames and deletes libraries.
@immutable
class LibrariesRoute extends GoRouteData with $LibrariesRoute {
  /// Creates a [LibrariesRoute].
  const LibrariesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const LibrariesPage();
}

/// The fields of the library carrying [libraryId].
@immutable
class LibraryFieldsRoute extends GoRouteData with $LibraryFieldsRoute {
  /// Creates a [LibraryFieldsRoute] for the library carrying [libraryId].
  const LibraryFieldsRoute({required this.libraryId});

  /// The id of the library whose fields are edited.
  final String libraryId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      LibraryFieldsPage(libraryId: libraryId);
}

/// The starter recipes offered for import into the library carrying
/// [libraryId].
@immutable
class StarterCatalogRoute extends GoRouteData with $StarterCatalogRoute {
  /// Creates a [StarterCatalogRoute] importing into the library carrying
  /// [libraryId].
  const StarterCatalogRoute({required this.libraryId});

  /// The id of the library the picked recipes are imported into.
  final String libraryId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      StarterCatalogPage(libraryId: libraryId);
}

/// The screen that curates the ingredients catalog.
@immutable
class IngredientsRoute extends GoRouteData with $IngredientsRoute {
  /// Creates an [IngredientsRoute].
  const IngredientsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const IngredientsPage();
}

/// A flash-card quiz over the recipes carrying [ids], in that order.
@immutable
class QuizRoute extends GoRouteData with $QuizRoute {
  /// Creates a [QuizRoute] dealing the recipes carrying [ids].
  const QuizRoute({this.ids = const []});

  /// The ids of the recipes in the deck, in the order they are dealt.
  final List<String> ids;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      QuizPage(recipeIds: ids);
}

/// How the active library is faring in quizzes.
@immutable
class QuizStatsRoute extends GoRouteData with $QuizStatsRoute {
  /// Creates a [QuizStatsRoute].
  const QuizStatsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const QuizStatsPage();
}
