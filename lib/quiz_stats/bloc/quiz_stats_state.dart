part of 'quiz_stats_bloc.dart';

final class QuizStatsState extends Equatable {
  const QuizStatsState({this.stats = const {}});

  /// Every recipe's stats, keyed by recipe id.
  ///
  /// Empty until the first snapshot arrives, which reads the same as no
  /// recipe having been quizzed. Entries may describe deleted recipes, so a
  /// screen looks its recipes up here rather than iterating this map.
  final Map<String, RecipeStats> stats;

  /// The stats of the recipe carrying [recipeId], or null when it has never
  /// been quizzed.
  RecipeStats? statsFor(String recipeId) => stats[recipeId];

  @override
  List<Object?> get props => [stats];
}
