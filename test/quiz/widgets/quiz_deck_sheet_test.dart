import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/quiz/quiz.dart';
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

class _MockQuizStatsRepository extends Mock implements QuizStatsRepository {}

void main() {
  group('QuizDeckSheet', () {
    late RecipesBloc recipesBloc;
    late QuizStatsBloc quizStatsBloc;

    // Twelve recipes in creation order; the even ones are tagged Gin.
    final recipes = [
      for (var i = 0; i < 12; i++)
        Recipe(
          id: 'r$i',
          libraryId: cocktailsLibrary.id,
          name: 'Recipe $i',
          tags: i.isEven ? const ['Gin'] : const ['Rum'],
        ),
    ];
    final espresso = Recipe(
      id: 'recipe-espresso',
      libraryId: coffeeLibrary.id,
      name: 'Espresso',
    );

    final stats = {
      'r0': statsOf('r0', [false]),
      'r1': statsOf('r1', [true]),
    };

    setUp(() {
      recipesBloc = _MockRecipesBloc();
      quizStatsBloc = _MockQuizStatsBloc();
      when(() => quizStatsBloc.state).thenReturn(QuizStatsState(stats: stats));
    });

    void mockRecipes(
      List<Recipe> recipes, {
      String searchTerm = '',
      Set<String> activeTags = const {},
    }) {
      whenListen(
        recipesBloc,
        const Stream<RecipesState>.empty(),
        initialState: RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary, coffeeLibrary],
          recipes: recipes,
          activeLibraryId: cocktailsLibrary.id,
          searchTerm: searchTerm,
          activeTags: activeTags,
        ),
      );
    }

    Future<void> openSheet(
      WidgetTester tester, {
      QuizStatsRepository? quizStatsRepository,
    }) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => FButton(
            onPress: () => showQuizDeckSheet(context, bloc: recipesBloc),
            child: const Text('Open'),
          ),
        ),
        quizStatsRepository: quizStatsRepository,
        quizStatsBloc: quizStatsBloc,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    final tagSelect = find.byWidgetPredicate(
      (widget) => widget is FSelect<String?>,
    );
    final startButton = find.widgetWithText(FButton, 'Start');

    Finder modeRow(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byType(FSelectTile<QuizDeckMode>),
    );

    String countIn(WidgetTester tester, String label) => tester
        .widget<Text>(
          find.descendant(
            of: modeRow(label),
            matching: find.textContaining('recipe'),
          ),
        )
        .data!;

    Future<void> pickTag(WidgetTester tester, String tag) async {
      await tester.tap(tagSelect);
      await tester.pumpAndSettle();
      await tester.tap(find.text(tag).last);
      await tester.pumpAndSettle();
    }

    Future<void> pickMode(WidgetTester tester, String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    testWidgets("counts each mode's deck in the active library", (
      tester,
    ) async {
      mockRecipes([...recipes, espresso]);
      await openSheet(tester);

      expect(find.text('Choose a deck'), findsOneWidget);
      expect(countIn(tester, 'All'), '12 recipes');
      expect(countIn(tester, 'Problematic'), '1 recipe');
      expect(countIn(tester, 'Newest'), '10 recipes');
      expect(countIn(tester, 'Never quizzed'), '10 recipes');
    });

    testWidgets("ignores the list's search and tag filters", (tester) async {
      // The list shows only Recipe 1, Recipe 10 and Recipe 11 here.
      mockRecipes(recipes, searchTerm: 'Recipe 1', activeTags: {'Rum'});
      await openSheet(
        tester,
        quizStatsRepository: _MockQuizStatsRepository(),
      );

      expect(countIn(tester, 'All'), '12 recipes');
      expect(find.text('Any tag'), findsOneWidget);

      await tester.tap(startButton);
      await tester.pumpAndSettle();

      expect(
        tester.element(find.byType(QuizView)).read<QuizBloc>().state.deck,
        unorderedEquals(recipes),
      );
    });

    testWidgets('updates the counts as the tag changes', (tester) async {
      mockRecipes(recipes);
      await openSheet(tester);

      await pickTag(tester, 'Gin');

      expect(countIn(tester, 'All'), '6 recipes');
      expect(countIn(tester, 'Problematic'), '1 recipe');
      expect(countIn(tester, 'Newest'), '6 recipes');
      expect(countIn(tester, 'Never quizzed'), '5 recipes');

      await pickTag(tester, 'Rum');

      expect(countIn(tester, 'Problematic'), 'No recipes');

      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pumpAndSettle();

      expect(countIn(tester, 'All'), '12 recipes');
    });

    testWidgets('offers a tag spelled like the hint as a plain tag', (
      tester,
    ) async {
      mockRecipes([
        ...recipes,
        Recipe(
          id: 'r-any',
          libraryId: cocktailsLibrary.id,
          name: 'Odd one',
          tags: const ['Any tag'],
        ),
      ]);
      await openSheet(tester);

      await pickTag(tester, 'Any tag');

      expect(countIn(tester, 'All'), '1 recipe');
    });

    testWidgets('opens on All with an enabled Start', (tester) async {
      mockRecipes(recipes);
      await openSheet(tester);

      expect(
        tester.widget<FSelectTile<QuizDeckMode>>(modeRow('All')).value,
        QuizDeckMode.all,
      );
      expect(tester.widget<FButton>(startButton).onPress, isNotNull);
    });

    testWidgets('disables Start when the chosen deck is empty', (
      tester,
    ) async {
      mockRecipes(recipes);
      await openSheet(tester);

      await pickTag(tester, 'Rum');
      await pickMode(tester, 'Problematic');

      expect(tester.widget<FButton>(startButton).onPress, isNull);
      expect(find.text('Start'), findsOneWidget);
    });

    testWidgets('hides the tag select when the library has no tags', (
      tester,
    ) async {
      mockRecipes([
        Recipe(id: 'r0', libraryId: cocktailsLibrary.id, name: 'Negroni'),
      ]);
      await openSheet(tester);

      expect(tagSelect, findsNothing);
    });

    testWidgets('names the count and the selection of each mode row', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      mockRecipes(recipes);
      await openSheet(tester);
      // The tile merges its title and details, so the count is read with
      // the mode's name.
      expect(
        tester.getSemantics(find.text('All')),
        isSemantics(label: 'All\n12 recipes', isSelected: true),
      );
      expect(
        tester.getSemantics(find.text('Problematic')),
        isSemantics(label: 'Problematic\n1 recipe', isSelected: false),
      );
      expect(
        tester.getSemantics(find.text('Newest')),
        isSemantics(label: 'Newest\n10 recipes'),
      );
      expect(
        tester.getSemantics(find.text('Never quizzed')),
        isSemantics(label: 'Never quizzed\n10 recipes'),
      );
      semantics.dispose();
    });

    // r0 was missed and r1 remembered, so each mode starts a different deck
    // from the same library.
    for (final (label, deck) in [
      ('All', recipes),
      ('Problematic', [recipes[0]]),
      ('Newest', recipes.sublist(2)),
      ('Never quizzed', recipes.sublist(2)),
    ]) {
      testWidgets('Start in $label quizzes its deck', (tester) async {
        mockRecipes(recipes);
        await openSheet(
          tester,
          quizStatsRepository: _MockQuizStatsRepository(),
        );

        await pickMode(tester, label);
        await tester.tap(startButton);
        await tester.pumpAndSettle();

        expect(
          tester.element(find.byType(QuizView)).read<QuizBloc>().state.deck,
          unorderedEquals(deck),
        );
      });
    }

    testWidgets('closes the sheet and quizzes the chosen deck, returning to '
        'the screen it was opened from', (tester) async {
      mockRecipes(recipes);
      await openSheet(
        tester,
        quizStatsRepository: _MockQuizStatsRepository(),
      );

      await pickTag(tester, 'Gin');
      await pickMode(tester, 'Never quizzed');
      await tester.tap(startButton);
      await tester.pumpAndSettle();

      final view = find.byType(QuizView);
      expect(view, findsOneWidget);
      expect(find.byType(QuizDeckSheet), findsNothing);
      expect(ModalRoute.of(tester.element(view))?.settings.name, 'quiz');
      expect(
        tester.element(view).read<QuizBloc>().state.deck,
        unorderedEquals([for (var i = 2; i < 12; i += 2) recipes[i]]),
      );
      expect(tester.element(view).read<RecipesBloc>(), same(recipesBloc));

      Navigator.of(tester.element(view)).pop();
      await tester.pumpAndSettle();

      expect(find.text('Open'), findsOneWidget);
      expect(find.byType(QuizDeckSheet), findsNothing);
    });

    testWidgets('closes the sheet and opens the stats screen, returning to '
        'the screen it was opened from', (tester) async {
      mockRecipes(recipes);
      await openSheet(tester);

      await tester.tap(find.text('View stats'));
      await tester.pumpAndSettle();

      final page = find.byType(QuizStatsPage);
      expect(page, findsOneWidget);
      expect(find.byType(QuizDeckSheet), findsNothing);
      expect(ModalRoute.of(tester.element(page))?.settings.name, 'quiz-stats');
      expect(tester.element(page).read<RecipesBloc>(), same(recipesBloc));
      expect(tester.element(page).read<QuizStatsBloc>(), same(quizStatsBloc));

      Navigator.of(tester.element(page)).pop();
      await tester.pumpAndSettle();

      expect(find.text('Open'), findsOneWidget);
      expect(find.byType(QuizDeckSheet), findsNothing);
    });
  });
}
