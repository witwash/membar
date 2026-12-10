import 'package:flutter_test/flutter_test.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:recipes_repository/recipes_repository.dart';
import 'package:starter_recipes_repository/starter_recipes_repository.dart';

void main() {
  group('RecipesEvent', () {
    test('RecipesSubscriptionRequested supports value equality', () {
      // Deliberately not const: two const instances are canonicalized into
      // one, so equality would short-circuit on identity and never reach the
      // props this asserts.
      // ignore: prefer_const_constructors
      expect(RecipesSubscriptionRequested(), RecipesSubscriptionRequested());
    });

    test('RecipesRecipeSaved carries the recipe', () {
      final recipe = Recipe(id: 'r1', libraryId: 'l1', name: 'Negroni');
      final other = Recipe(id: 'r2', libraryId: 'l1', name: 'Daiquiri');

      expect(RecipesRecipeSaved(recipe), RecipesRecipeSaved(recipe));
      expect(RecipesRecipeSaved(recipe), isNot(RecipesRecipeSaved(other)));
    });

    test('RecipesRecipeSaved carries the image source path', () {
      final recipe = Recipe(id: 'r1', libraryId: 'l1', name: 'Negroni');

      expect(
        RecipesRecipeSaved(recipe, imageSourcePath: '/tmp/a.jpg'),
        RecipesRecipeSaved(recipe, imageSourcePath: '/tmp/a.jpg'),
      );
      expect(
        RecipesRecipeSaved(recipe, imageSourcePath: '/tmp/a.jpg'),
        isNot(RecipesRecipeSaved(recipe)),
      );
    });

    test('RecipesRecipeDeleted carries the id', () {
      expect(
        const RecipesRecipeDeleted('r1'),
        const RecipesRecipeDeleted('r1'),
      );
      expect(
        const RecipesRecipeDeleted('r1'),
        isNot(const RecipesRecipeDeleted('r2')),
      );
    });

    test('RecipesLibrarySelected carries the library id', () {
      expect(
        const RecipesLibrarySelected('l1'),
        const RecipesLibrarySelected('l1'),
      );
      expect(
        const RecipesLibrarySelected('l1'),
        isNot(const RecipesLibrarySelected('l2')),
      );
    });

    test('RecipesLibrarySaved carries the library, the ingredient library and '
        'the option renames', () {
      final tea = Library(id: 'l3', name: 'Tea', ingredientLibraryId: 'il3');
      final chai = Library(id: 'l4', name: 'Chai', ingredientLibraryId: 'il3');
      final teaShelf = IngredientLibrary(id: 'il3', name: 'Tea');
      const renames = {
        'f1': {'Coupe': 'Coupe glass'},
      };

      expect(
        RecipesLibrarySaved(
          tea,
          ingredientLibrary: teaShelf,
          optionRenames: renames,
        ),
        RecipesLibrarySaved(
          tea,
          ingredientLibrary: teaShelf,
          optionRenames: renames,
        ),
      );
      expect(RecipesLibrarySaved(tea), isNot(RecipesLibrarySaved(chai)));
      expect(
        RecipesLibrarySaved(tea),
        isNot(RecipesLibrarySaved(tea, ingredientLibrary: teaShelf)),
      );
      expect(
        RecipesLibrarySaved(tea),
        isNot(RecipesLibrarySaved(tea, optionRenames: renames)),
      );
    });

    test('RecipesLibraryDeleted carries the id and the successor', () {
      expect(
        const RecipesLibraryDeleted('l1', successorId: 'l2'),
        const RecipesLibraryDeleted('l1', successorId: 'l2'),
      );
      expect(
        const RecipesLibraryDeleted('l1', successorId: 'l2'),
        isNot(const RecipesLibraryDeleted('l3', successorId: 'l2')),
      );
      expect(
        const RecipesLibraryDeleted('l1', successorId: 'l2'),
        isNot(const RecipesLibraryDeleted('l1', successorId: 'l3')),
      );
    });

    test('RecipesFieldDeleted carries the library and the field', () {
      expect(
        const RecipesFieldDeleted(libraryId: 'l1', fieldId: 'f1'),
        const RecipesFieldDeleted(libraryId: 'l1', fieldId: 'f1'),
      );
      expect(
        const RecipesFieldDeleted(libraryId: 'l1', fieldId: 'f1'),
        isNot(const RecipesFieldDeleted(libraryId: 'l2', fieldId: 'f1')),
      );
      expect(
        const RecipesFieldDeleted(libraryId: 'l1', fieldId: 'f1'),
        isNot(const RecipesFieldDeleted(libraryId: 'l1', fieldId: 'f2')),
      );
    });

    test('RecipesFieldMoved carries the library, the field and the delta', () {
      const moved = RecipesFieldMoved(
        libraryId: 'l1',
        fieldId: 'f1',
        delta: -1,
      );

      expect(
        moved,
        const RecipesFieldMoved(libraryId: 'l1', fieldId: 'f1', delta: -1),
      );
      expect(
        moved,
        isNot(
          const RecipesFieldMoved(libraryId: 'l2', fieldId: 'f1', delta: -1),
        ),
      );
      expect(
        moved,
        isNot(
          const RecipesFieldMoved(libraryId: 'l1', fieldId: 'f2', delta: -1),
        ),
      );
      expect(
        moved,
        isNot(
          const RecipesFieldMoved(libraryId: 'l1', fieldId: 'f1', delta: 1),
        ),
      );
    });

    test('RecipesIngredientSaved carries the ingredient', () {
      final gin = CatalogIngredient(
        id: 'i1',
        name: 'Gin',
        ingredientLibraryId: 'il1',
      );
      final rum = CatalogIngredient(
        id: 'i2',
        name: 'Rum',
        ingredientLibraryId: 'il1',
      );

      expect(RecipesIngredientSaved(gin), RecipesIngredientSaved(gin));
      expect(RecipesIngredientSaved(gin), isNot(RecipesIngredientSaved(rum)));
    });

    test('RecipesIngredientDeleted carries the id', () {
      expect(
        const RecipesIngredientDeleted('i1'),
        const RecipesIngredientDeleted('i1'),
      );
      expect(
        const RecipesIngredientDeleted('i1'),
        isNot(const RecipesIngredientDeleted('i2')),
      );
    });

    test('RecipesStarterRecipesImported carries the library id, set, names '
        'and system', () {
      const set = StarterSet(ingredients: [], recipes: []);
      const otherSet = StarterSet(
        ingredients: [],
        recipes: [StarterRecipe(key: 'gimlet', name: 'Gimlet')],
      );
      RecipesStarterRecipesImported imported({
        String libraryId = 'l1',
        StarterSet set = set,
        Map<String, String> names = const {'gimlet': 'Gimlet'},
        MeasureSystem system = MeasureSystem.metric,
      }) => RecipesStarterRecipesImported(
        libraryId: libraryId,
        set: set,
        names: names,
        system: system,
      );

      expect(imported(), imported());
      expect(imported(), isNot(imported(libraryId: 'l2')));
      expect(imported(), isNot(imported(set: otherSet)));
      expect(imported(), isNot(imported(names: const {})));
      expect(imported(), isNot(imported(system: MeasureSystem.imperial)));
    });

    test('RecipesSearchTermChanged carries the term', () {
      expect(
        const RecipesSearchTermChanged('neg'),
        const RecipesSearchTermChanged('neg'),
      );
      expect(
        const RecipesSearchTermChanged('neg'),
        isNot(const RecipesSearchTermChanged('dai')),
      );
    });

    test('RecipesTagFilterToggled carries the tag', () {
      expect(
        const RecipesTagFilterToggled('Classic'),
        const RecipesTagFilterToggled('Classic'),
      );
      expect(
        const RecipesTagFilterToggled('Classic'),
        isNot(const RecipesTagFilterToggled('Bitter')),
      );
    });
  });
}
