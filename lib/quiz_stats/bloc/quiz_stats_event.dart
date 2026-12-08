part of 'quiz_stats_bloc.dart';

sealed class QuizStatsEvent extends Equatable {
  const QuizStatsEvent();

  @override
  List<Object?> get props => [];
}

/// Subscribes to the repository, replacing any existing subscription.
final class QuizStatsSubscriptionRequested extends QuizStatsEvent {
  const QuizStatsSubscriptionRequested();
}
