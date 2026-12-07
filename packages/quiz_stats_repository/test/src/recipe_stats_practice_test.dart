import 'package:quiz_stats_repository/quiz_stats_repository.dart';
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
  group('RecipeStatsPractice', () {
    test('is not problematic with no answers', () {
      expect(RecipeStats(recipeId: 'r1').isProblematic, isFalse);
    });

    test('is problematic with a miss in the window', () {
      expect(_statsFrom([false, true, false]).isProblematic, isTrue);
    });

    test('is not problematic with no miss in the window', () {
      expect(_statsFrom([false, false]).isProblematic, isFalse);
    });

    test('stops being problematic once its miss slides out of the window', () {
      final missed = _statsFrom([true, false, false, false, false]);
      final recovered = _statsFrom([true, false, false, false, false, false]);

      expect(missed.isProblematic, isTrue);
      expect(recovered.isProblematic, isFalse);
      expect(recovered.misses, equals(1));
    });
  });

  group('compareByTrouble', () {
    List<RecipeStats> sorted(List<RecipeStats> stats) =>
        [...stats]..sort(compareByTrouble);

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

    test('ranks a record with no answers last', () {
      final empty = RecipeStats(recipeId: 'r1');
      final oneOfFive = _statsFrom([true, false, false, false, false]);

      expect(sorted([empty, oneOfFive]), equals([oneOfFive, empty]));
    });

    test('ties at an equal rate and an equal count', () {
      expect(
        compareByTrouble(_statsFrom([true]), _statsFrom([true])),
        equals(0),
      );
    });
  });
}
