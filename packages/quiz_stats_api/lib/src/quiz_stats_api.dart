import 'package:quiz_stats_api/quiz_stats_api.dart';

/// {@template quiz_stats_api}
/// The interface a quiz stats data source must implement.
///
/// Implementations own persistence and recovery; every layer above reaches
/// them only through this contract.
/// {@endtemplate}
abstract class QuizStatsApi {
  /// {@macro quiz_stats_api}
  const QuizStatsApi();

  /// Emits every recipe's [RecipeStats], keyed by recipe id, whenever one
  /// changes. The emitted map is unmodifiable.
  ///
  /// A recipe that was never quizzed has no entry. Entries are never removed,
  /// so one may outlive the recipe it describes.
  Stream<Map<String, RecipeStats>> watch();

  /// Folds [outcome] into its recipe's [RecipeStats], creating the record
  /// when the recipe has none.
  ///
  /// Throws a [QuizStatsPersistenceException] when the write fails.
  Future<void> record(CardOutcome outcome);

  /// Releases everything this api holds. It cannot be used afterwards.
  Future<void> close();
}

/// {@template quiz_stats_persistence_exception}
/// Thrown when writing to the underlying store fails.
/// {@endtemplate}
class QuizStatsPersistenceException implements Exception {
  /// {@macro quiz_stats_persistence_exception}
  const QuizStatsPersistenceException(this.message);

  /// What went wrong.
  final String message;

  @override
  String toString() => 'QuizStatsPersistenceException: $message';
}
