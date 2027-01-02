import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.luiTheme;
    final recipes = context.watch<RecipesBloc>().state.libraryRecipes;
    final summary = QuizStatsSummary.of(
      libraryRecipes: recipes,
      stats: context.watch<QuizStatsBloc>().state.stats,
    );
    final mutedStyle = theme.typography.body.copyWith(
      color: theme.colors.textMuted,
    );

    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.quizStatsTitle),
        prefixes: [
          LuiIconButton(
            icon: LuiIcons.arrowLeft,
            semanticLabel: l10n.backLabel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      child: ListView(
        children: [
          Text(
            switch (summary.accuracy) {
              final accuracy? => l10n.quizStatsAccuracy(accuracy),
              null => l10n.quizStatsNoAttempts,
            },
            style: theme.typography.headline.copyWith(color: theme.colors.text),
          ),
          // With no recipes the count's zero case would read as full
          // coverage, so the line is left out instead.
          if (recipes.isNotEmpty) ...[
            const SizedBox(height: LuiSpacing.spacing100),
            Text(
              l10n.quizStatsNeverQuizzed(summary.neverQuizzed),
              style: mutedStyle,
            ),
          ],
          const SizedBox(height: LuiSpacing.spacing300),
          SectionTitle(l10n.quizStatsProblematicTitle),
          const SizedBox(height: LuiSpacing.spacing100),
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
