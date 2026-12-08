import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';

part 'quiz_stats_event.dart';
part 'quiz_stats_state.dart';

/// {@template quiz_stats_bloc}
/// Holds every recipe's quiz stats, as the repository last reported them.
///
/// It only reads: the quiz records answers through the repository directly,
/// and the new stats reach this bloc through the same subscription.
/// {@endtemplate}
class QuizStatsBloc extends Bloc<QuizStatsEvent, QuizStatsState> {
  /// {@macro quiz_stats_bloc}
  QuizStatsBloc({required this._quizStatsRepository})
    : super(const QuizStatsState()) {
    on<QuizStatsSubscriptionRequested>(
      _onSubscriptionRequested,
      transformer: restartable(),
    );
  }

  final QuizStatsRepository _quizStatsRepository;

  Future<void> _onSubscriptionRequested(
    QuizStatsSubscriptionRequested event,
    Emitter<QuizStatsState> emit,
  ) {
    return emit.forEach<Map<String, RecipeStats>>(
      _quizStatsRepository.watch(),
      onData: (stats) => QuizStatsState(stats: stats),
      // Handling the error keeps the subscription alive, so the stats stay on
      // the last good snapshot and pick up the next one, rather than freezing.
      onError: (error, stackTrace) {
        addError(error, stackTrace);
        return state;
      },
    );
  }
}
