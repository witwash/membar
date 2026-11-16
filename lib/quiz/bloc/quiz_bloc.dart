import 'dart:math';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';

part 'quiz_event.dart';
part 'quiz_state.dart';

/// {@template quiz_bloc}
/// Runs a flash-card pass over a snapshot of recipes, shuffled, and logs a
/// [CardOutcome] for every grade.
///
/// The deck is what it was given. Each grade of the first pass is also
/// recorded through the [QuizStatsRepository], so a recipe's stats count its
/// first answer in a session and never the retries that follow a miss.
/// {@endtemplate}
class QuizBloc extends Bloc<QuizEvent, QuizState> {
  /// {@macro quiz_bloc}
  ///
  /// [random] shuffles the first pass and every retry; [now] stamps each
  /// outcome. Both are injectable so tests are deterministic.
  QuizBloc({
    required List<Recipe> recipes,
    required QuizStatsRepository quizStatsRepository,
    Random? random,
    DateTime Function() now = DateTime.now,
  }) : this._(recipes, quizStatsRepository, random ?? Random(), now);

  QuizBloc._(
    List<Recipe> recipes,
    this._quizStatsRepository,
    this._random,
    this._now,
  ) : assert(recipes.isNotEmpty, 'A quiz needs at least one recipe.'),
      super(QuizState(deck: [...recipes]..shuffle(_random))) {
    on<QuizCardFlipped>(_onCardFlipped);
    on<QuizCardGraded>(_onCardGraded);
    on<QuizMissedRetried>(_onMissedRetried);
  }

  final QuizStatsRepository _quizStatsRepository;

  final Random _random;

  final DateTime Function() _now;

  void _onCardFlipped(QuizCardFlipped event, Emitter<QuizState> emit) {
    if (state.flipped || state.isFinished) return;
    emit(state.copyWith(flipped: true));
  }

  Future<void> _onCardGraded(
    QuizCardGraded event,
    Emitter<QuizState> emit,
  ) async {
    final recipe = state.currentRecipe;
    if (recipe == null || !state.flipped) return;
    final outcome = CardOutcome(
      recipeId: recipe.id,
      remembered: event.remembered,
      answeredAt: _now(),
    );
    // The grade is shown before it is saved, so a slow write never holds the
    // next card back.
    emit(
      state.copyWith(
        outcomes: [...state.outcomes, outcome],
        index: state.index + 1,
        flipped: false,
      ),
    );

    // A retry pass only holds recipes the first pass already graded.
    if (state.passStart != 0) return;
    try {
      await _quizStatsRepository.record(outcome);
    } on QuizStatsPersistenceException catch (error, stackTrace) {
      // The user could not act on a failed local write, so it is only logged,
      // through the bloc observer.
      addError(error, stackTrace);
    }
  }

  void _onMissedRetried(QuizMissedRetried event, Emitter<QuizState> emit) {
    final missed = state.missedRecipes;
    if (!state.isFinished || missed.isEmpty) return;
    emit(
      QuizState(
        deck: missed..shuffle(_random),
        outcomes: state.outcomes,
        passStart: state.outcomes.length,
      ),
    );
  }
}
