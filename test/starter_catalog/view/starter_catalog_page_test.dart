import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/starter_catalog/starter_catalog.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recipes_repository/recipes_repository.dart';
import 'package:starter_recipes_repository/starter_recipes_repository.dart';

import '../../helpers/helpers.dart';

class _MockRecipesBloc extends MockBloc<RecipesEvent, RecipesState>
    implements RecipesBloc;

class _MockStarterRecipesRepository extends Mock
    implements StarterRecipesRepository;

void main() {
  group('StarterCatalogPage', () {
    late RecipesBloc recipesBloc;
    late StarterRecipesRepository repository;

    final blank = Library(
      id: 'library-blank',
      name: 'Blank',
      ingredientLibraryId: cocktailsPantry.id,
    );

    final loaded = RecipesState(
      status: RecipesStatus.success,
      libraries: [cocktailsLibrary, coffeeLibrary, blank],
      activeLibraryId: cocktailsLibrary.id,
    );

    setUp(() {
      recipesBloc = _MockRecipesBloc();
      repository = _MockStarterRecipesRepository();
      when(() => recipesBloc.state).thenReturn(loaded);
      when(
        () => repository.load(any()),
      ).thenAnswer((_) async => const StarterSet(ingredients: [], recipes: []));
    });

    setUpAll(() => registerFallbackValue(LibraryTemplate.cocktails));

    Future<void> openCatalog(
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
                builder: (_) => StarterCatalogPage(libraryId: libraryId),
              ),
            ),
          ),
        ),
        recipesBloc: recipesBloc,
        starterRecipesRepository: repository,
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

    testWidgets("offers the library's own template", (tester) async {
      await openCatalog(tester, libraryId: coffeeLibrary.id);

      final view = tester.widget<StarterCatalogView>(
        find.byType(StarterCatalogView),
      );
      expect(view.library, coffeeLibrary);
      expect(view.template, LibraryTemplate.coffee);
      verify(() => repository.load(LibraryTemplate.coffee)).called(1);
    });

    testWidgets('pops with a toast when the library is gone', (tester) async {
      await openCatalog(tester, libraryId: 'library-gone');

      expect(find.byType(StarterCatalogPage), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      expect(inToast('That item no longer exists.'), findsOneWidget);
    });

    testWidgets('pops with a toast when the library has no template', (
      tester,
    ) async {
      await openCatalog(tester, libraryId: blank.id);

      expect(find.byType(StarterCatalogPage), findsNothing);
      expect(inToast('That item no longer exists.'), findsOneWidget);
      verifyNever(() => repository.load(any()));
    });

    testWidgets('waits for the libraries to load before resolving', (
      tester,
    ) async {
      when(() => recipesBloc.state).thenReturn(const RecipesState());
      await openCatalog(tester, libraryId: coffeeLibrary.id, settle: false);

      expect(find.byType(StarterCatalogPage), findsOneWidget);
      expect(find.byType(FProgress), findsOneWidget);
      expect(find.byType(StarterCatalogView), findsNothing);
      expect(inToast('That item no longer exists.'), findsNothing);
    });
  });
}
