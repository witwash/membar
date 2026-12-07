/// A repository that records quiz answers and exposes each recipe's quiz
/// stats to the app.
library;

// The models travel with the repository, as `recipes_repository`'s do: for a
// local-first app with no wire schema to insulate against, a second set of
// domain models plus a transformation layer would be speculative.
// `QuizStatsApi` deliberately does not travel with them — being the only thing
// that can reach the data layer is the repository's whole job, and
// re-exporting its contract would hand that reach to every widget and bloc
// above it.
export 'package:quiz_stats_api/quiz_stats_api.dart'
    show CardOutcome, QuizStatsPersistenceException, RecentAnswer, RecipeStats;

export 'src/quiz_stats_repository.dart';
export 'src/recipe_stats_practice.dart';
