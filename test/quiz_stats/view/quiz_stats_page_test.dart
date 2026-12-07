import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';

import '../../helpers/helpers.dart';

class _MockRecipesBloc extends MockBloc<RecipesEvent, RecipesState>
    implements RecipesBloc {}

class _MockQuizStatsBloc extends MockBloc<QuizStatsEvent, QuizStatsState>
    implements QuizStatsBloc {}

void main() {
  group('QuizStatsPage', () {
    late RecipesBloc recipesBloc;
    late QuizStatsBloc quizStatsBloc;

    Recipe cocktail(String name) =>
        Recipe(id: name, libraryId: cocktailsLibrary.id, name: name);

    final negroni = cocktail('Negroni');
    final daiquiri = cocktail('Daiquiri');
    final martini = cocktail('Martini');
    final sazerac = cocktail('Sazerac');
    final gimlet = cocktail('Gimlet');
    final espresso = Recipe(
      id: 'Espresso',
      libraryId: coffeeLibrary.id,
      name: 'Espresso',
    );

    RecipeStats statsOf(String recipeId, List<bool> grades) {
      var stats = RecipeStats(recipeId: recipeId);
      for (final (day, remembered) in grades.indexed) {
        stats = stats.recorded(
          CardOutcome(
            recipeId: recipeId,
            remembered: remembered,
            answeredAt: DateTime(2026, 11, 1 + day),
          ),
        );
      }
      return stats;
    }

    setUp(() {
      recipesBloc = _MockRecipesBloc();
      quizStatsBloc = _MockQuizStatsBloc();
      whenListen(
        recipesBloc,
        const Stream<RecipesState>.empty(),
        initialState: RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary, coffeeLibrary],
          recipes: [negroni, daiquiri, martini, sazerac, gimlet, espresso],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
    });

    Future<void> pumpPage(
      WidgetTester tester,
      Map<String, RecipeStats> stats,
    ) {
      when(() => quizStatsBloc.state).thenReturn(QuizStatsState(stats: stats));
      return tester.pumpApp(
        const QuizStatsPage(),
        recipesBloc: recipesBloc,
        quizStatsBloc: quizStatsBloc,
      );
    }

    // A tile's first text is its title, and the tiles are found in the
    // order they are laid out.
    List<String> problematicNames(WidgetTester tester) => [
      for (final tile in find.byType(FTile).evaluate())
        tester
            .widget<Text>(
              find
                  .descendant(
                    of: find.byWidget(tile.widget),
                    matching: find.byType(Text),
                  )
                  .first,
            )
            .data!,
    ];

    testWidgets('shows its empty states when nothing was quizzed', (
      tester,
    ) async {
      await pumpPage(tester, const {});

      expect(find.text('Quiz stats'), findsOneWidget);
      expect(find.text('No quiz answers yet'), findsOneWidget);
      expect(find.text('5 recipes never quizzed'), findsOneWidget);
      expect(find.text('Needs practice'), findsOneWidget);
      expect(find.text('No recipe was missed recently.'), findsOneWidget);
      expect(find.byType(FTile), findsNothing);
    });

    testWidgets('leaves out the never-quizzed line for an empty library', (
      tester,
    ) async {
      whenListen(
        recipesBloc,
        const Stream<RecipesState>.empty(),
        initialState: RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary, coffeeLibrary],
          recipes: [espresso],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );

      await pumpPage(tester, const {});

      expect(find.text('No quiz answers yet'), findsOneWidget);
      expect(find.textContaining('quizzed'), findsNothing);
    });

    testWidgets('computes the lifetime accuracy across every recipe', (
      tester,
    ) async {
      await pumpPage(tester, {
        // Six answers, then a miss that slid out of the window still counts.
        negroni.id: statsOf(negroni.id, [false, true, true, true, true, true]),
        daiquiri.id: statsOf(daiquiri.id, [true, false]),
      });

      // 6 of 8 remembered.
      expect(find.text('75% remembered overall'), findsOneWidget);
      expect(find.text('3 recipes never quizzed'), findsOneWidget);
    });

    testWidgets('never rounds an accuracy with misses up to 100%', (
      tester,
    ) async {
      await pumpPage(tester, {
        negroni.id: RecipeStats(recipeId: negroni.id, attempts: 200, misses: 1),
      });

      expect(find.text('99% remembered overall'), findsOneWidget);
    });

    testWidgets('excludes other libraries and orphan records', (
      tester,
    ) async {
      await pumpPage(tester, {
        negroni.id: statsOf(negroni.id, [true]),
        espresso.id: statsOf(espresso.id, [false, false]),
        'deleted-recipe': statsOf('deleted-recipe', [false]),
      });

      expect(find.text('100% remembered overall'), findsOneWidget);
      expect(find.text('4 recipes never quizzed'), findsOneWidget);
      expect(find.text('No recipe was missed recently.'), findsOneWidget);
      expect(find.text('Espresso'), findsNothing);
    });

    testWidgets('ranks the problematic recipes, most troubled first', (
      tester,
    ) async {
      await pumpPage(tester, {
        // 3 of 5 missed.
        negroni.id: statsOf(negroni.id, [false, false, false, true, true]),
        // 1 of 1 missed: the highest rate.
        daiquiri.id: statsOf(daiquiri.id, [false]),
        // 1 of 2 and 2 of 4 tie on rate; more misses rank first.
        martini.id: statsOf(martini.id, [false, true]),
        sazerac.id: statsOf(sazerac.id, [false, false, true, true]),
        // Remembered every time: not problematic.
        gimlet.id: statsOf(gimlet.id, [true, true]),
      });

      expect(problematicNames(tester), [
        'Daiquiri',
        'Negroni',
        'Sazerac',
        'Martini',
      ]);
      expect(find.text('1 of last 1 missed'), findsOneWidget);
      expect(find.text('3 of last 5 missed'), findsOneWidget);
      expect(find.text('Every recipe has been quizzed'), findsOneWidget);
    });

    testWidgets('orders equally troubled recipes by name', (tester) async {
      await pumpPage(tester, {
        negroni.id: statsOf(negroni.id, [false]),
        daiquiri.id: statsOf(daiquiri.id, [false]),
      });

      expect(problematicNames(tester), ['Daiquiri', 'Negroni']);
    });

    testWidgets('pops from the back action', (tester) async {
      when(() => quizStatsBloc.state).thenReturn(const QuizStatsState());
      await tester.pumpApp(
        Builder(
          builder: (context) => FButton(
            onPress: () => Navigator.of(context).push(
              QuizStatsPage.route(bloc: recipesBloc, statsBloc: quizStatsBloc),
            ),
            child: const Text('Open'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byType(QuizStatsPage), findsOneWidget);

      await tester.tap(find.byType(FHeaderAction));
      await tester.pumpAndSettle();

      expect(find.byType(QuizStatsPage), findsNothing);
      expect(find.text('Open'), findsOneWidget);
    });
  });
}
