import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/ui/ui.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';

/// The quiz stats of the recipe carrying [recipeId], as a section of the
/// recipe details screen.
///
/// It reads the [QuizStatsBloc] above it, so a quiz finished on another route
/// shows here as soon as the details screen is back on top.
class RecipeStatsSection extends StatelessWidget {
  /// Creates a [RecipeStatsSection] for the recipe carrying [recipeId].
  const RecipeStatsSection({required this.recipeId, super.key});

  /// The id of the recipe whose stats are shown.
  final String recipeId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.theme;
    final stats = context.select<QuizStatsBloc, RecipeStats?>(
      (bloc) => bloc.state.statsFor(recipeId),
    );

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.spacing300),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.spacing100,
        children: [
          SectionTitle(l10n.recipeStatsSectionTitle),
          if (stats == null)
            Text(
              l10n.recipeStatsNeverQuizzed,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            )
          else ...[
            Semantics(
              label: l10n.recipeStatsRecentSemantics(
                [
                  for (final answer in stats.recent)
                    if (answer.remembered)
                      l10n.recipeStatsAnswerRemembered
                    else
                      l10n.recipeStatsAnswerMissed,
                ].join(l10n.recipeStatsAnswerSeparator),
              ),
              child: Row(
                spacing: AppSpacing.spacing50,
                children: [
                  for (final answer in stats.recent)
                    if (answer.remembered)
                      const Icon(LuiIcons.check)
                    else
                      Icon(LuiIcons.x, color: theme.colors.destructive),
                ],
              ),
            ),
            Text(
              l10n.recipeStatsRecentMisses(
                stats.recentMisses,
                stats.recent.length,
              ),
            ),
            Text(l10n.recipeStatsLifetime(stats.attempts, stats.misses)),
            if (stats.lastQuizzedAt case final lastQuizzedAt?)
              Text(l10n.recipeStatsLastQuizzed(lastQuizzedAt.toLocal())),
          ],
        ],
      ),
    );
  }
}
