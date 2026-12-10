part of 'recipes_bloc.dart';

sealed class RecipesEvent extends Equatable {
  const RecipesEvent();

  @override
  List<Object?> get props => [];
}

/// Subscribes to the repository, replacing any existing subscription.
final class RecipesSubscriptionRequested extends RecipesEvent {
  const RecipesSubscriptionRequested();
}

/// Stores [recipe], replacing any recipe that already carries its id.
///
/// The recipe's `imageFileName` is the photo to keep: its existing name, or
/// null to remove it. A non-null [imageSourcePath] always wins: the file there
/// is copied in and replaces whatever name the recipe carries.
final class RecipesRecipeSaved extends RecipesEvent {
  const RecipesRecipeSaved(this.recipe, {this.imageSourcePath});

  final Recipe recipe;

  /// The newly picked photo to store with [recipe], or null to keep what the
  /// recipe names.
  final String? imageSourcePath;

  @override
  List<Object?> get props => [recipe, imageSourcePath];
}

/// Removes the recipe carrying [id].
final class RecipesRecipeDeleted extends RecipesEvent {
  const RecipesRecipeDeleted(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

/// Switches the library being browsed to the one carrying [libraryId].
final class RecipesLibrarySelected extends RecipesEvent {
  const RecipesLibrarySelected(this.libraryId);

  final String libraryId;

  @override
  List<Object?> get props => [libraryId];
}

/// Stores [library], replacing any library that already carries its id and
/// rewriting its recipes to match.
final class RecipesLibrarySaved extends RecipesEvent {
  const RecipesLibrarySaved(
    this.library, {
    this.ingredientLibrary,
    this.optionRenames = const {},
  });

  final Library library;

  /// A new ingredient library created alongside [library], which points at
  /// it, or null when [library] points at one that already exists.
  final IngredientLibrary? ingredientLibrary;

  /// The Select options retyped by this save, keyed by field id and then by
  /// the option's stored text.
  final Map<String, Map<String, String>> optionRenames;

  @override
  List<Object?> get props => [library, ingredientLibrary, optionRenames];
}

/// Removes the library carrying [id] and its recipes, making the library
/// carrying [successorId] the active one when [id] was.
final class RecipesLibraryDeleted extends RecipesEvent {
  const RecipesLibraryDeleted(this.id, {required this.successorId});

  final String id;

  final String successorId;

  @override
  List<Object?> get props => [id, successorId];
}

/// Removes the field carrying [fieldId] from the library carrying
/// [libraryId], along with every value recipes hold for it.
final class RecipesFieldDeleted extends RecipesEvent {
  const RecipesFieldDeleted({required this.libraryId, required this.fieldId});

  final String libraryId;

  final String fieldId;

  @override
  List<Object?> get props => [libraryId, fieldId];
}

/// Moves the field carrying [fieldId] within the library carrying
/// [libraryId] by [delta], leaving every value recipes hold for it in place.
final class RecipesFieldMoved extends RecipesEvent {
  const RecipesFieldMoved({
    required this.libraryId,
    required this.fieldId,
    required this.delta,
  });

  final String libraryId;

  final String fieldId;

  /// An offset in list positions: -1 is one place earlier, +1 one place later.
  final int delta;

  @override
  List<Object?> get props => [libraryId, fieldId, delta];
}

/// Stores [ingredient] in the catalog, replacing any entry that already
/// carries its id.
final class RecipesIngredientSaved extends RecipesEvent {
  const RecipesIngredientSaved(this.ingredient);

  final CatalogIngredient ingredient;

  @override
  List<Object?> get props => [ingredient];
}

/// Removes the catalog entry carrying [id], along with every recipe row
/// referencing it.
final class RecipesIngredientDeleted extends RecipesEvent {
  const RecipesIngredientDeleted(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

/// Imports the recipes of [set] picked in [names] into the library carrying
/// [libraryId], with their rows written in [system].
final class RecipesStarterRecipesImported extends RecipesEvent {
  const RecipesStarterRecipesImported({
    required this.libraryId,
    required this.set,
    required this.names,
    required this.system,
  });

  final String libraryId;

  final StarterSet set;

  /// The name each picked recipe is imported under, keyed by recipe key. A
  /// recipe missing from it is not imported.
  final Map<String, String> names;

  final MeasureSystem system;

  @override
  List<Object?> get props => [libraryId, set, names, system];
}

/// Narrows the visible recipes to those whose name contains [term].
final class RecipesSearchTermChanged extends RecipesEvent {
  const RecipesSearchTermChanged(this.term);

  final String term;

  @override
  List<Object?> get props => [term];
}

/// Adds [tag] to the tag filter, or removes it when it is already selected.
final class RecipesTagFilterToggled extends RecipesEvent {
  const RecipesTagFilterToggled(this.tag);

  final String tag;

  @override
  List<Object?> get props => [tag];
}
