import 'package:quiz_stats_repository/quiz_stats_repository.dart';

/// The stats of [recipeId] after one answer per entry of [grades], oldest
/// first, remembered where the entry is true.
///
/// The answers fall a day apart from November 1, 2026, so the last of three
/// was given on November 3.
RecipeStats statsOf(String recipeId, List<bool> grades) {
  var stats = RecipeStats(recipeId: recipeId);
  for (final (day, remembered) in grades.indexed) {
    stats = stats.recorded(
      CardOutcome(
        recipeId: recipeId,
        remembered: remembered,
        answeredAt: DateTime(2026, 11, 1 + day),
      ),
    );
  }
  return stats;
}
