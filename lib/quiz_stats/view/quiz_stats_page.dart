import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/ui/ui.dart';

/// How the active library is faring in quizzes: the lifetime accuracy, how
/// many recipes were never quizzed, and the problematic recipes, most
/// troubled first.
///
/// The figures come from [QuizStatsSummary]; this page only renders them.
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
    final summary = QuizStatsSummary.of(
      libraryRecipes: recipes,
      stats: context.watch<QuizStatsBloc>().state.stats,
    );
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
            switch (summary.accuracy) {
              final accuracy? => l10n.quizStatsAccuracy(accuracy),
              null => l10n.quizStatsNoAttempts,
            },
            style: theme.typography.body.lg,
          ),
          // With no recipes the count's zero case would read as full
          // coverage, so the line is left out instead.
          if (recipes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.spacing100),
            Text(
              l10n.quizStatsNeverQuizzed(summary.neverQuizzed),
              style: mutedStyle,
            ),
          ],
          const SizedBox(height: AppSpacing.spacing300),
          RecipeSectionTitle(l10n.quizStatsProblematicTitle),
          const SizedBox(height: AppSpacing.spacing100),
          if (summary.problematic.isEmpty)
            Text(l10n.quizStatsNoProblematic, style: mutedStyle)
          else
            FTileGroup(
              children: [
                for (final (:recipe, :stats) in summary.problematic)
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
