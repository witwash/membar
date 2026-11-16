import 'package:quiz_stats_api/quiz_stats_api.dart';
import 'package:test/test.dart';

class _FakeQuizStatsApi extends QuizStatsApi {
  const _FakeQuizStatsApi();

  @override
  Stream<Map<String, RecipeStats>> watch() => const Stream.empty();

  @override
  Future<void> record(CardOutcome outcome) async {}

  @override
  Future<void> close() async {}
}

void main() {
  group('QuizStatsApi', () {
    test('can be implemented', () {
      expect(const _FakeQuizStatsApi(), isA<QuizStatsApi>());
    });
  });

  group('QuizStatsPersistenceException', () {
    test('carries its message into toString', () {
      const exception = QuizStatsPersistenceException('disk full');

      expect(exception.message, equals('disk full'));
      expect(
        exception.toString(),
        equals('QuizStatsPersistenceException: disk full'),
      );
    });
  });
}
