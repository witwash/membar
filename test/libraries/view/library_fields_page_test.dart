import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/libraries/libraries.dart';
import 'package:membar/recipes/recipes.dart';

import '../../helpers/helpers.dart';

class _MockRecipesBloc extends MockBloc<RecipesEvent, RecipesState>
    implements RecipesBloc;

void main() {
  group('LibraryFieldsPage', () {
    late RecipesBloc recipesBloc;

    final loaded = RecipesState(
      status: RecipesStatus.success,
      libraries: [cocktailsLibrary, coffeeLibrary],
      ingredientLibraries: [cocktailsPantry, coffeeShelf],
      activeLibraryId: cocktailsLibrary.id,
    );

    setUp(() {
      recipesBloc = _MockRecipesBloc();
      whenListen(
        recipesBloc,
        const Stream<RecipesState>.empty(),
        initialState: loaded,
      );
    });

    Future<void> openFields(
      WidgetTester tester, {
      required String libraryId,
      bool settle = true,
    }) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => LuiButton(
            label: 'Open',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LibraryFieldsPage(libraryId: libraryId),
              ),
            ),
          ),
        ),
        recipesBloc: recipesBloc,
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

    testWidgets('renders the view of its library under a pushed route', (
      tester,
    ) async {
      await openFields(tester, libraryId: coffeeLibrary.id);

      final view = tester.widget<LibraryFieldsView>(
        find.byType(LibraryFieldsView),
      );
      expect(view.libraryId, coffeeLibrary.id);
    });

    testWidgets('pops with a toast when the library is gone', (tester) async {
      await openFields(tester, libraryId: 'library-gone');

      expect(find.byType(LibraryFieldsPage), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      expect(inToast('That item no longer exists.'), findsOneWidget);
    });

    testWidgets('waits for the libraries to load before resolving', (
      tester,
    ) async {
      whenListen(
        recipesBloc,
        const Stream<RecipesState>.empty(),
        initialState: const RecipesState(),
      );
      await openFields(tester, libraryId: coffeeLibrary.id, settle: false);

      expect(find.byType(LibraryFieldsPage), findsOneWidget);
      expect(find.byType(FProgress), findsOneWidget);
      expect(find.byType(LibraryFieldsView), findsNothing);
      expect(inToast('That item no longer exists.'), findsNothing);
    });
  });
}
