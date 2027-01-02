import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';

import '../../helpers/helpers.dart';

class _MockQuizStatsBloc extends MockBloc<QuizStatsEvent, QuizStatsState>
    implements QuizStatsBloc;

void main() {
  group('RecipeStatsSection', () {
    late QuizStatsBloc quizStatsBloc;

    const recipeId = 'recipe-negroni';

    setUp(() => quizStatsBloc = _MockQuizStatsBloc());

    Future<void> pumpSection(WidgetTester tester, RecipeStats? stats) {
      when(() => quizStatsBloc.state)
          .thenReturn(QuizStatsState(stats: {recipeId: ?stats}));
      return tester.pumpApp(
        const SingleChildScrollView(
          child: RecipeStatsSection(recipeId: recipeId),
        ),
        quizStatsBloc: quizStatsBloc,
      );
    }

    List<IconData?> iconsInOrder(WidgetTester tester) => [
      for (final icon in tester.widgetList<Icon>(find.byType(Icon))) icon.icon,
    ];

    testWidgets('shows the never-quizzed line for a recipe with no record', (
      tester,
    ) async {
      await pumpSection(tester, null);

      expect(sectionTitle(tester.l10n.recipeStatsSectionTitle), findsOneWidget);
      expect(find.text('Not quizzed yet'), findsOneWidget);
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('shows a partial window oldest first, read as words', (
      tester,
    ) async {
      await pumpSection(tester, statsOf(recipeId, [false, true]));

      expect(iconsInOrder(tester), equals([LuiIcons.x, LuiIcons.check]));
      expect(
        find.bySemanticsLabel(
          'Recent answers, oldest first: missed, remembered',
        ),
        findsOneWidget,
      );
      expect(find.text('1 of last 2 missed'), findsOneWidget);
      expect(find.text('Not quizzed yet'), findsNothing);
    });

    testWidgets('draws a miss as neutral, not as an error', (tester) async {
      await pumpSection(tester, statsOf(recipeId, [false]));

      final miss = find.byIcon(LuiIcons.x);
      expect(
        tester.widget<Icon>(miss).color,
        equals(tester.element(miss).luiTheme.colors.textMuted),
      );
    });

    testWidgets('shows a full window oldest first, read as words', (
      tester,
    ) async {
      await pumpSection(
        tester,
        statsOf(recipeId, [true, false, true, true, false]),
      );

      expect(
        iconsInOrder(tester),
        equals([
          LuiIcons.check,
          LuiIcons.x,
          LuiIcons.check,
          LuiIcons.check,
          LuiIcons.x,
        ]),
      );
      expect(
        find.bySemanticsLabel(
          'Recent answers, oldest first: '
          'remembered, missed, remembered, remembered, missed',
        ),
        findsOneWidget,
      );
      expect(find.text('2 of last 5 missed'), findsOneWidget);
    });

    testWidgets('shows lifetime counts beyond the window', (tester) async {
      await pumpSection(
        tester,
        statsOf(recipeId, [false, false, true, true, true, true, true]),
      );

      expect(iconsInOrder(tester), hasLength(5));
      expect(find.text('0 of last 5 missed'), findsOneWidget);
      expect(find.text('7 attempts, 2 misses'), findsOneWidget);
    });

    testWidgets('uses the singular for one attempt and one miss', (
      tester,
    ) async {
      await pumpSection(tester, statsOf(recipeId, [false]));

      expect(find.text('1 attempt, 1 miss'), findsOneWidget);
    });

    testWidgets('shows the day of the newest answer', (tester) async {
      await pumpSection(tester, statsOf(recipeId, [true, false, true]));

      expect(find.text('Last quizzed Nov 3, 2026'), findsOneWidget);
    });
  });
}
