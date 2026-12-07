import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/ui/ui.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// How the active library is faring in quizzes: the lifetime accuracy, how
/// many recipes were never quizzed, and the problematic recipes, most
/// troubled first.
///
/// It iterates the active library's recipes and looks their stats up, so
/// stats of other libraries and of deleted recipes never count.
class QuizStatsPage extends StatelessWidget {
  /// Creates a [QuizStatsPage].
  const QuizStatsPage({super.key});

  /// The route that pushes this page, re-providing [bloc] and [statsBloc].
  ///
  /// The pushed route sits above the providers `RecipesPage` created, so
  /// without re-providing them here the page would throw
  /// `ProviderNotFoundException`.
  static Route<void> route({
    required RecipesBloc bloc,
    required QuizStatsBloc statsBloc,
  }) {
    return MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'quiz-stats'),
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          BlocProvider.value(value: statsBloc),
        ],
        child: const QuizStatsPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.theme;
    final recipes = context.watch<RecipesBloc>().state.libraryRecipes;
    final statsState = context.watch<QuizStatsBloc>().state;
    final quizzed = [
      for (final recipe in recipes)
        if (statsState.statsFor(recipe.id) case final stats?)
          (recipe: recipe, stats: stats),
    ];
    final attempts = quizzed.fold(
      0,
      (sum, entry) => sum + entry.stats.attempts,
    );
    final misses = quizzed.fold(0, (sum, entry) => sum + entry.stats.misses);
    final problematic =
        quizzed.where((entry) => entry.stats.isProblematic).toList()
          ..sort((a, b) {
            final byTrouble = RecipeStats.compareByTrouble(a.stats, b.stats);
            // List.sort is not stable, so equally troubled recipes are put
            // in a fixed order rather than one that shifts between builds.
            return byTrouble != 0
                ? byTrouble
                : compareCaseInsensitive(a.recipe.name, b.recipe.name);
          });
    final mutedStyle = theme.typography.body.sm.copyWith(
      color: theme.colors.mutedForeground,
    );

    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.quizStatsTitle),
        prefixes: [
          FHeaderAction.back(onPress: () => Navigator.of(context).pop()),
        ],
      ),
      child: ListView(
        children: [
          Text(
            attempts == 0
                ? l10n.quizStatsNoAttempts
                // Floored to a whole percent: the format rounds, which
                // would show 100% beside recipes that need practice.
                : l10n.quizStatsAccuracy(
                    (attempts - misses) * 100 ~/ attempts / 100,
                  ),
            style: theme.typography.body.lg,
          ),
          // With no recipes the count's zero case would read as full
          // coverage, so the line is left out instead.
          if (recipes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.spacing100),
            Text(
              l10n.quizStatsNeverQuizzed(recipes.length - quizzed.length),
              style: mutedStyle,
            ),
          ],
          const SizedBox(height: AppSpacing.spacing300),
          RecipeSectionTitle(l10n.quizStatsProblematicTitle),
          const SizedBox(height: AppSpacing.spacing100),
          if (problematic.isEmpty)
            Text(l10n.quizStatsNoProblematic, style: mutedStyle)
          else
            FTileGroup(
              children: [
                for (final (:recipe, :stats) in problematic)
                  FTile(
                    title: Text(recipe.name),
                    details: Text(
                      l10n.recipeStatsRecentMisses(
                        stats.recentMisses,
                        stats.recent.length,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
