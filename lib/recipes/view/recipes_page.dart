import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';
import 'package:starter_recipes_repository/starter_recipes_repository.dart';

/// The app's home route: the recipe list of the active library.
///
/// It creates the one [RecipesBloc] that backs every recipe screen, and the
/// one [QuizStatsBloc] that backs every stats surface. The pushed routes sit
/// above these providers, so each of them re-provides the instances it needs
/// with `BlocProvider.value`.
class RecipesPage extends StatelessWidget {
  /// Creates a [RecipesPage].
  const RecipesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => RecipesBloc(
            recipesRepository: context.read<RecipesRepository>(),
            starterRecipesRepository: context.read<StarterRecipesRepository>(),
          )..add(const RecipesSubscriptionRequested()),
        ),
        BlocProvider(
          // Subscribed up front, so the first screen that reads the stats
          // has them already rather than flashing "Not quizzed yet".
          lazy: false,
          create: (context) => QuizStatsBloc(
            quizStatsRepository: context.read<QuizStatsRepository>(),
          )..add(const QuizStatsSubscriptionRequested()),
        ),
      ],
      child: const RecipesView(),
    );
  }
}
