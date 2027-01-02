import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:recipes_repository/recipes_repository.dart';

import '../../helpers/helpers.dart';

void main() {
  group('RecipeTile', () {
    // A tile sizes itself to its content, so it needs a parent that hands it
    // loose constraints the way the list does.
    Future<void> pumpTile(WidgetTester tester, Widget tile) =>
        tester.pumpApp(Align(alignment: Alignment.topCenter, child: tile));

    testWidgets('renders the name, tags and image slot', (tester) async {
      await pumpTile(
        tester,
        RecipeTile(
          recipe: Recipe(
            libraryId: cocktailsLibrary.id,
            name: 'Negroni',
            tags: const ['Bitter', 'Stirred'],
          ),
          onPress: () {},
        ),
      );

      expect(find.text('Negroni'), findsOneWidget);
      expect(find.text('Bitter · Stirred'), findsOneWidget);
      expect(find.byType(RecipePlaceholderImage), findsOneWidget);
    });

    group('with a photo', () {
      final negroni = Recipe(libraryId: cocktailsLibrary.id, name: 'Negroni');
      final daiquiri = Recipe(libraryId: cocktailsLibrary.id, name: 'Daiquiri');
      late List<String> presses;

      setUp(() => presses = []);

      RecipeTile tile(Recipe recipe) => RecipeTile(
        recipe: recipe,
        imagePath: '/support/images/${recipe.name}.jpg',
        onPress: () => presses.add(recipe.name),
      );

      Future<void> pumpGroup(WidgetTester tester) => tester.pumpApp(
        Column(
          children: [
            Expanded(
              child: FTileGroup.builder(
                count: 2,
                tileBuilder: (context, index) =>
                    tile(index == 0 ? negroni : daiquiri),
              ),
            ),
          ],
        ),
      );

      String? focusedName() => FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<RecipeTile>()
          ?.recipe
          .name;

      testWidgets('renders the photo in place of the placeholder', (
        tester,
      ) async {
        await pumpTile(tester, tile(negroni));

        final image = tester.widget<RecipeImage>(find.byType(RecipeImage));
        expect(image.path, '/support/images/Negroni.jpg');
        expect(find.byType(RecipePlaceholderImage), findsNothing);
      });

      testWidgets('reads as the name alone, without the photo', (tester) async {
        await pumpTile(tester, tile(negroni));

        expect(find.bySemanticsLabel(RegExp('Photo of')), findsNothing);
        expect(find.bySemanticsLabel(RegExp('No photo yet')), findsNothing);
      });

      testWidgets('inside a tile group, tapping the photo opens the recipe', (
        tester,
      ) async {
        await pumpGroup(tester);

        final photo = find.descendant(
          of: find.ancestor(
            of: find.text('Daiquiri'),
            matching: find.byType(FTile),
          ),
          matching: find.byType(RecipeImage),
        );
        await tester.tapAt(tester.getCenter(photo));
        await tester.pumpAndSettle();

        expect(presses, ['Daiquiri']);
      });

      testWidgets('inside a tile group, Tab moves tile to tile', (
        tester,
      ) async {
        await pumpGroup(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(focusedName(), 'Negroni');

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(focusedName(), 'Daiquiri');
      });
    });

    testWidgets('renders no subtitle when the recipe has no tags', (
      tester,
    ) async {
      await pumpTile(
        tester,
        RecipeTile(
          recipe: Recipe(libraryId: cocktailsLibrary.id, name: 'Daiquiri'),
          onPress: () {},
        ),
      );

      expect(find.text('Daiquiri'), findsOneWidget);
      expect(find.textContaining('·'), findsNothing);
    });

    testWidgets('renders no badge by default', (tester) async {
      await pumpTile(
        tester,
        RecipeTile(
          recipe: Recipe(libraryId: cocktailsLibrary.id, name: 'Daiquiri'),
          onPress: () {},
        ),
      );

      expect(find.text('Needs practice'), findsNothing);
    });

    testWidgets('reads a problematic recipe as needing practice', (
      tester,
    ) async {
      await pumpTile(
        tester,
        RecipeTile(
          recipe: Recipe(libraryId: cocktailsLibrary.id, name: 'Daiquiri'),
          onPress: () {},
          problematic: true,
        ),
      );

      final label = tester.l10n.recipeProblematicBadge;
      expect(
        find.bySemanticsLabel(RegExp('Daiquiri.*$label', dotAll: true)),
        findsOneWidget,
      );
      expect(
        tester.widget<LuiTag>(find.widgetWithText(LuiTag, label)).variant,
        equals(LuiTagVariant.accent),
      );
    });

    testWidgets('calls onPress when tapped', (tester) async {
      var pressed = 0;

      await pumpTile(
        tester,
        RecipeTile(
          recipe: Recipe(libraryId: cocktailsLibrary.id, name: 'Daiquiri'),
          onPress: () => pressed++,
        ),
      );

      await tester.tap(find.text('Daiquiri'));
      await tester.pumpAndSettle();

      expect(pressed, 1);
    });
  });
}
