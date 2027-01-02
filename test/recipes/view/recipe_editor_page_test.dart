import 'package:bloc_test/bloc_test.dart';
import 'package:cover_photo_picker/cover_photo_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recipes_repository/recipes_repository.dart';

import '../../helpers/helpers.dart';

class _MockRecipesBloc extends MockBloc<RecipesEvent, RecipesState>
    implements RecipesBloc;

class _MockCoverPhotoPicker extends Mock implements CoverPhotoPicker;

void main() {
  group('RecipeEditorPage', () {
    late RecipesBloc recipesBloc;

    final negroni = Recipe(
      id: 'recipe-negroni',
      libraryId: cocktailsLibrary.id,
      name: 'Negroni',
      imageFileName: 'negroni.jpg',
    );

    final loaded = RecipesState(
      status: RecipesStatus.success,
      libraries: [cocktailsLibrary],
      recipes: [negroni],
      ingredientLibraries: [cocktailsPantry],
      activeLibraryId: cocktailsLibrary.id,
    );

    setUp(() {
      recipesBloc = _MockRecipesBloc();
      when(() => recipesBloc.state).thenReturn(loaded);
    });

    Future<void> openEditor(
      WidgetTester tester,
      RecipeEditorPage page, {
      bool settle = true,
    }) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => LuiButton(
            label: 'Open',
            onPressed: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => page)),
          ),
        ),
        recipesBloc: recipesBloc,
        coverPhotoPicker: _MockCoverPhotoPicker(),
      );
      await tester.tap(find.text('Open'));
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        // The progress bar never settles; this lets the push transition end.
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }
    }

    testWidgets('opens on a new recipe in the library', (tester) async {
      await openEditor(
        tester,
        RecipeEditorPage.add(libraryId: cocktailsLibrary.id),
      );

      final view = tester.widget<RecipeEditorView>(
        find.byType(RecipeEditorView),
      );
      expect(view.library, cocktailsLibrary);
      expect(view.recipe, isNull);
    });

    testWidgets("opens on the recipe in its library, keeping its photo's "
        'file', (tester) async {
      await openEditor(tester, RecipeEditorPage.edit(recipeId: negroni.id));

      final view = tester.widget<RecipeEditorView>(
        find.byType(RecipeEditorView),
      );
      expect(view.library, cocktailsLibrary);
      expect(view.recipe, negroni);
      final context = tester.element(find.byType(RecipeEditorView));
      expect(
        context.read<RecipeCoverCubit>().state.keptFileName,
        'negroni.jpg',
      );
    });

    testWidgets('pops with a toast when the library is gone', (tester) async {
      await openEditor(
        tester,
        const RecipeEditorPage.add(libraryId: 'library-gone'),
      );

      expect(find.byType(RecipeEditorPage), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      expect(inToast('That item no longer exists.'), findsOneWidget);
    });

    testWidgets('pops with a toast when the recipe is gone', (tester) async {
      await openEditor(
        tester,
        const RecipeEditorPage.edit(recipeId: 'recipe-gone'),
      );

      expect(find.byType(RecipeEditorPage), findsNothing);
      expect(inToast('That item no longer exists.'), findsOneWidget);
    });

    testWidgets("pops with a toast when the recipe's library is gone", (
      tester,
    ) async {
      when(() => recipesBloc.state)
          .thenReturn(loaded.copyWith(libraries: [coffeeLibrary]));
      await openEditor(tester, RecipeEditorPage.edit(recipeId: negroni.id));

      expect(find.byType(RecipeEditorPage), findsNothing);
      expect(inToast('That item no longer exists.'), findsOneWidget);
    });

    testWidgets('waits for the recipes to load before resolving', (
      tester,
    ) async {
      when(() => recipesBloc.state).thenReturn(const RecipesState());
      await openEditor(
        tester,
        RecipeEditorPage.add(libraryId: cocktailsLibrary.id),
        settle: false,
      );

      expect(find.byType(RecipeEditorPage), findsOneWidget);
      expect(find.byType(FProgress), findsOneWidget);
      expect(find.byType(RecipeEditorView), findsNothing);
      expect(inToast('That item no longer exists.'), findsNothing);
    });
  });
}
