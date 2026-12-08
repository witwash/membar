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

  /// Every recipe's stats, keyed by recipe id; see [QuizStatsApi.watch].
  Stream<Map<String, RecipeStats>> watch() => _quizStatsApi.watch();

  /// Records [outcome] in its recipe's stats; see [QuizStatsApi.record].
  Future<void> record(CardOutcome outcome) => _quizStatsApi.record(outcome);

  /// Releases the api this repository wraps. It cannot be used afterwards.
  Future<void> close() => _quizStatsApi.close();
}
