import 'package:cover_photo_picker/cover_photo_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/app/app.dart';
import 'package:membar/ingredients/ingredients.dart';
import 'package:membar/libraries/libraries.dart';
import 'package:membar/logging/logging.dart';
import 'package:membar/quiz/quiz.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/starter_catalog/starter_catalog.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';
import 'package:starter_recipes_repository/starter_recipes_repository.dart';
import 'package:talker/talker.dart';

import '../../helpers/helpers.dart';

class _MockRecipesRepository extends Mock implements RecipesRepository;

class _MockStarterRecipesRepository extends Mock
    implements StarterRecipesRepository;

class _MockQuizStatsRepository extends Mock implements QuizStatsRepository;

class _MockCoverPhotoPicker extends Mock implements CoverPhotoPicker;

void main() {
  group('routes', () {
    late RecipesRepository recipesRepository;
    late StarterRecipesRepository starterRecipesRepository;
    late QuizStatsRepository quizStatsRepository;
    late Talker talker;

    final negroni = Recipe(
      id: 'recipe-negroni',
      libraryId: cocktailsLibrary.id,
      name: 'Negroni',
    );
    final daiquiri = Recipe(
      id: 'recipe-daiquiri',
      libraryId: cocktailsLibrary.id,
      name: 'Daiquiri',
    );

    setUp(() {
      recipesRepository = _MockRecipesRepository();
      when(() => recipesRepository.imageDirectory).thenReturn('');
      when(recipesRepository.watch).thenAnswer(
        (_) => Stream.value(
          RecipesSnapshot(
            libraries: [cocktailsLibrary],
            recipes: [negroni, daiquiri],
            ingredientLibraries: [cocktailsPantry],
            ingredients: const [],
            activeLibraryId: cocktailsLibrary.id,
          ),
        ),
      );
      starterRecipesRepository = _MockStarterRecipesRepository();
      when(
        () => starterRecipesRepository.load(any()),
      ).thenAnswer((_) async => const StarterSet(ingredients: [], recipes: []));
      quizStatsRepository = _MockQuizStatsRepository();
      when(quizStatsRepository.watch).thenAnswer((_) => const Stream.empty());
      talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    });

    setUpAll(() {
      registerFallbackValue(LibraryTemplate.cocktails);
      registerFallbackValue(
        CardOutcome(recipeId: '', remembered: true, answeredAt: DateTime(2026)),
      );
    });

    /// Pumps the real app on its recipe list and returns its router.
    Future<GoRouter> pumpRealApp(WidgetTester tester) async {
      await tester.pumpWidget(
        App(
          recipesRepository: recipesRepository,
          starterRecipesRepository: starterRecipesRepository,
          quizStatsRepository: quizStatsRepository,
          coverPhotoPicker: _MockCoverPhotoPicker(),
          talker: talker,
        ),
      );
      await tester.pumpAndSettle();
      return GoRouter.of(tester.element(find.byType(RecipesPage)));
    }

    Iterable<String> routeLogs() =>
        talker.history.whereType<RouteLog>().map((log) => log.message ?? '');

    for (final (route, name, location, matches)
        in <(GoRouteData, String, String, bool Function(Widget page))>[
          (
            RecipeNewRoute(libraryId: cocktailsLibrary.id),
            'recipe-new',
            '/recipes/new?library-id=library-cocktails',
            (page) =>
                page is RecipeEditorPage &&
                page.libraryId == cocktailsLibrary.id &&
                page.recipeId == null,
          ),
          (
            RecipeDetailsRoute(recipeId: negroni.id),
            'recipe-details',
            '/recipes/recipe-negroni',
            (page) => page is RecipeDetailsPage && page.recipeId == negroni.id,
          ),
          (
            RecipeEditRoute(recipeId: negroni.id),
            'recipe-edit',
            '/recipes/recipe-negroni/edit',
            (page) =>
                page is RecipeEditorPage &&
                page.recipeId == negroni.id &&
                page.libraryId == null,
          ),
          (
            const LibrariesRoute(),
            'libraries',
            '/libraries',
            (page) => page is LibrariesPage,
          ),
          (
            LibraryFieldsRoute(libraryId: cocktailsLibrary.id),
            'library-fields',
            '/libraries/library-cocktails/fields',
            (page) =>
                page is LibraryFieldsPage &&
                page.libraryId == cocktailsLibrary.id,
          ),
          (
            StarterCatalogRoute(libraryId: cocktailsLibrary.id),
            'starter-catalog',
            '/libraries/library-cocktails/starters',
            (page) =>
                page is StarterCatalogPage &&
                page.libraryId == cocktailsLibrary.id,
          ),
          (
            const IngredientsRoute(),
            'ingredients',
            '/ingredients',
            (page) => page is IngredientsPage,
          ),
          (
            QuizRoute(ids: [negroni.id]),
            'quiz',
            '/quiz?ids=recipe-negroni',
            (page) => page is QuizPage && page.recipeIds.single == negroni.id,
          ),
          (
            const QuizStatsRoute(),
            'quiz-stats',
            '/stats',
            (page) => page is QuizStatsPage,
          ),
        ]) {
      testWidgets('$location opens its page and logs it as $name', (
        tester,
      ) async {
        expect(route.location, location);
        final router = await pumpRealApp(tester);

        router.go(location);
        await tester.pumpAndSettle();

        expect(find.byWidgetPredicate(matches), findsOneWidget);
        expect(routeLogs(), anyElement(startsWith('pushed $name ')));
      });
    }

    testWidgets('/ opens the recipe list and logs it as recipes', (
      tester,
    ) async {
      await pumpRealApp(tester);

      expect(const RecipesRoute().location, '/');
      expect(find.byType(RecipesPage), findsOneWidget);
      expect(routeLogs(), contains('pushed recipes'));
    });

    testWidgets('a quiz location without ids opens no quiz', (tester) async {
      final router = await pumpRealApp(tester);

      router.go(const QuizRoute().location);
      await tester.pumpAndSettle();

      expect(find.byType(QuizPage), findsNothing);
      expect(find.byType(RecipesPage), findsOneWidget);
    });

    testWidgets('a nested route stacks its parents, so back walks up them', (
      tester,
    ) async {
      final router = await pumpRealApp(tester);

      router.go(RecipeEditRoute(recipeId: negroni.id).location);
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(RecipeDetailsPage), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(RecipesPage), findsOneWidget);
      expect(find.byType(RecipeDetailsPage), findsNothing);
    });

    testWidgets('the starter catalog opened from the recipe list backs out to '
        'the list', (tester) async {
      await pumpRealApp(tester);

      await tester.tap(find.bySemanticsLabel('Browse starter recipes'));
      await tester.pumpAndSettle();
      expect(find.byType(StarterCatalogPage), findsOneWidget);
      expect(routeLogs(), contains('pushed starter-catalog (from recipes)'));

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(RecipesPage), findsOneWidget);
      expect(find.byType(LibrariesPage, skipOffstage: false), findsNothing);
    });

    testWidgets("system back asks before discarding the editor's changes", (
      tester,
    ) async {
      final router = await pumpRealApp(tester);
      router.go(RecipeNewRoute(libraryId: cocktailsLibrary.id).location);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.descendant(
          of: find.ancestor(
            of: find.text('Name *'),
            matching: find.byType(FTextFormField),
          ),
          matching: find.byType(EditableText),
        ),
        'Martini',
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Discard changes?'), findsOneWidget);
      expect(find.byType(RecipeEditorPage), findsOneWidget);
    });

    testWidgets('system back asks before leaving a graded quiz, and Leave '
        'returns to the list', (tester) async {
      when(() => quizStatsRepository.record(any())).thenAnswer((_) async {});
      final router = await pumpRealApp(tester);
      router.go(QuizRoute(ids: [negroni.id, daiquiri.id]).location);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tap to reveal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remembered'));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Leave the quiz?'), findsOneWidget);
      expect(find.byType(QuizPage), findsOneWidget);

      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();

      expect(find.byType(QuizPage), findsNothing);
      expect(find.byType(RecipesPage), findsOneWidget);
    });
  });
}
