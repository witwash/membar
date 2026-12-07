import 'package:mocktail/mocktail.dart';
import 'package:quiz_stats_api/quiz_stats_api.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:test/test.dart';

class _MockQuizStatsApi extends Mock implements QuizStatsApi {}

void main() {
  setUpAll(() {
    // `CardOutcome` is final, so it cannot be faked.
    registerFallbackValue(
      CardOutcome(recipeId: '', remembered: true, answeredAt: DateTime(0)),
    );
  });

  group('QuizStatsRepository', () {
    late QuizStatsApi api;
    late QuizStatsRepository repository;

    setUp(() {
      api = _MockQuizStatsApi();
      repository = QuizStatsRepository(quizStatsApi: api);
    });

    test('can be instantiated', () {
      expect(QuizStatsRepository(quizStatsApi: api), isNotNull);
    });

    group('watch', () {
      test('returns the api stream', () async {
        final stats = {'r1': RecipeStats(recipeId: 'r1')};
        when(() => api.watch()).thenAnswer((_) => Stream.value(stats));

        await expectLater(repository.watch(), emitsInOrder([stats, emitsDone]));
        verify(() => api.watch()).called(1);
      });
    });

    group('record', () {
      final outcome = CardOutcome(
        recipeId: 'r1',
        remembered: false,
        answeredAt: DateTime(2026, 11, 16),
      );

      test('delegates to the api', () async {
        when(() => api.record(any())).thenAnswer((_) async {});

        await repository.record(outcome);

        verify(() => api.record(outcome)).called(1);
      });

      test('passes a QuizStatsPersistenceException through', () async {
        when(() => api.record(any())).thenAnswer(
          (_) async => throw const QuizStatsPersistenceException('disk full'),
        );

        await expectLater(
          repository.record(outcome),
          throwsA(isA<QuizStatsPersistenceException>()),
        );
      });
    });

    group('close', () {
      test('delegates to the api', () async {
        when(() => api.close()).thenAnswer((_) async {});

        await repository.close();

        verify(() => api.close()).called(1);
      });
    });
  });
}
