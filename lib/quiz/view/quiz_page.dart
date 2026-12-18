import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/quiz/quiz.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// A flash-card quiz over a snapshot of recipes.
class QuizPage extends StatelessWidget {
  /// Creates a [QuizPage] over the recipes carrying [recipeIds].
  const QuizPage({required this.recipeIds, super.key});

  /// The route that pushes a quiz over the recipes carrying [recipeIds], in
  /// that order.
  static Route<void> route({required List<String> recipeIds}) {
    return MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'quiz'),
      builder: (_) => QuizPage(recipeIds: recipeIds),
    );
  }

  /// The ids of the recipes in the deck, in the order they are dealt.
  ///
  /// An id that no longer resolves is left out; a deck left with none is
  /// treated as missing.
  final List<String> recipeIds;

  @override
  Widget build(BuildContext context) {
    return RecipesLookup<List<Recipe>>(
      resolve: (state) {
        final recipes = recipeIds.map(state.recipeById).nonNulls.toList();
        return recipes.isEmpty ? null : recipes;
      },
      builder: (context, recipes) => BlocProvider(
        // Answers are recorded through the repository `App` provides.
        create: (context) => QuizBloc(
          recipes: recipes,
          quizStatsRepository: context.read<QuizStatsRepository>(),
        ),
        child: const QuizView(),
      ),
    );
  }
}
