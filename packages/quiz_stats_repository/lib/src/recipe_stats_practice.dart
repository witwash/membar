import 'package:quiz_stats_api/quiz_stats_api.dart';

/// What the app makes of a recipe's [RecipeStats]: whether it needs practice.
///
/// The rule lives here rather than on the stored model, so changing what
/// "needs practice" means never touches the data layer.
extension RecipeStatsPractice on RecipeStats {
  /// Whether any of the [RecipeStats.recent] answers was a miss.
  bool get isProblematic => recentMisses > 0;
}

/// Orders the most troubled recipe first: by the share of
/// [RecipeStats.recent] answers that were misses, then by
/// [RecipeStats.recentMisses], both descending.
///
/// The rate leads so one miss in one answer outranks three in five; the count
/// breaks a tie in favour of the recipe with more evidence.
int compareByTrouble(RecipeStats a, RecipeStats b) {
  double missRate(RecipeStats stats) =>
      stats.recent.isEmpty ? 0 : stats.recentMisses / stats.recent.length;
  final byRate = missRate(b).compareTo(missRate(a));
  if (byRate != 0) return byRate;
  return b.recentMisses.compareTo(a.recentMisses);
}
