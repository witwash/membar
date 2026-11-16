import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// Which recipes of the library a quiz is drawn from.
enum QuizDeckMode {
  /// Every recipe.
  all,

  /// The recipes whose recent answers include a miss.
  problematic,

  /// The [kNewestDeckSize] most recently created recipes.
  newest,

  /// The recipes that have never been graded.
  neverQuizzed,
}

/// How many recipes [QuizDeckMode.newest] keeps.
const kNewestDeckSize = 10;

/// The recipes of [libraryRecipes] a quiz in [mode] covers, narrowed first to
/// those carrying [tag] when one is given.
///
/// [libraryRecipes] must be in creation order, which is what Newest reads.
/// The tag narrows before the mode applies, so Newest with a tag is the
/// newest recipes carrying it, not the tagged ones among the newest. Tags
/// match without regard to case, as the list's tag filter matches them.
///
/// [stats] is looked up per recipe, so records describing recipes outside
/// [libraryRecipes] are ignored. The result keeps creation order; the quiz
/// shuffles it.
List<Recipe> quizDeck({
  required List<Recipe> libraryRecipes,
  required Map<String, RecipeStats> stats,
  required QuizDeckMode mode,
  String? tag,
}) {
  final folded = tag?.toLowerCase();
  final tagged = folded == null
      ? libraryRecipes
      : libraryRecipes
            .where(
              (recipe) => recipe.tags.any((t) => t.toLowerCase() == folded),
            )
            .toList();

  return switch (mode) {
    QuizDeckMode.all => tagged,
    QuizDeckMode.problematic =>
      tagged
          .where((recipe) => stats[recipe.id]?.isProblematic ?? false)
          .toList(),
    QuizDeckMode.newest =>
      tagged.length > kNewestDeckSize
          ? tagged.sublist(tagged.length - kNewestDeckSize)
          : tagged,
    QuizDeckMode.neverQuizzed =>
      tagged.where((recipe) => !stats.containsKey(recipe.id)).toList(),
  };
}
