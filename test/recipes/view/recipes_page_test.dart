import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockRecipesBloc extends MockBloc<RecipesEvent, RecipesState>
    implements RecipesBloc;

void main() {
  group('RecipesPage', () {
    testWidgets('renders RecipesView', (tester) async {
      final recipesBloc = _MockRecipesBloc();
      when(() => recipesBloc.state).thenReturn(
        RecipesState(
          status: RecipesStatus.success,
          libraries: [cocktailsLibrary],
          ingredientLibraries: [cocktailsPantry],
          activeLibraryId: cocktailsLibrary.id,
        ),
      );

      await tester.pumpApp(const RecipesPage(), recipesBloc: recipesBloc);

      expect(find.byType(RecipesView), findsOneWidget);
    });
  });
}
