import 'dart:convert';

import 'package:quiz_stats_api/quiz_stats_api.dart';
import 'package:test/test.dart';

/// One answer for `r1` per entry of [misses], a minute apart, missed where the
/// entry is true.
RecipeStats _statsFrom(List<bool> misses) {
  var stats = RecipeStats(recipeId: 'r1');
  for (final (index, missed) in misses.indexed) {
    stats = stats.recorded(
      CardOutcome(
        recipeId: 'r1',
        remembered: !missed,
        answeredAt: DateTime.utc(2026, 11, 16, 9, index),
      ),
    );
  }
  return stats;
}

void main() {
  group('RecipeStats', () {
    test('starts with no answers and no lifetime counts', () {
      final stats = RecipeStats(recipeId: 'r1');

      expect(stats.recent, isEmpty);
      expect(stats.attempts, equals(0));
      expect(stats.misses, equals(0));
    });

    test('exposes its recent answers as unmodifiable', () {
      final stats = RecipeStats(recipeId: 'r1');

      expect(
        () => stats.recent.add(
          RecentAnswer(remembered: true, answeredAt: DateTime(2026)),
        ),
        throwsUnsupportedError,
      );
    });

    test('keeps only the last window of the recent answers it is given', () {
      final answers = [
        for (var minute = 0; minute <= RecipeStats.kRecentWindow; minute++)
          RecentAnswer(
            remembered: true,
            answeredAt: DateTime.utc(2026, 11, 16, 9, minute),
          ),
      ];

      final stats = RecipeStats(recipeId: 'r1', recent: answers);

      expect(stats.recent, equals(answers.skip(1)));
    });

    test('supports value equality', () {
      expect(_statsFrom([true, false]), equals(_statsFrom([true, false])));
      expect(_statsFrom([true]), isNot(equals(_statsFrom([false]))));
      expect(
        RecipeStats(recipeId: 'r1'),
        isNot(equals(RecipeStats(recipeId: 'r2'))),
      );
    });

    test('round-trips through a JSON string', () {
      final stats = _statsFrom([true, false, false, true, false, true]);

      final decoded = RecipeStats.fromJson(
        json.decode(json.encode(stats.toJson())) as Map<String, dynamic>,
      );

      expect(decoded, equals(stats));
    });

    group('recorded', () {
      test('gives an empty record its first answer, in UTC', () {
        final answeredAt = DateTime(2026, 11, 16, 9);

        final stats = RecipeStats(recipeId: 'r1').recorded(
          CardOutcome(recipeId: 'r1', remembered: true, answeredAt: answeredAt),
        );

        expect(
          stats,
          equals(
            RecipeStats(
              recipeId: 'r1',
              recent: [
                RecentAnswer(remembered: true, answeredAt: answeredAt.toUtc()),
              ],
              attempts: 1,
            ),
          ),
        );
      });

      test('drops the oldest answer past the window', () {
        final stats = _statsFrom([true, false, false, false, false, false]);

        expect(stats.recent, hasLength(RecipeStats.kRecentWindow));
        expect(
          stats.recent.first.answeredAt,
          equals(DateTime.utc(2026, 11, 16, 9, 1)),
        );
        expect(
          stats.recent.last.answeredAt,
          equals(DateTime.utc(2026, 11, 16, 9, 5)),
        );
      });

      test('keeps growing the lifetime counts past the window', () {
        final stats = _statsFrom(List.filled(8, true));

        expect(stats.attempts, equals(8));
        expect(stats.misses, equals(8));
      });

      test('bumps misses only for a miss', () {
        final stats = _statsFrom([false, true, false]);

        expect(stats.attempts, equals(3));
        expect(stats.misses, equals(1));
      });

      test('asserts on an outcome for another recipe', () {
        expect(
          () => RecipeStats(recipeId: 'r1').recorded(
            CardOutcome(
              recipeId: 'r2',
              remembered: true,
              answeredAt: DateTime(2026),
            ),
          ),
          throwsA(isA<AssertionError>()),
        );
      });
    });

    group('on an empty record', () {
      final stats = RecipeStats(recipeId: 'r1');

      test('has a recent miss rate of 0', () {
        expect(stats.recentMisses, equals(0));
        expect(stats.recentMissRate, equals(0));
      });

      test('is not problematic', () {
        expect(stats.isProblematic, isFalse);
      });

      test('was never quizzed', () {
        expect(stats.lastQuizzedAt, isNull);
      });
    });

    group('on a full record', () {
      final stats = _statsFrom([false, true, false, true, false]);

      test('derives the recent miss rate from the window', () {
        expect(stats.recentMisses, equals(2));
        expect(stats.recentMissRate, equals(0.4));
      });

      test('is problematic', () {
        expect(stats.isProblematic, isTrue);
      });

      test('was last quizzed at its newest answer', () {
        expect(stats.lastQuizzedAt, equals(DateTime.utc(2026, 11, 16, 9, 4)));
      });
    });

    test('stops being problematic once its miss slides out of the window', () {
      final missed = _statsFrom([true, false, false, false, false]);
      final recovered = _statsFrom([true, false, false, false, false, false]);

      expect(missed.isProblematic, isTrue);
      expect(recovered.isProblematic, isFalse);
      expect(recovered.misses, equals(1));
    });

    group('compareByTrouble', () {
      List<RecipeStats> sorted(List<RecipeStats> stats) =>
          [...stats]..sort(RecipeStats.compareByTrouble);

      test('ranks 1 of 1 missed above 3 of 5', () {
        final oneOfOne = _statsFrom([true]);
        final threeOfFive = _statsFrom([true, true, true, false, false]);

        expect(
          sorted([threeOfFive, oneOfOne]),
          equals([oneOfOne, threeOfFive]),
        );
      });

      test('ranks 2 of 5 missed above 1 of 5', () {
        final twoOfFive = _statsFrom([true, true, false, false, false]);
        final oneOfFive = _statsFrom([true, false, false, false, false]);

        expect(sorted([oneOfFive, twoOfFive]), equals([twoOfFive, oneOfFive]));
      });

      test('ranks more misses first at an equal rate', () {
        final twoOfFour = _statsFrom([true, true, false, false]);
        final oneOfTwo = _statsFrom([true, false]);

        expect(sorted([oneOfTwo, twoOfFour]), equals([twoOfFour, oneOfTwo]));
      });

      test('ties at an equal rate and an equal count', () {
        expect(
          RecipeStats.compareByTrouble(_statsFrom([true]), _statsFrom([true])),
          equals(0),
        );
      });
    });
  });
}
