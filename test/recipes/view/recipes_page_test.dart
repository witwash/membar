import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';
import 'package:starter_recipes_repository/starter_recipes_repository.dart';

import '../../helpers/helpers.dart';

class _MockRecipesRepository extends Mock implements RecipesRepository {}

class _MockStarterRecipesRepository extends Mock
    implements StarterRecipesRepository {}

class _MockQuizStatsRepository extends Mock implements QuizStatsRepository {}

void main() {
  group('RecipesPage', () {
    late RecipesRepository recipesRepository;
    late QuizStatsRepository quizStatsRepository;
    final stats = {
      'recipe-negroni': RecipeStats(recipeId: 'recipe-negroni', attempts: 1),
    };

    setUp(() {
      recipesRepository = _MockRecipesRepository();
      quizStatsRepository = _MockQuizStatsRepository();
      when(quizStatsRepository.watch).thenAnswer((_) => Stream.value(stats));
      when(recipesRepository.watch).thenAnswer(
        (_) => Stream.value(
          RecipesSnapshot(
            libraries: [cocktailsLibrary],
            recipes: const [],
            ingredientLibraries: [cocktailsPantry],
            ingredients: const [],
            activeLibraryId: cocktailsLibrary.id,
          ),
        ),
      );
    });

    testWidgets('renders RecipesView', (tester) async {
      await tester.pumpApp(
        const RecipesPage(),
        recipesRepository: recipesRepository,
        starterRecipesRepository: _MockStarterRecipesRepository(),
        quizStatsRepository: quizStatsRepository,
      );

      expect(find.byType(RecipesView), findsOneWidget);
    });

    testWidgets('subscribes to the repository', (tester) async {
      await tester.pumpApp(
        const RecipesPage(),
        recipesRepository: recipesRepository,
        starterRecipesRepository: _MockStarterRecipesRepository(),
        quizStatsRepository: quizStatsRepository,
      );
      await tester.pump();

      verify(recipesRepository.watch).called(1);
      expect(find.text(cocktailsLibrary.name), findsOneWidget);
    });

    testWidgets('provides a stats bloc subscribed to the repository', (
      tester,
    ) async {
      await tester.pumpApp(
        const RecipesPage(),
        recipesRepository: recipesRepository,
        starterRecipesRepository: _MockStarterRecipesRepository(),
        quizStatsRepository: quizStatsRepository,
      );
      await tester.pump();

      final context = tester.element(find.byType(RecipesView));
      verify(quizStatsRepository.watch).called(1);
      expect(context.read<QuizStatsBloc>().state.stats, stats);
      expect(() => context.read<RecipesBloc>(), returnsNormally);
    });
  });
}
