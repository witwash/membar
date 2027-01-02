import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/app/app.dart';
import 'package:membar/quiz/quiz.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';

import '../../helpers/helpers.dart';

class _MockRecipesBloc extends MockBloc<RecipesEvent, RecipesState>
    implements RecipesBloc;

class _MockQuizStatsBloc extends MockBloc<QuizStatsEvent, QuizStatsState>
    implements QuizStatsBloc;

void main() {
  group('RecipesView', () {
    late RecipesBloc recipesBloc;
    late QuizStatsBloc quizStatsBloc;
    late GoRouter goRouter;

    final negroni = Recipe(
      id: 'recipe-negroni',
      libraryId: cocktailsLibrary.id,
      name: 'Negroni',
      tags: const ['Bitter', 'Stirred'],
    );
    final daiquiri = Recipe(
      id: 'recipe-daiquiri',
      libraryId: cocktailsLibrary.id,
      name: 'Daiquiri',
    );

    setUp(() {
      recipesBloc = _MockRecipesBloc();
      quizStatsBloc = _MockQuizStatsBloc();
      when(() => quizStatsBloc.state).thenReturn(const QuizStatsState());
      goRouter = MockGoRouter();
      when(() => goRouter.push<void>(any())).thenAnswer((_) async {});
    });

    void mockState(RecipesState state) {
      whenListen(
        recipesBloc,
        const Stream<RecipesState>.empty(),
        initialState: state,
      );
    }

    Future<void> pumpView(WidgetTester tester) => tester.pumpApp(
      const RecipesView(),
      recipesBloc: recipesBloc,
      quizStatsBloc: quizStatsBloc,
      goRouter: goRouter,
    );

    testWidgets('renders a progress indicator before the first snapshot', (
      tester,
    ) async {
      mockState(const RecipesState());
      await pumpView(tester);

      expect(tester.findLoading(), findsOneWidget);
      expect(find.text('Recipes'), findsOneWidget);
    });

    testWidgets('renders a progress indicator when no library is active', (
      tester,
    ) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          activeLibraryId: 'library-that-does-not-exist',
        ),
      );
      await pumpView(tester);

      expect(tester.findLoading(), findsOneWidget);
    });

    testWidgets('renders a failure message when the subscription fails', (
      tester,
    ) async {
      mockState(const RecipesState(status: RecipesStatus.failure));
      await pumpView(tester);

      expect(find.text('Your recipes could not be loaded.'), findsOneWidget);
    });

    testWidgets('renders the library switcher for the active library', (
      tester,
    ) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary, coffeeLibrary],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await pumpView(tester);

      expect(find.byType(LibrarySwitcher), findsOneWidget);
      expect(find.text('Cocktails'), findsOneWidget);
    });

    testWidgets('renders one tile per visible recipe, alphabetically', (
      tester,
    ) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          recipes: [negroni, daiquiri],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await pumpView(tester);

      final tiles = tester.widgetList<RecipeTile>(find.byType(RecipeTile));
      expect(
        tiles.map((tile) => tile.recipe.name),
        orderedEquals(['Daiquiri', 'Negroni']),
      );
    });

    testWidgets("passes each recipe's photo path to its tile", (tester) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          recipes: [negroni.withImageFileName('negroni.jpg'), daiquiri],
          activeLibraryId: cocktailsLibrary.id,
          imageDirectory: '/support/images',
        ),
      );
      await pumpView(tester);

      final paths = tester
          .widgetList<RecipeImage>(find.byType(RecipeImage))
          .map((image) => image.path);
      expect(paths, orderedEquals([null, '/support/images/negroni.jpg']));
    });

    testWidgets('flags only the problematic recipes', (tester) async {
      when(() => quizStatsBloc.state).thenReturn(
        QuizStatsState(
          stats: {
            negroni.id: RecipeStats(recipeId: negroni.id).recorded(
              CardOutcome(
                recipeId: negroni.id,
                remembered: false,
                answeredAt: DateTime(2026, 11, 16),
              ),
            ),
          },
        ),
      );
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          recipes: [negroni, daiquiri],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await pumpView(tester);

      final problematic = {
        for (final tile in tester.widgetList<RecipeTile>(
          find.byType(RecipeTile),
        ))
          tile.recipe.name: tile.problematic,
      };
      expect(problematic, {'Daiquiri': false, 'Negroni': true});
      expect(find.text('Needs practice'), findsOneWidget);
    });

    testWidgets('names the active library in the empty state', (tester) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await pumpView(tester);

      expect(find.text('No recipes in Cocktails yet'), findsOneWidget);
      expect(find.byType(RecipeTile), findsNothing);
    });

    testWidgets('distinguishes no search results from an empty library', (
      tester,
    ) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          recipes: [negroni],
          activeLibraryId: cocktailsLibrary.id,
          searchTerm: 'martini',
        ),
      );
      await pumpView(tester);

      expect(find.text('No matching recipes'), findsOneWidget);
      expect(find.text('No recipes in Cocktails yet'), findsNothing);
    });

    testWidgets('hides the tag filter when the library has no tags', (
      tester,
    ) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          recipes: [daiquiri],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await pumpView(tester);

      expect(find.text('Filter by tag'), findsNothing);
    });

    testWidgets("offers the active library's tags and toggles one", (
      tester,
    ) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          recipes: [negroni],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await pumpView(tester);

      expect(find.text('Filter by tag'), findsOneWidget);
      expect(find.text('Bitter'), findsOneWidget);

      await tester.tap(find.text('Stirred'));
      await tester.pumpAndSettle();

      verify(() => recipesBloc.add(const RecipesTagFilterToggled('Stirred')))
          .called(1);
    });

    testWidgets(
      'reads each tag as a 48dp button that says whether it filters',
      (tester) async {
        mockState(
          RecipesState(
            status: RecipesStatus.success,
            libraries: [cocktailsLibrary],
            recipes: [negroni],
            activeLibraryId: cocktailsLibrary.id,
            activeTags: const {'Stirred'},
          ),
        );
        await pumpView(tester);

        for (final (tag, active) in [('Bitter', false), ('Stirred', true)]) {
          final node = tester.getSemantics(findButton(tag));
          expect(node, isSemantics(isSelected: active), reason: tag);
          expect(node.rect.height, greaterThanOrEqualTo(48), reason: tag);
          expect(node.rect.width, greaterThanOrEqualTo(48), reason: tag);
        }
      },
      tags: TestTag.a11y,
    );

    testWidgets('outlines the tags that filter the list', (tester) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          recipes: [negroni],
          activeLibraryId: cocktailsLibrary.id,
          activeTags: const {'Stirred'},
        ),
      );
      await pumpView(tester);

      LuiTagVariant variant(String tag) =>
          tester.widget<LuiTag>(find.widgetWithText(LuiTag, tag)).variant;
      expect(variant('Stirred'), equals(LuiTagVariant.outline));
      expect(variant('Bitter'), equals(LuiTagVariant.neutral));
    });

    testWidgets('dispatches the search term as it is typed', (tester) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          recipes: [negroni],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await pumpView(tester);

      await tester.enterText(find.byType(FTextField), 'neg');

      verify(() => recipesBloc.add(const RecipesSearchTermChanged('neg')))
          .called(1);
    });

    testWidgets('reports a library switch that did not take effect', (
      tester,
    ) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          mutation: RecipesMutation.librarySelected,
          mutationStatus: RecipesMutationStatus.failure,
          libraries: [cocktailsLibrary, coffeeLibrary],
          recipes: [negroni],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await pumpView(tester);

      expect(find.text('That library could not be opened.'), findsOneWidget);
      expect(find.text('Cocktails'), findsOneWidget);
    });

    testWidgets('reports nothing when another mutation failed', (tester) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          mutation: RecipesMutation.recipeSaved,
          mutationStatus: RecipesMutationStatus.failure,
          libraries: [cocktailsLibrary],
          recipes: [negroni],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await pumpView(tester);

      expect(find.text('That library could not be opened.'), findsNothing);
    });

    testWidgets('opens the editor from the header action', (tester) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          recipes: [negroni],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await pumpView(tester);

      await tester.tap(find.bySemanticsLabel('Add recipe'));
      await tester.pumpAndSettle();

      verify(
        () => goRouter.go(
          RecipeNewRoute(libraryId: cocktailsLibrary.id).location,
        ),
      ).called(1);
    });

    testWidgets('opens the ingredients screen from the header action', (
      tester,
    ) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await pumpView(tester);

      await tester.tap(find.bySemanticsLabel('Manage ingredients'));
      await tester.pumpAndSettle();

      verify(() => goRouter.go(const IngredientsRoute().location)).called(1);
    });

    testWidgets('offers an Add button on an empty library', (tester) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await pumpView(tester);

      await tester.tap(find.text('Add recipe'));
      await tester.pumpAndSettle();

      verify(
        () => goRouter.go(
          RecipeNewRoute(libraryId: cocktailsLibrary.id).location,
        ),
      ).called(1);
    });

    testWidgets('offers no Add button when a filter emptied the list', (
      tester,
    ) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          recipes: [negroni],
          activeLibraryId: cocktailsLibrary.id,
          searchTerm: 'martini',
        ),
      );
      await pumpView(tester);

      expect(find.text('Add recipe'), findsNothing);
    });

    testWidgets('shows a newly saved recipe without a restart', (tester) async {
      final states = StreamController<RecipesState>.broadcast();
      addTearDown(states.close);
      whenListen(
        recipesBloc,
        states.stream,
        initialState: RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await pumpView(tester);
      expect(find.byType(RecipeTile), findsNothing);

      states.add(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          recipes: [negroni],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Negroni'), findsOneWidget);
    });

    testWidgets('opens the details screen for a tapped recipe', (tester) async {
      mockState(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          recipes: [negroni],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      await pumpView(tester);

      await tester.tap(find.text('Negroni'));
      await tester.pumpAndSettle();

      verify(
        () => goRouter.go(RecipeDetailsRoute(recipeId: negroni.id).location),
      ).called(1);
    });

    group('quiz', () {
      final quizButton = findButton('Quiz');

      testWidgets('offers no Quiz button on an empty library', (tester) async {
        mockState(
          RecipesState(
            status: RecipesStatus.success,
            libraries: [cocktailsLibrary],
            activeLibraryId: cocktailsLibrary.id,
          ),
        );
        await pumpView(tester);

        expect(quizButton, findsNothing);
      });

      testWidgets('puts something opaque behind the floating Quiz button', (
        tester,
      ) async {
        mockState(
          RecipesState(
            status: RecipesStatus.success,
            libraries: [cocktailsLibrary],
            recipes: [negroni],
            activeLibraryId: cocktailsLibrary.id,
          ),
        );
        await pumpView(tester);

        final backing = tester.widget<DecoratedBox>(
          find
              .ancestor(
                of: find.widgetWithText(LuiButton, 'Quiz'),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        expect((backing.decoration as BoxDecoration).color?.a, equals(1));
      });

      testWidgets('offers the Quiz button once the library has recipes', (
        tester,
      ) async {
        mockState(
          RecipesState(
            status: RecipesStatus.success,
            libraries: [cocktailsLibrary],
            recipes: [negroni],
            activeLibraryId: cocktailsLibrary.id,
          ),
        );
        await pumpView(tester);

        expect(quizButton, findsOneWidget);
      });

      testWidgets('keeps the Quiz button when a search hides every recipe', (
        tester,
      ) async {
        mockState(
          RecipesState(
            status: RecipesStatus.success,
            libraries: [cocktailsLibrary],
            recipes: [negroni],
            activeLibraryId: cocktailsLibrary.id,
            searchTerm: 'martini',
          ),
        );
        await pumpView(tester);

        expect(find.text('No matching recipes'), findsOneWidget);
        expect(quizButton, findsOneWidget);
      });

      testWidgets('opens the deck sheet with both blocs', (tester) async {
        mockState(
          RecipesState(
            status: RecipesStatus.success,
            libraries: [cocktailsLibrary],
            recipes: [negroni, daiquiri],
            activeLibraryId: cocktailsLibrary.id,
          ),
        );
        await pumpView(tester);

        await tester.tap(quizButton);
        await tester.pumpAndSettle();

        final sheet = find.byType(QuizDeckSheet);
        expect(sheet, findsOneWidget);
        expect(tester.element(sheet).read<RecipesBloc>(), same(recipesBloc));
        expect(
          tester.element(sheet).read<QuizStatsBloc>(),
          same(quizStatsBloc),
        );
      });
    });

    group('starter catalog', () {
      final blankLibrary = Library(
        id: 'library-blank',
        name: 'Blank',
        ingredientLibraryId: cocktailsPantry.id,
      );

      // Pushed rather than gone to, so back returns to this list.
      void expectCatalogPushed(Library library) => verify(
        () => goRouter.push<void>(
          StarterCatalogRoute(libraryId: library.id).location,
        ),
      ).called(1);

      testWidgets('opens the catalog from the header action', (tester) async {
        mockState(
          RecipesState(
            status: RecipesStatus.success,
            libraries: [cocktailsLibrary],
            recipes: [negroni],
            activeLibraryId: cocktailsLibrary.id,
          ),
        );
        await pumpView(tester);

        await tester.tap(find.bySemanticsLabel('Browse starter recipes'));
        await tester.pumpAndSettle();

        expectCatalogPushed(cocktailsLibrary);
      });

      testWidgets('opens the catalog from the empty state', (tester) async {
        mockState(
          RecipesState(
            status: RecipesStatus.success,
            libraries: [cocktailsLibrary],
            activeLibraryId: cocktailsLibrary.id,
          ),
        );
        await pumpView(tester);

        await tester.tap(find.text('Browse starter recipes'));
        await tester.pumpAndSettle();

        expectCatalogPushed(cocktailsLibrary);
      });

      testWidgets('opens the Coffee catalog from a Coffee library', (
        tester,
      ) async {
        mockState(
          RecipesState(
            status: RecipesStatus.success,
            libraries: [coffeeLibrary],
            recipes: [
              Recipe(
                id: 'recipe-v60',
                libraryId: coffeeLibrary.id,
                name: 'V60',
              ),
            ],
            activeLibraryId: coffeeLibrary.id,
          ),
        );
        await pumpView(tester);

        await tester.tap(find.bySemanticsLabel('Browse starter recipes'));
        await tester.pumpAndSettle();

        expectCatalogPushed(coffeeLibrary);
      });

      testWidgets('offers no empty-state button once the library has recipes', (
        tester,
      ) async {
        mockState(
          RecipesState(
            status: RecipesStatus.success,
            libraries: [cocktailsLibrary],
            recipes: [negroni],
            activeLibraryId: cocktailsLibrary.id,
            searchTerm: 'martini',
          ),
        );
        await pumpView(tester);

        expect(find.text('Browse starter recipes'), findsNothing);
      });

      testWidgets('offers no catalog in a library without a template', (
        tester,
      ) async {
        mockState(
          RecipesState(
            status: RecipesStatus.success,
            libraries: [blankLibrary],
            activeLibraryId: blankLibrary.id,
          ),
        );
        await pumpView(tester);

        expect(find.bySemanticsLabel('Browse starter recipes'), findsNothing);
        expect(find.text('Browse starter recipes'), findsNothing);
        expect(find.widgetWithText(LuiButton, 'Add recipe'), findsOneWidget);
      });
    });
  });
}
