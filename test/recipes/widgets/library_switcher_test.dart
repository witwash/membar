import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/app/app.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recipes_repository/recipes_repository.dart';

import '../../helpers/helpers.dart';

class _MockRecipesBloc extends MockBloc<RecipesEvent, RecipesState>
    implements RecipesBloc;

void main() {
  group('LibrarySwitcher', () {
    late RecipesBloc recipesBloc;
    late GoRouter goRouter;

    setUp(() {
      recipesBloc = _MockRecipesBloc();
      goRouter = MockGoRouter();
      whenListen(
        recipesBloc,
        const Stream<RecipesState>.empty(),
        initialState: const RecipesState(),
      );
    });

    // In the root header, whose height and width limit the switcher in the app.
    Future<void> pumpSwitcher(WidgetTester tester, {Library? activeLibrary}) =>
        tester.pumpApp(
          FScaffold(
            header: FHeader(
              title: LibrarySwitcher(
                libraries: [cocktailsLibrary, coffeeLibrary],
                activeLibrary: activeLibrary ?? cocktailsLibrary,
              ),
            ),
            child: const SizedBox(),
          ),
          recipesBloc: recipesBloc,
          goRouter: goRouter,
        );

    testWidgets('renders the active library name', (tester) async {
      await pumpSwitcher(tester);

      expect(find.text('Cocktails'), findsOneWidget);
      expect(find.text('Coffee'), findsNothing);
    });

    testWidgets('meets the minimum tap target', (tester) async {
      await pumpSwitcher(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });

    testWidgets('keeps a long name inside the header', (tester) async {
      await pumpSwitcher(
        tester,
        activeLibrary: Library(
          id: 'library-long',
          name: 'Summer terrace cocktails ' * 5,
          ingredientLibraryId: cocktailsPantry.id,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byIcon(LuiIcons.caretUpDown).hitTestable(), findsOneWidget);
    });

    testWidgets('lists every library and marks the active one', (tester) async {
      await pumpSwitcher(tester);

      await tester.tap(find.text('Cocktails'));
      await tester.pumpAndSettle();

      expect(find.text('Coffee'), findsOneWidget);

      final activeItem = find.ancestor(
        of: find.byIcon(LuiIcons.check),
        matching: find.byType(FItem),
      );
      expect(activeItem, findsOneWidget);
      expect(
        find.descendant(of: activeItem, matching: find.text('Cocktails')),
        findsOneWidget,
      );
    });

    testWidgets('dispatches RecipesLibrarySelected for another library', (
      tester,
    ) async {
      await pumpSwitcher(tester);

      await tester.tap(find.text('Cocktails'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Coffee'));
      await tester.pumpAndSettle();

      verify(() => recipesBloc.add(RecipesLibrarySelected(coffeeLibrary.id)))
          .called(1);
    });

    testWidgets('closes the popover and opens the libraries screen from the '
        'manage item', (tester) async {
      await pumpSwitcher(tester);

      await tester.tap(find.text('Cocktails'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Manage libraries…'));
      await tester.pumpAndSettle();

      verify(() => goRouter.go(const LibrariesRoute().location)).called(1);
      expect(find.text('Manage libraries…'), findsNothing);
    });
  });
}
