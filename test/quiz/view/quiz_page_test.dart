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
      when(() => recipesBloc.state).thenReturn(const RecipesState());
      when(() => quizStatsRepository.record(any())).thenAnswer((_) async {});
    });

    Future<void> openQuiz(WidgetTester tester) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => FButton(
            onPress: () =>
                Navigator.of(context)
                    .push(QuizPage.route(bloc: recipesBloc, recipes: recipes)),
            child: const Text('Open'),
          ),
        ),
        quizStatsRepository: quizStatsRepository,
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    test('route is named quiz', () {
      expect(
        QuizPage.route(bloc: recipesBloc, recipes: recipes).settings.name,
        'quiz',
      );
    });

    testWidgets('renders QuizView over a quiz of the given recipes', (
      tester,
    ) async {
      await openQuiz(tester);

      expect(find.byType(QuizView), findsOneWidget);
      final context = tester.element(find.byType(QuizView));
      expect(context.read<QuizBloc>().state.deck, unorderedEquals(recipes));
      expect(context.read<RecipesBloc>(), same(recipesBloc));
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
