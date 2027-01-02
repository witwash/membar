import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/app/app.dart';
import 'package:membar/quiz/quiz.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recipes_repository/recipes_repository.dart';

import '../../helpers/helpers.dart';

class _MockRecipesBloc extends MockBloc<RecipesEvent, RecipesState>
    implements RecipesBloc;

class _MockQuizStatsBloc extends MockBloc<QuizStatsEvent, QuizStatsState>
    implements QuizStatsBloc;

void main() {
  group('QuizDeckSheet', () {
    late RecipesBloc recipesBloc;
    late QuizStatsBloc quizStatsBloc;
    late GoRouter goRouter;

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
      goRouter = MockGoRouter();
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

    Future<void> openSheet(WidgetTester tester) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => FButton(
            onPress: () => showQuizDeckSheet(context, bloc: recipesBloc),
            child: const Text('Open'),
          ),
        ),
        recipesBloc: recipesBloc,
        quizStatsBloc: quizStatsBloc,
        goRouter: goRouter,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    final tagSelect = find.byWidgetPredicate(
      (widget) => widget is FSelect<String?>,
    );
    final startButton = find.widgetWithText(FButton, 'Start');

    /// The ids of the deck the sheet sent the router to a quiz of.
    List<String> quizzedIds() {
      final location =
          verify(() => goRouter.go(captureAny())).captured.single as String;
      expect(Uri.parse(location).path, const QuizRoute().location);
      return Uri.parse(location).queryParametersAll['ids'] ?? const [];
    }

    List<String> idsOf(List<Recipe> recipes) => [
      for (final recipe in recipes) recipe.id,
    ];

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

    testWidgets('marks its title as a heading', (tester) async {
      mockRecipes(recipes);
      await openSheet(tester);

      expect(
        tester.getSemantics(find.text(tester.l10n.quizDeckTitle)),
        isSemantics(isHeader: true),
      );
    });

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
      await openSheet(tester);

      expect(countIn(tester, 'All'), '12 recipes');
      expect(find.text('Any tag'), findsOneWidget);

      await tester.tap(startButton);
      await tester.pumpAndSettle();

      expect(quizzedIds(), unorderedEquals(idsOf(recipes)));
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

    testWidgets('disables Start when the chosen deck is empty', (tester) async {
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
        await openSheet(tester);

        await pickMode(tester, label);
        await tester.tap(startButton);
        await tester.pumpAndSettle();

        expect(quizzedIds(), unorderedEquals(idsOf(deck)));
      });
    }

    testWidgets('closes the sheet and goes to a quiz of the chosen deck', (
      tester,
    ) async {
      mockRecipes(recipes);
      await openSheet(tester);

      await pickTag(tester, 'Gin');
      await pickMode(tester, 'Never quizzed');
      await tester.tap(startButton);
      await tester.pumpAndSettle();

      expect(find.byType(QuizDeckSheet), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      expect(
        quizzedIds(),
        unorderedEquals([for (var i = 2; i < 12; i += 2) 'r$i']),
      );
    });

    testWidgets('closes the sheet and goes to the stats screen', (
      tester,
    ) async {
      mockRecipes(recipes);
      await openSheet(tester);

      await tester.tap(find.text('View stats'));
      await tester.pumpAndSettle();

      expect(find.byType(QuizDeckSheet), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      verify(() => goRouter.go(const QuizStatsRoute().location)).called(1);
    });
  });
}
