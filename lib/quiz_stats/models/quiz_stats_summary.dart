import 'package:equatable/equatable.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// A recipe of the library paired with its stats.
typedef RecipeWithStats = ({Recipe recipe, RecipeStats stats});

/// {@template quiz_stats_summary}
/// How a library is faring in quizzes: its lifetime totals, how many of its
/// recipes were never quizzed, and its problematic recipes, most troubled
/// first.
/// {@endtemplate}
class QuizStatsSummary extends Equatable {
  /// {@macro quiz_stats_summary}
  const QuizStatsSummary({
    required this.attempts,
    required this.misses,
    required this.neverQuizzed,
    required this.problematic,
  });

  /// Summarizes [libraryRecipes] from [stats].
  ///
  /// It iterates [libraryRecipes] and looks their stats up, so records of
  /// other libraries and of deleted recipes never count.
  factory QuizStatsSummary.of({
    required List<Recipe> libraryRecipes,
    required Map<String, RecipeStats> stats,
  }) {
    final quizzed = [
      for (final recipe in libraryRecipes)
        if (stats[recipe.id] case final recipeStats?)
          (recipe: recipe, stats: recipeStats),
    ];
    return QuizStatsSummary(
      attempts: quizzed.fold(0, (sum, entry) => sum + entry.stats.attempts),
      misses: quizzed.fold(0, (sum, entry) => sum + entry.stats.misses),
      neverQuizzed: libraryRecipes.length - quizzed.length,
      problematic: quizzed.where((entry) => entry.stats.isProblematic).toList()
        ..sort((a, b) {
          final byTrouble = compareByTrouble(a.stats, b.stats);
          // List.sort is not stable, so equally troubled recipes are put in a
          // fixed order rather than one that shifts between builds.
          return byTrouble != 0
              ? byTrouble
              : compareCaseInsensitive(a.recipe.name, b.recipe.name);
        }),
    );
  }

  /// How many answers were ever recorded across the library.
  final int attempts;

  /// How many of [attempts] were misses.
  final int misses;

  /// How many recipes of the library have no answer.
  final int neverQuizzed;

  /// The recipes with a recent miss, most troubled first.
  final List<RecipeWithStats> problematic;

  /// The share of [attempts] remembered, or null with none.
  ///
  /// Floored to a whole percent: a rounding format would show 100% beside
  /// recipes that need practice.
  double? get accuracy =>
      attempts == 0 ? null : (attempts - misses) * 100 ~/ attempts / 100;

  @override
  List<Object?> get props => [attempts, misses, neverQuizzed, problematic];
}
