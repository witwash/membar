import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/libraries/libraries.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recipes_repository/recipes_repository.dart';

import '../../helpers/helpers.dart';

class _MockRecipesBloc extends MockBloc<RecipesEvent, RecipesState>
    implements RecipesBloc;

void main() {
  group('LibraryEditorSheet', () {
    late RecipesBloc recipesBloc;
    late StreamController<RecipesState> states;

    final initialState = RecipesState(
      status: RecipesStatus.success,
      libraries: [cocktailsLibrary, coffeeLibrary],
      ingredientLibraries: [cocktailsPantry, coffeeShelf],
      activeLibraryId: cocktailsLibrary.id,
    );

    // Template fields do not depend on the ingredient library they are made
    // for, so any id reads the same labels.
    const templates = LibraryTemplates();
    const anyIngredientLibraryId = 'ingredient-library-any';

    setUpAll(() => registerFallbackValue(const RecipesSubscriptionRequested()));

    setUp(() {
      recipesBloc = _MockRecipesBloc();
      states = StreamController<RecipesState>.broadcast();
      addTearDown(states.close);
      whenListen(recipesBloc, states.stream, initialState: initialState);
    });

    Future<void> openSheet(WidgetTester tester, {Library? library}) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => FButton(
            onPress: () => LibraryEditorSheet.show(context, library: library),
            child: const Text('Open'),
          ),
        ),
        recipesBloc: recipesBloc,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    final nameField = find.descendant(
      of: find.ancestor(
        of: find.text('Name'),
        matching: find.byType(FTextFormField),
      ),
      matching: find.byType(EditableText),
    );

    final templateSelect = find.byWidgetPredicate(
      (widget) => widget is FSelect,
    );

    Future<void> tap(WidgetTester tester, String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    Future<void> startFrom(WidgetTester tester, String template) async {
      await tester.tap(templateSelect);
      await tester.pumpAndSettle();
      await tap(tester, template);
    }

    RecipesLibrarySaved savedEvent() {
      final events = verify(() => recipesBloc.add(captureAny())).captured;
      return events.whereType<RecipesLibrarySaved>().single;
    }

    void expectNothingSaved() => verifyNever(
      () => recipesBloc.add(any(that: isA<RecipesLibrarySaved>())),
    );

    List<String> labelsOf(Library library) => [
      for (final field in library.fields) field.label,
    ];

    Future<void> emit(WidgetTester tester, RecipesMutationStatus status) async {
      states.add(
        initialState.copyWith(
          mutation: RecipesMutation.librarySaved,
          mutationStatus: status,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('marks its title as a heading', (tester) async {
      await openSheet(tester);

      expect(
        tester.getSemantics(find.text(tester.l10n.libraryEditorCreateTitle)),
        isSemantics(isHeader: true),
      );
    });

    group('create', () {
      testWidgets('starts with no name and the blank template', (tester) async {
        await openSheet(tester);

        expect(find.text('New library'), findsOneWidget);
        expect(tester.widget<EditableText>(nameField).controller.text, isEmpty);
        expect(
          find.descendant(of: templateSelect, matching: find.text('Blank')),
          findsOneWidget,
        );
      });

      testWidgets('keeps the name empty whatever template is chosen', (
        tester,
      ) async {
        await openSheet(tester);

        await startFrom(tester, 'Cocktails');

        expect(tester.widget<EditableText>(nameField).controller.text, isEmpty);
      });

      testWidgets('refuses a blank name', (tester) async {
        await openSheet(tester);

        await tester.enterText(nameField, ' ');
        await tap(tester, 'Create library');

        expect(find.text('Enter a name.'), findsOneWidget);
        expectNothingSaved();
      });

      testWidgets('refuses a name another library carries, ignoring case', (
        tester,
      ) async {
        await openSheet(tester);

        await tester.enterText(nameField, ' COFFEE ');
        await tap(tester, 'Create library');

        expect(
          find.text('Another library is already called Coffee.'),
          findsOneWidget,
        );
        expectNothingSaved();
      });

      testWidgets('refuses a name an ingredient library carries, ignoring '
          'case', (tester) async {
        await openSheet(tester);

        await tester.enterText(nameField, ' COFFEE SHELF ');
        await tap(tester, 'Create library');

        expect(
          find.text('An ingredient library is already called Coffee shelf.'),
          findsOneWidget,
        );
        expectNothingSaved();
      });

      testWidgets('creates a library with no fields from the blank template', (
        tester,
      ) async {
        await openSheet(tester);

        await tester.enterText(nameField, ' Tea ');
        await tap(tester, 'Create library');

        final event = savedEvent();
        expect(event.library.name, 'Tea');
        expect(event.library.fields, isEmpty);
        expect(event.library.template, isNull);
        expect(event.optionRenames, isEmpty);
        expect(
          initialState.libraries.map((library) => library.id),
          isNot(contains(event.library.id)),
        );
      });

      testWidgets('creates a new ingredient library of the same name', (
        tester,
      ) async {
        await openSheet(tester);

        await tester.enterText(nameField, ' Tea ');
        await tap(tester, 'Create library');

        final event = savedEvent();
        final ingredientLibrary = event.ingredientLibrary!;
        expect(ingredientLibrary.name, 'Tea');
        expect(event.library.ingredientLibraryId, ingredientLibrary.id);
        expect(
          initialState.ingredientLibraries.map((library) => library.id),
          isNot(contains(ingredientLibrary.id)),
        );
      });

      testWidgets("creates a library with the coffee template's fields and "
          'marker under the typed name', (tester) async {
        await openSheet(tester);

        await tester.enterText(nameField, 'Tea');
        await startFrom(tester, 'Coffee');
        await tap(tester, 'Create library');

        final library = savedEvent().library;
        expect(library.name, 'Tea');
        expect(library.template, LibraryTemplate.coffee);
        expect(
          labelsOf(library),
          labelsOf(
            templates.coffee(ingredientLibraryId: anyIngredientLibraryId),
          ),
        );
      });

      testWidgets("creates a library with the cocktails template's fields and "
          'marker under the typed name', (tester) async {
        await openSheet(tester);

        await tester.enterText(nameField, 'Mocktails');
        await startFrom(tester, 'Cocktails');
        await tap(tester, 'Create library');

        final library = savedEvent().library;
        expect(library.name, 'Mocktails');
        expect(library.template, LibraryTemplate.cocktails);
        expect(
          labelsOf(library),
          labelsOf(
            templates.cocktails(ingredientLibraryId: anyIngredientLibraryId),
          ),
        );
      });
    });

    group('rename', () {
      testWidgets('starts from the library as it is, offering no template', (
        tester,
      ) async {
        await openSheet(tester, library: cocktailsLibrary);

        expect(find.text('Rename library'), findsOneWidget);
        expect(
          tester.widget<EditableText>(nameField).controller.text,
          'Cocktails',
        );
        expect(templateSelect, findsNothing);
      });

      testWidgets('saves the new name under the same id, fields, template and '
          'ingredient library', (tester) async {
        await openSheet(tester, library: cocktailsLibrary);

        await tester.enterText(nameField, 'Drinks');
        await tap(tester, 'Save changes');

        expect(
          savedEvent(),
          RecipesLibrarySaved(
            Library(
              id: cocktailsLibrary.id,
              name: 'Drinks',
              ingredientLibraryId: cocktailsLibrary.ingredientLibraryId,
              fields: cocktailsLibrary.fields,
              template: LibraryTemplate.cocktails,
            ),
          ),
        );
      });

      testWidgets("accepts the library's own name", (tester) async {
        await openSheet(tester, library: cocktailsLibrary);

        await tester.enterText(nameField, 'COCKTAILS');
        await tap(tester, 'Save changes');

        expect(savedEvent().library.name, 'COCKTAILS');
      });

      testWidgets("accepts an ingredient library's name", (tester) async {
        await openSheet(tester, library: cocktailsLibrary);

        await tester.enterText(nameField, 'Coffee shelf');
        await tap(tester, 'Save changes');

        final event = savedEvent();
        expect(event.library.name, 'Coffee shelf');
        expect(event.ingredientLibrary, isNull);
      });

      testWidgets('refuses a rename onto another library', (tester) async {
        await openSheet(tester, library: cocktailsLibrary);

        await tester.enterText(nameField, 'coffee');
        await tap(tester, 'Save changes');

        expect(
          find.text('Another library is already called Coffee.'),
          findsOneWidget,
        );
        expectNothingSaved();
      });
    });

    group('save outcome', () {
      testWidgets('closes once the save succeeds', (tester) async {
        await openSheet(tester, library: cocktailsLibrary);

        await tap(tester, 'Save changes');
        await emit(tester, RecipesMutationStatus.loading);
        expect(find.byType(LibraryEditorSheet), findsOneWidget);
        await emit(tester, RecipesMutationStatus.success);

        expect(find.byType(LibraryEditorSheet), findsNothing);
      });

      testWidgets('disables saving while the save is in flight', (
        tester,
      ) async {
        await openSheet(tester, library: cocktailsLibrary);

        await tap(tester, 'Save changes');
        await emit(tester, RecipesMutationStatus.loading);

        final save = tester.widget<FButton>(
          find.ancestor(
            of: find.text('Save changes'),
            matching: find.byType(FButton),
          ),
        );
        expect(save.onPress, isNull);
      });

      testWidgets('ignores a success it did not start', (tester) async {
        await openSheet(tester, library: cocktailsLibrary);

        await emit(tester, RecipesMutationStatus.success);

        expect(find.byType(LibraryEditorSheet), findsOneWidget);
      });

      testWidgets('stays open with a banner and the typed values on failure', (
        tester,
      ) async {
        await openSheet(tester);

        await tester.enterText(nameField, 'Tea');
        await startFrom(tester, 'Coffee');
        await tap(tester, 'Create library');
        await emit(tester, RecipesMutationStatus.failure);

        expect(find.byType(LibraryEditorSheet), findsOneWidget);
        expect(find.text('Your library could not be saved.'), findsOneWidget);
        expect(find.text('Tea'), findsOneWidget);
        expect(
          find.descendant(of: templateSelect, matching: find.text('Coffee')),
          findsOneWidget,
        );
      });

      testWidgets('clears the banner when the save is retried', (tester) async {
        await openSheet(tester, library: cocktailsLibrary);
        await tap(tester, 'Save changes');
        await emit(tester, RecipesMutationStatus.failure);

        await tap(tester, 'Save changes');

        expect(find.text('Your library could not be saved.'), findsNothing);
      });
    });

    testWidgets('closes without saving when cancelled', (tester) async {
      await openSheet(tester);

      await tap(tester, 'Cancel');

      expect(find.byType(LibraryEditorSheet), findsNothing);
      expectNothingSaved();
    });

    testWidgets('disposes its controller when it closes', (tester) async {
      await openSheet(tester, library: cocktailsLibrary);

      await tap(tester, 'Cancel');

      expect(find.byType(LibraryEditorSheet), findsNothing);
    }, experimentalLeakTesting: LeakTesting.settings.withTrackedAll());

    testWidgets('re-provides the bloc to the sheet', (tester) async {
      await openSheet(tester);

      final context = tester.element(find.byType(LibraryEditorSheet));
      expect(context.read<RecipesBloc>(), same(recipesBloc));
    });
  });
}
