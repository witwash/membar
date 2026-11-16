import 'package:flutter_test/flutter_test.dart';
import 'package:membar/quiz/quiz.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';

void main() {
  group('quizDeck', () {
    Recipe recipe(int index, {List<String> tags = const []}) => Recipe(
      id: 'r$index',
      libraryId: 'l1',
      name: 'Recipe $index',
      tags: tags,
    );

    RecipeStats statsOf(String recipeId, List<bool> grades) {
      var stats = RecipeStats(recipeId: recipeId);
      for (final (minute, remembered) in grades.indexed) {
        stats = stats.recorded(
          CardOutcome(
            recipeId: recipeId,
            remembered: remembered,
            answeredAt: DateTime(2026, 11, 16, 9, minute),
          ),
        );
      }
      return stats;
    }

    // Twelve recipes in creation order; the even ones are tagged Gin.
    final recipes = [
      for (var i = 0; i < 12; i++)
        recipe(i, tags: i.isEven ? const ['Gin'] : const ['Rum']),
    ];
    final stats = {
      'r0': statsOf('r0', [false]),
      'r1': statsOf('r1', [true]),
      'r2': statsOf('r2', [true, true]),
      'r3': statsOf('r3', [true, false, true]),
    };

    List<Recipe> deck(QuizDeckMode mode, {String? tag}) => quizDeck(
      libraryRecipes: recipes,
      stats: stats,
      mode: mode,
      tag: tag,
    );

    group('without a tag', () {
      test('All keeps every recipe in creation order', () {
        expect(deck(QuizDeckMode.all), recipes);
      });

      test('Problematic keeps the recipes with a recent miss', () {
        expect(deck(QuizDeckMode.problematic), [recipes[0], recipes[3]]);
      });

      test('Newest keeps the last ten recipes', () {
        expect(deck(QuizDeckMode.newest), recipes.sublist(2));
        expect(deck(QuizDeckMode.newest), hasLength(kNewestDeckSize));
      });

      test('Never quizzed keeps the recipes with no record', () {
        expect(deck(QuizDeckMode.neverQuizzed), recipes.sublist(4));
      });
    });

    group('with a tag', () {
      final gin = [for (var i = 0; i < 12; i += 2) recipes[i]];

      test('All keeps the tagged recipes', () {
        expect(deck(QuizDeckMode.all, tag: 'Gin'), gin);
      });

      test('Problematic keeps the tagged recipes with a recent miss', () {
        expect(deck(QuizDeckMode.problematic, tag: 'Gin'), [recipes[0]]);
      });

      test('Newest keeps every tagged recipe when fewer than ten are', () {
        expect(deck(QuizDeckMode.newest, tag: 'Gin'), gin);
      });

      test('Never quizzed keeps the tagged recipes with no record', () {
        expect(deck(QuizDeckMode.neverQuizzed, tag: 'Gin'), gin.sublist(2));
      });

      test('ignores case', () {
        expect(deck(QuizDeckMode.all, tag: 'gIN'), gin);
      });

      test('is empty for a tag no recipe carries', () {
        expect(deck(QuizDeckMode.all, tag: 'Mezcal'), isEmpty);
      });
    });

    test(
      'applies the tag before Newest, keeping the newest tagged recipes',
      () {
        final many = [
          for (var i = 0; i < 25; i++)
            recipe(i, tags: i.isEven ? const ['Gin'] : const []),
        ];

        expect(
          quizDeck(
            libraryRecipes: many,
            stats: const {},
            mode: QuizDeckMode.newest,
            tag: 'Gin',
          ),
          [for (var i = 6; i < 25; i += 2) many[i]],
        );
      },
    );

    test('Newest keeps the whole library when it holds fewer than ten', () {
      final few = recipes.sublist(0, 3);

      expect(
        quizDeck(
          libraryRecipes: few,
          stats: stats,
          mode: QuizDeckMode.newest,
        ),
        few,
      );
    });

    test('ignores stats describing recipes outside the library', () {
      final withOrphans = {
        ...stats,
        'gone': statsOf('gone', [false]),
      };

      expect(
        quizDeck(
          libraryRecipes: recipes,
          stats: withOrphans,
          mode: QuizDeckMode.problematic,
        ),
        [recipes[0], recipes[3]],
      );
      expect(
        quizDeck(
          libraryRecipes: recipes,
          stats: withOrphans,
          mode: QuizDeckMode.neverQuizzed,
        ),
        recipes.sublist(4),
      );
    });

    test('no longer counts a miss that has slid out of the window as '
        'problematic', () {
      final recovered = {
        'r0': statsOf('r0', [false, true, true, true, true, true]),
      };

      expect(
        quizDeck(
          libraryRecipes: recipes,
          stats: recovered,
          mode: QuizDeckMode.problematic,
        ),
        isEmpty,
      );
    });
  });
}
