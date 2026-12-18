import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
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
  group('RecipeDetailsPage', () {
    late RecipesBloc recipesBloc;
    late QuizStatsBloc quizStatsBloc;

    final negroni = Recipe(
      id: 'recipe-negroni',
      libraryId: cocktailsLibrary.id,
      name: 'Negroni',
    );

    final loaded = RecipesState(
      status: RecipesStatus.success,
      libraries: [cocktailsLibrary],
      recipes: [negroni],
      activeLibraryId: cocktailsLibrary.id,
    );

    setUp(() {
      recipesBloc = _MockRecipesBloc();
      quizStatsBloc = _MockQuizStatsBloc();
      when(() => recipesBloc.state).thenReturn(loaded);
      when(() => quizStatsBloc.state).thenReturn(const QuizStatsState());
    });

    Future<void> openDetails(
      WidgetTester tester, {
      required String recipeId,
      bool settle = true,
    }) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => FButton(
            onPress: () =>
                Navigator.of(context)
                    .push(RecipeDetailsPage.route(recipeId: recipeId)),
            child: const Text('Open'),
          ),
        ),
        recipesBloc: recipesBloc,
        quizStatsBloc: quizStatsBloc,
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

    test('route is named recipe-details', () {
      expect(
        RecipeDetailsPage.route(recipeId: negroni.id).settings.name,
        'recipe-details',
      );
    });

    testWidgets('renders the recipe under its own library', (tester) async {
      await openDetails(tester, recipeId: negroni.id);

      final view = tester.widget<RecipeDetailsView>(
        find.byType(RecipeDetailsView),
      );
      expect(view.recipe, negroni);
      expect(view.library, cocktailsLibrary);
    });

    testWidgets('pops with a toast when the recipe is gone', (tester) async {
      await openDetails(tester, recipeId: 'recipe-gone');

      expect(find.byType(RecipeDetailsPage), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      expect(inToast('That item no longer exists.'), findsOneWidget);
    });

    testWidgets("pops with a toast when the recipe's library is gone", (
      tester,
    ) async {
      when(() => recipesBloc.state)
          .thenReturn(loaded.copyWith(libraries: [coffeeLibrary]));
      await openDetails(tester, recipeId: negroni.id);

      expect(find.byType(RecipeDetailsPage), findsNothing);
      expect(inToast('That item no longer exists.'), findsOneWidget);
    });

    testWidgets('waits for the recipes to load before resolving', (
      tester,
    ) async {
      when(() => recipesBloc.state).thenReturn(const RecipesState());
      await openDetails(tester, recipeId: negroni.id, settle: false);

      expect(find.byType(RecipeDetailsPage), findsOneWidget);
      expect(find.byType(FProgress), findsOneWidget);
      expect(find.byType(RecipeDetailsView), findsNothing);
      expect(inToast('That item no longer exists.'), findsNothing);
    });
  });
}
