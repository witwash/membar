import 'package:flutter_test/flutter_test.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';

void main() {
  group('QuizStatsSummary', () {
    Recipe cocktail(String name) =>
        Recipe(id: name, libraryId: 'cocktails', name: name);

    final negroni = cocktail('Negroni');
    final daiquiri = cocktail('Daiquiri');
    final martini = cocktail('Martini');
    final sazerac = cocktail('Sazerac');
    final gimlet = cocktail('Gimlet');
    final library = [negroni, daiquiri, martini, sazerac, gimlet];

    RecipeStats statsOf(String recipeId, List<bool> grades) {
      var stats = RecipeStats(recipeId: recipeId);
      for (final (day, remembered) in grades.indexed) {
        stats = stats.recorded(
          CardOutcome(
            recipeId: recipeId,
            remembered: remembered,
            answeredAt: DateTime(2026, 11, 1 + day),
          ),
        );
      }
      return stats;
    }

    QuizStatsSummary summarize(Map<String, RecipeStats> stats) =>
        QuizStatsSummary.of(libraryRecipes: library, stats: stats);

    test('has no accuracy and every recipe unquizzed with no stats', () {
      final summary = summarize(const {});

      expect(summary.attempts, 0);
      expect(summary.accuracy, isNull);
      expect(summary.neverQuizzed, 5);
      expect(summary.problematic, isEmpty);
    });

    test('totals lifetime answers, counting misses outside the window', () {
      final summary = summarize({
        negroni.id: statsOf(negroni.id, [false, true, true, true, true, true]),
        daiquiri.id: statsOf(daiquiri.id, [true, false]),
      });

      expect(summary.attempts, 8);
      expect(summary.misses, 2);
      expect(summary.accuracy, 0.75);
      expect(summary.neverQuizzed, 3);
    });

    test('floors the accuracy so misses never read as 100%', () {
      final summary = summarize({
        negroni.id: RecipeStats(recipeId: negroni.id, attempts: 200, misses: 1),
      });

      expect(summary.accuracy, 0.99);
    });

    test('ignores records of other libraries and deleted recipes', () {
      final summary = summarize({
        negroni.id: statsOf(negroni.id, [true]),
        'espresso': statsOf('espresso', [false, false]),
        'deleted-recipe': statsOf('deleted-recipe', [false]),
      });

      expect(summary.attempts, 1);
      expect(summary.accuracy, 1);
      expect(summary.neverQuizzed, 4);
      expect(summary.problematic, isEmpty);
    });

    test('ranks the problematic recipes, most troubled first', () {
      final summary = summarize({
        // 3 of 5 missed.
        negroni.id: statsOf(negroni.id, [false, false, false, true, true]),
        // 1 of 1 missed: the highest rate.
        daiquiri.id: statsOf(daiquiri.id, [false]),
        // 1 of 2 and 2 of 4 tie on rate; more misses rank first.
        martini.id: statsOf(martini.id, [false, true]),
        sazerac.id: statsOf(sazerac.id, [false, false, true, true]),
        // Remembered every time: not problematic.
        gimlet.id: statsOf(gimlet.id, [true, true]),
      });

      expect(
        [for (final (:recipe, stats: _) in summary.problematic) recipe],
        [daiquiri, negroni, sazerac, martini],
      );
    });

    test('orders equally troubled recipes by name', () {
      final summary = summarize({
        negroni.id: statsOf(negroni.id, [false]),
        daiquiri.id: statsOf(daiquiri.id, [false]),
      });

      expect(
        [for (final (:recipe, stats: _) in summary.problematic) recipe],
        [daiquiri, negroni],
      );
    });

    test('supports value equality', () {
      final stats = {
        negroni.id: statsOf(negroni.id, [false]),
      };

      expect(summarize(stats), summarize(stats));
      expect(summarize(stats), isNot(summarize(const {})));
    });
  });
}
