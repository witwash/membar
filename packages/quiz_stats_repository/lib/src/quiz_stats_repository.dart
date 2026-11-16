import 'package:quiz_stats_api/quiz_stats_api.dart';

/// {@template quiz_stats_repository}
/// A repository that records quiz answers and exposes each recipe's quiz
/// stats to the app.
///
/// It owns no storage of its own: the [QuizStatsApi] handed to it decides
/// where the stats live.
/// {@endtemplate}
class QuizStatsRepository {
  /// {@macro quiz_stats_repository}
  const QuizStatsRepository({required this._quizStatsApi});

  final QuizStatsApi _quizStatsApi;

  /// Emits every recipe's [RecipeStats], keyed by recipe id, whenever one
  /// changes. The emitted map is unmodifiable.
  ///
  /// A recipe that was never quizzed has no entry. Entries are never removed,
  /// so one may outlive the recipe it describes.
  Stream<Map<String, RecipeStats>> watch() => _quizStatsApi.watch();

  /// Folds [outcome] into its recipe's [RecipeStats], creating the record
  /// when the recipe has none.
  ///
  /// Throws a [QuizStatsPersistenceException] when the write fails.
  Future<void> record(CardOutcome outcome) => _quizStatsApi.record(outcome);

  /// Releases the api this repository wraps. It cannot be used afterwards.
  Future<void> close() => _quizStatsApi.close();
}
