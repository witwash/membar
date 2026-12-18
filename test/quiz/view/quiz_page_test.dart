import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:membar/quiz/quiz.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';

import '../../helpers/helpers.dart';

class _MockRecipesBloc extends MockBloc<RecipesEvent, RecipesState>
    implements RecipesBloc;

class _MockQuizStatsRepository extends Mock implements QuizStatsRepository;

void main() {
  group('QuizPage', () {
    late RecipesBloc recipesBloc;
    late QuizStatsRepository quizStatsRepository;

    final recipes = [
      Recipe(id: 'recipe-negroni', libraryId: cocktailsLibrary.id, name: 'N'),
      Recipe(id: 'recipe-daiquiri', libraryId: cocktailsLibrary.id, name: 'D'),
    ];

    setUpAll(
      () => registerFallbackValue(
        CardOutcome(recipeId: '', remembered: true, answeredAt: DateTime(0)),
      ),
    );

    setUp(() {
      recipesBloc = _MockRecipesBloc();
      quizStatsRepository = _MockQuizStatsRepository();
      when(() => recipesBloc.state).thenReturn(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          recipes: recipes,
          activeLibraryId: cocktailsLibrary.id,
        ),
      );
      when(() => quizStatsRepository.record(any())).thenAnswer((_) async {});
    });

    Future<void> openQuiz(
      WidgetTester tester, {
      List<String>? recipeIds,
      bool settle = true,
    }) async {
      final ids = recipeIds ?? [for (final recipe in recipes) recipe.id];
      await tester.pumpApp(
        Builder(
          builder: (context) => FButton(
            onPress: () =>
                Navigator.of(context).push(QuizPage.route(recipeIds: ids)),
            child: const Text('Open'),
          ),
        ),
        recipesBloc: recipesBloc,
        quizStatsRepository: quizStatsRepository,
      );

      await tester.tap(find.text('Open'));
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        // The progress bar never settles; this lets the push transition end.
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }
    }

    test('route is named quiz', () {
      expect(QuizPage.route(recipeIds: const []).settings.name, 'quiz');
    });

    testWidgets('renders QuizView over a quiz of the given recipes', (
      tester,
    ) async {
      await openQuiz(tester);

      expect(find.byType(QuizView), findsOneWidget);
      final context = tester.element(find.byType(QuizView));
      expect(context.read<QuizBloc>().state.deck, unorderedEquals(recipes));
    });

    testWidgets('leaves out an id that no longer resolves', (tester) async {
      await openQuiz(tester, recipeIds: [recipes.first.id, 'recipe-gone']);

      final context = tester.element(find.byType(QuizView));
      expect(context.read<QuizBloc>().state.deck, [recipes.first]);
    });

    testWidgets('pops with a toast when no id resolves', (tester) async {
      await openQuiz(tester, recipeIds: ['recipe-gone']);

      expect(find.byType(QuizPage), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      expect(inToast('That item no longer exists.'), findsOneWidget);
    });

    testWidgets('waits for the recipes to load before resolving', (
      tester,
    ) async {
      when(() => recipesBloc.state).thenReturn(const RecipesState());
      await openQuiz(tester, settle: false);

      expect(find.byType(QuizPage), findsOneWidget);
      expect(find.byType(FProgress), findsOneWidget);
      expect(find.byType(QuizView), findsNothing);
      expect(inToast('That item no longer exists.'), findsNothing);
    });

    testWidgets('records grades through the repository in context', (
      tester,
    ) async {
      await openQuiz(tester);
      final bloc = tester.element(find.byType(QuizView)).read<QuizBloc>()
        ..add(const QuizCardFlipped())
        ..add(const QuizCardGraded(remembered: true));
      await tester.pumpAndSettle();

      verify(
        () => quizStatsRepository.record(
          any(
            that: isA<CardOutcome>().having(
              (outcome) => outcome.recipeId,
              'recipeId',
              bloc.state.deck.first.id,
            ),
          ),
        ),
      ).called(1);
    });
  });
}
