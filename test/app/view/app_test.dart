import 'package:cover_photo_picker/cover_photo_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/app/app.dart';
import 'package:membar/ingredients/ingredients.dart';
import 'package:membar/logging/logging.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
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
  group('App', () {
    late RecipesRepository recipesRepository;
    late StarterRecipesRepository starterRecipesRepository;
    late QuizStatsRepository quizStatsRepository;
    late CoverPhotoPicker coverPhotoPicker;

    setUp(() {
      coverPhotoPicker = _MockCoverPhotoPicker();
      recipesRepository = _MockRecipesRepository();
      when(() => recipesRepository.imageDirectory).thenReturn('');
      starterRecipesRepository = _MockStarterRecipesRepository();
      quizStatsRepository = _MockQuizStatsRepository();
      when(quizStatsRepository.watch).thenAnswer((_) => const Stream.empty());
      when(recipesRepository.watch).thenAnswer(
        (_) => Stream.value(
          RecipesSnapshot(
            libraries: [cocktailsLibrary],
            recipes: const [],
            ingredientLibraries: [cocktailsPantry],
            ingredients: const [],
            activeLibraryId: cocktailsLibrary.id,
          ),
        ),
      );
    });

    App buildApp({Talker? talker}) => App(
      recipesRepository: recipesRepository,
      starterRecipesRepository: starterRecipesRepository,
      quizStatsRepository: quizStatsRepository,
      coverPhotoPicker: coverPhotoPicker,
      talker: talker,
    );

    testWidgets('renders RecipesPage', (tester) async {
      await tester.pumpWidget(buildApp());
      expect(find.byType(RecipesPage), findsOneWidget);
    });

    testWidgets('provides every repository to the tree', (tester) async {
      await tester.pumpWidget(buildApp());

      final context = tester.element(find.byType(RecipesPage));
      expect(context.read<RecipesRepository>(), same(recipesRepository));
      expect(
        context.read<StarterRecipesRepository>(),
        same(starterRecipesRepository),
      );
      expect(context.read<QuizStatsRepository>(), same(quizStatsRepository));
      expect(context.read<CoverPhotoPicker>(), same(coverPhotoPicker));
    });

    testWidgets('provides a recipes bloc subscribed to the repository '
        'above the navigator', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pump();

      verify(recipesRepository.watch).called(1);
      final navigator = tester.element(find.byType(Navigator));
      expect(
        navigator.read<RecipesBloc>().state.activeLibraryId,
        cocktailsLibrary.id,
      );
    });

    testWidgets('provides a stats bloc subscribed to the repository', (
      tester,
    ) async {
      final stats = {
        'recipe-negroni': RecipeStats(recipeId: 'recipe-negroni', attempts: 1),
      };
      when(quizStatsRepository.watch).thenAnswer((_) => Stream.value(stats));

      await tester.pumpWidget(buildApp());
      await tester.pump();

      final context = tester.element(find.byType(RecipesPage));
      verify(quizStatsRepository.watch).called(1);
      expect(context.read<QuizStatsBloc>().state.stats, stats);
    });

    testWidgets("boots to the active library's recipe list", (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.pump();

      expect(find.text(cocktailsLibrary.name), findsOneWidget);
    });

    group('theme', () {
      Future<BuildContext> pumpWithPlatform(
        WidgetTester tester,
        Brightness brightness,
      ) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        await tester.pumpWidget(buildApp());
        return tester.element(find.byType(RecipesPage));
      }

      testWidgets('renders lui_ds and forui dark on a dark platform', (
        tester,
      ) async {
        final context = await pumpWithPlatform(tester, Brightness.dark);

        expect(context.luiTheme, equals(const LuiThemeData.dark()));
        expect(FTheme.of(context).colors, equals(FColors.neutralDark));
        expect(Theme.of(context).brightness, equals(Brightness.dark));
      });

      testWidgets('renders lui_ds and forui light on a light platform', (
        tester,
      ) async {
        final context = await pumpWithPlatform(tester, Brightness.light);

        expect(context.luiTheme, equals(const LuiThemeData.light()));
        expect(FTheme.of(context).colors, equals(FColors.neutralLight));
        expect(Theme.of(context).brightness, equals(Brightness.light));
      });

      testWidgets('follows the platform when its brightness changes', (
        tester,
      ) async {
        await pumpWithPlatform(tester, Brightness.light);

        tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        // FTheme animates to the new theme; LuiTheme switches at once.
        await tester.pumpAndSettle();

        final context = tester.element(find.byType(RecipesPage));
        expect(context.luiTheme, equals(const LuiThemeData.dark()));
        expect(FTheme.of(context).colors, equals(FColors.neutralDark));
      });

      testWidgets('keeps the navigation stack through a rebuild on a new '
          'brightness', (tester) async {
        await pumpWithPlatform(tester, Brightness.light);
        await tester.pump();
        const IngredientsRoute().go(tester.element(find.byType(RecipesPage)));
        await tester.pumpAndSettle();

        tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        await tester.pumpWidget(buildApp());
        await tester.pumpAndSettle();

        expect(find.byType(IngredientsPage), findsOneWidget);
        expect(find.byType(RecipesPage, skipOffstage: false), findsOneWidget);
        final context = tester.element(find.byType(IngredientsPage));
        expect(context.luiTheme, equals(const LuiThemeData.dark()));
      });
    });

    testWidgets('logs navigation when given a talker', (tester) async {
      final talker = createTalker(level: LogLevel.verbose);
      await tester.pumpWidget(buildApp(talker: talker));

      expect(
        talker.history.whereType<RouteLog>().map((log) => log.message),
        contains('pushed recipes'),
      );
    });

    testWidgets('observes nothing when given no talker', (tester) async {
      await tester.pumpWidget(buildApp());

      final navigator = tester.widget<Navigator>(find.byType(Navigator));
      expect(navigator.observers, isEmpty);
    });
  });
}
