import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:recipes_repository/recipes_repository.dart';

import '../../helpers/helpers.dart';

class _MockRecipesBloc extends MockBloc<RecipesEvent, RecipesState>
    implements RecipesBloc;

void main() {
  group('RecipesLookup', () {
    late RecipesBloc recipesBloc;
    late StreamController<RecipesState> states;

    final loaded = RecipesState(
      status: RecipesStatus.success,
      libraries: [cocktailsLibrary],
      activeLibraryId: cocktailsLibrary.id,
    );

    setUp(() {
      recipesBloc = _MockRecipesBloc();
      states = StreamController<RecipesState>.broadcast();
      addTearDown(states.close);
    });

    /// Pushes a lookup of the library carrying [libraryId] over a bloc
    /// starting at [initial], rendering the library's name once resolved.
    Future<void> open(
      WidgetTester tester, {
      required RecipesState initial,
      String? libraryId,
    }) async {
      whenListen(recipesBloc, states.stream, initialState: initial);
      final id = libraryId ?? cocktailsLibrary.id;
      await tester.pumpApp(
        Builder(
          builder: (context) => LuiButton(
            label: 'Open',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => RecipesLookup<Library>(
                  resolve: (state) => state.libraryById(id),
                  builder: (_, library) => Text('Resolved ${library.name}'),
                ),
              ),
            ),
          ),
        ),
        recipesBloc: recipesBloc,
      );
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('builds on what it resolves once the bloc has loaded', (
      tester,
    ) async {
      await open(tester, initial: loaded);

      expect(find.text('Resolved Cocktails'), findsOneWidget);
    });

    for (final status in [RecipesStatus.initial, RecipesStatus.loading]) {
      testWidgets('shows progress and stays while the bloc is ${status.name}', (
        tester,
      ) async {
        await open(tester, initial: RecipesState(status: status));

        expect(find.byType(FProgress), findsOneWidget);
        expect(find.byType(RecipesLookup<Library>), findsOneWidget);
      });
    }

    testWidgets('resolves once the first snapshot arrives', (tester) async {
      await open(tester, initial: const RecipesState());

      states.add(loaded);
      await tester.pumpAndSettle();

      expect(find.text('Resolved Cocktails'), findsOneWidget);
    });

    testWidgets('builds the page once, whatever later states bring', (
      tester,
    ) async {
      var builds = 0;
      whenListen(recipesBloc, states.stream, initialState: loaded);
      await tester.pumpApp(
        RecipesLookup<Library>(
          resolve: (state) => state.libraryById(cocktailsLibrary.id),
          builder: (_, library) {
            builds++;
            return Text('Resolved ${library.name}');
          },
        ),
        recipesBloc: recipesBloc,
      );

      states
        ..add(loaded.copyWith(searchTerm: 'neg'))
        ..add(loaded.copyWith(searchTerm: 'negr'));
      await tester.pumpAndSettle();

      expect(builds, 1);
    });

    testWidgets('keeps what it resolved when a later state drops it', (
      tester,
    ) async {
      await open(tester, initial: loaded);

      states.add(loaded.copyWith(libraries: const []));
      await tester.pumpAndSettle();

      expect(find.text('Resolved Cocktails'), findsOneWidget);
      expect(inToast('That item no longer exists.'), findsNothing);
    });

    testWidgets('pops with a toast when nothing resolves', (tester) async {
      await open(tester, initial: loaded, libraryId: 'library-gone');
      await tester.pumpAndSettle();

      expect(find.byType(RecipesLookup<Library>), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      expect(inToast('That item no longer exists.'), findsOneWidget);
    });

    testWidgets('stays and says the load failed when the subscription failed', (
      tester,
    ) async {
      await open(
        tester,
        initial: const RecipesState(status: RecipesStatus.failure),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RecipesLookup<Library>), findsOneWidget);
      expect(find.text('Your recipes could not be loaded.'), findsOneWidget);
      expect(inToast('That item no longer exists.'), findsNothing);
    });

    testWidgets('resolves from the last snapshot when a later load failed', (
      tester,
    ) async {
      await open(
        tester,
        initial: loaded.copyWith(status: RecipesStatus.failure),
      );

      expect(find.text('Resolved Cocktails'), findsOneWidget);
    });

    testWidgets('pops with a toast when the first snapshot lacks the id', (
      tester,
    ) async {
      await open(
        tester,
        initial: const RecipesState(),
        libraryId: 'library-gone',
      );

      states.add(loaded);
      await tester.pumpAndSettle();

      expect(find.byType(RecipesLookup<Library>), findsNothing);
      expect(inToast('That item no longer exists.'), findsOneWidget);
    });
  });
}
