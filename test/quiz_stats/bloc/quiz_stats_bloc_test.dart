import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';

class _MockQuizStatsRepository extends Mock implements QuizStatsRepository {}

void main() {
  group('QuizStatsBloc', () {
    late QuizStatsRepository quizStatsRepository;

    final negroni = RecipeStats(recipeId: 'negroni', attempts: 1);
    final daiquiri = RecipeStats(recipeId: 'daiquiri', attempts: 2, misses: 1);

    setUp(() => quizStatsRepository = _MockQuizStatsRepository());

    QuizStatsBloc buildBloc() =>
        QuizStatsBloc(quizStatsRepository: quizStatsRepository);

    test('starts with no stats', () {
      expect(buildBloc().state, const QuizStatsState());
    });

    group('QuizStatsSubscriptionRequested', () {
      blocTest<QuizStatsBloc, QuizStatsState>(
        'emits every snapshot the repository reports',
        setUp: () => when(quizStatsRepository.watch).thenAnswer(
          (_) => Stream.fromIterable([
            {negroni.recipeId: negroni},
            {negroni.recipeId: negroni, daiquiri.recipeId: daiquiri},
          ]),
        ),
        build: buildBloc,
        act: (bloc) => bloc.add(const QuizStatsSubscriptionRequested()),
        expect: () => [
          QuizStatsState(stats: {negroni.recipeId: negroni}),
          QuizStatsState(
            stats: {negroni.recipeId: negroni, daiquiri.recipeId: daiquiri},
          ),
        ],
        verify: (_) => verify(quizStatsRepository.watch).called(1),
      );

      blocTest<QuizStatsBloc, QuizStatsState>(
        'reports a stream error and keeps listening',
        setUp: () => when(quizStatsRepository.watch).thenAnswer(
          (_) =>
              (StreamController<Map<String, RecipeStats>>()
                    ..add({negroni.recipeId: negroni})
                    ..addError(StateError('broken'))
                    ..add({daiquiri.recipeId: daiquiri})
                    ..close())
                  .stream,
        ),
        build: buildBloc,
        act: (bloc) => bloc.add(const QuizStatsSubscriptionRequested()),
        expect: () => [
          QuizStatsState(stats: {negroni.recipeId: negroni}),
          QuizStatsState(stats: {daiquiri.recipeId: daiquiri}),
        ],
        errors: () => [isA<StateError>()],
      );

      final first = StreamController<Map<String, RecipeStats>>();
      final second = StreamController<Map<String, RecipeStats>>();
      blocTest<QuizStatsBloc, QuizStatsState>(
        'a repeated request drops the earlier subscription',
        setUp: () {
          final streams = [first.stream, second.stream];
          when(
            quizStatsRepository.watch,
          ).thenAnswer((_) => streams.removeAt(0));
        },
        build: buildBloc,
        act: (bloc) async {
          bloc
            ..add(const QuizStatsSubscriptionRequested())
            ..add(const QuizStatsSubscriptionRequested());
          await pumpEventQueue();
          first.add({negroni.recipeId: negroni});
          second.add({daiquiri.recipeId: daiquiri});
        },
        expect: () => [
          QuizStatsState(stats: {daiquiri.recipeId: daiquiri}),
        ],
      );
    });
  });

  group('QuizStatsState', () {
    final negroni = RecipeStats(recipeId: 'negroni', attempts: 1);

    test('statsFor returns the recipe record', () {
      expect(
        QuizStatsState(stats: {negroni.recipeId: negroni}).statsFor('negroni'),
        negroni,
      );
    });

    test('statsFor returns null for a recipe never quizzed', () {
      expect(
        QuizStatsState(stats: {negroni.recipeId: negroni}).statsFor('martini'),
        isNull,
      );
    });
  });

  group('QuizStatsEvent', () {
    test('QuizStatsSubscriptionRequested supports value equality', () {
      // Deliberately not const: two const instances are canonicalized into
      // one, so equality would short-circuit on identity and never reach the
      // props this asserts.
      // ignore: prefer_const_constructors
      final first = QuizStatsSubscriptionRequested();
      // Not const either, for the same reason.
      // ignore: prefer_const_constructors
      final second = QuizStatsSubscriptionRequested();

      expect(first, second);
    });
  });
}
