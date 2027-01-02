import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/ui/ui.dart';

import '../helpers/helpers.dart';

void main() {
  group(TileIconButton, () {
    late List<String> presses;

    setUp(() => presses = []);

    /// The button as the action of a tile in a group, where forui would
    /// otherwise give its presses to the tile.
    Future<void> pumpTile(WidgetTester tester, {bool enabled = true}) =>
        tester.pumpApp(
          FTileGroup(
            children: [
              FTile(
                title: const Text('Gin'),
                suffix: TileIconButton(
                  icon: LuiIcons.trash,
                  semanticLabel: 'Delete Gin',
                  onPressed: enabled ? () => presses.add('delete') : null,
                ),
                onPress: () => presses.add('tile'),
              ),
            ],
          ),
        );

    final button = find.byType(TileIconButton);

    testWidgets('answers a tap once, without pressing the tile', (
      tester,
    ) async {
      await pumpTile(tester);

      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(presses, equals(['delete']));
    });

    testWidgets('answers a slow press once, without pressing the tile', (
      tester,
    ) async {
      await pumpTile(tester);

      await tester.longPress(button);
      await tester.pumpAndSettle();

      expect(presses, equals(['delete']));
    });

    testWidgets('leaves the rest of the tile to the tile', (tester) async {
      await pumpTile(tester);

      await tester.tap(find.text('Gin'));
      await tester.pumpAndSettle();

      expect(presses, equals(['tile']));
    });

    testWidgets('is one Tab stop', (tester) async {
      await pumpTile(tester);

      // The tile, the button, then back round to the tile.
      for (var stop = 0; stop < 3; stop++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
      }

      expect(presses, equals(['tile', 'delete', 'tile']));
    });

    testWidgets('leaves a press to the tile while disabled', (tester) async {
      await pumpTile(tester, enabled: false);

      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(presses, equals(['tile']));
    });

    testWidgets('is announced as one button', (tester) async {
      await pumpTile(tester);

      expect(find.bySemanticsLabel('Delete Gin'), findsOneWidget);
      expect(tester.isButtonEnabled('Delete Gin'), isTrue);
    });

    testWidgets('is announced as disabled without a callback', (tester) async {
      await pumpTile(tester, enabled: false);

      expect(tester.isButtonEnabled('Delete Gin'), isFalse);
    });
  });
}
