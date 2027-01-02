import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds/src/components/text_field/selection_handles.dart';
import 'package:lui_ds/src/components/text_field/selection_menu.dart';

import '../../../helpers/contrast.dart';
import '../../../helpers/pump_lui.dart';

void main() {
  group(SelectionMenu, () {
    Widget buildSubject({
      List<ContextMenuButtonItem>? items,
      Offset above = const Offset(400, 300),
      Offset? below = const Offset(400, 320),
    }) => SizedBox.expand(
      child: SelectionMenu(
        anchors: TextSelectionToolbarAnchors(
          primaryAnchor: above,
          secondaryAnchor: below,
        ),
        items:
            items ??
            [
              ContextMenuButtonItem(
                kind: ContextMenuButtonKind.copy,
                onPressed: () {},
              ),
            ],
      ),
    );

    final surface = find
        .descendant(
          of: find.byType(SelectionMenu),
          matching: find.byType(DecoratedBox),
        )
        .first;

    testWidgets('labels every action Flutter offers a text field', (
      tester,
    ) async {
      const labels = {
        ContextMenuButtonKind.cut: 'Cut',
        ContextMenuButtonKind.copy: 'Copy',
        ContextMenuButtonKind.paste: 'Paste',
        ContextMenuButtonKind.selectAll: 'Select all',
        ContextMenuButtonKind.lookUp: 'Look Up',
        ContextMenuButtonKind.searchWeb: 'Search Web',
        ContextMenuButtonKind.share: 'Share',
      };
      final pressed = <ContextMenuButtonKind>[];
      await tester.pumpLui(
        buildSubject(
          items: [
            for (final kind in labels.keys)
              ContextMenuButtonItem(
                kind: kind,
                onPressed: () => pressed.add(kind),
              ),
          ],
        ),
      );

      for (final label in labels.values) {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
      }

      expect(pressed, equals(labels.keys));
    });

    testWidgets("uses an action's own label", (tester) async {
      await tester.pumpLui(
        buildSubject(
          items: [ContextMenuButtonItem(label: 'Translate', onPressed: () {})],
        ),
      );

      expect(find.text('Translate'), findsOneWidget);
    });

    testWidgets('draws nothing when no action has a label', (tester) async {
      await tester.pumpLui(
        buildSubject(
          items: [
            ContextMenuButtonItem(
              kind: ContextMenuButtonKind.liveTextInput,
              onPressed: () {},
            ),
          ],
        ),
      );

      expect(find.byType(LuiInteractive), findsNothing);
    });

    testWidgets('sits above the selection when there is room', (tester) async {
      await tester.pumpLui(buildSubject());

      expect(tester.getRect(surface).bottom, lessThan(300));
      expect(tester.getCenter(surface).dx, equals(400));
    });

    testWidgets('sits below the handles when there is no room above', (
      tester,
    ) async {
      await tester.pumpLui(
        buildSubject(
          above: const Offset(400, 20),
          below: const Offset(400, 40),
        ),
      );

      expect(
        tester.getRect(surface).top,
        greaterThanOrEqualTo(40 + SelectionHandles.dimension),
      );
    });

    testWidgets('falls back to its one anchor when there is no room above', (
      tester,
    ) async {
      await tester.pumpLui(
        buildSubject(above: const Offset(400, 20), below: null),
      );

      expect(tester.getRect(surface).top, greaterThan(20));
    });

    testWidgets('scrolls sideways when its actions are too wide', (
      tester,
    ) async {
      await tester.pumpLui(
        buildSubject(
          items: [
            for (var i = 0; i < 12; i++)
              ContextMenuButtonItem(label: 'Long action $i', onPressed: () {}),
          ],
        ),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      expect(tester.getRect(surface).width, lessThan(800));
      await tester.ensureVisible(find.text('Long action 11'));
      await tester.pumpAndSettle();
      expect(find.text('Long action 11').hitTestable(), findsOneWidget);
    });

    testWidgets('announces actions as buttons with a 48dp target', (
      tester,
    ) async {
      await tester.pumpLui(buildSubject());

      expect(
        tester.getSemantics(find.text('Copy')),
        isSemantics(label: 'Copy', isButton: true, hasTapAction: true),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });

    for (final MapEntry(key: name, value: theme) in luiThemes.entries) {
      testWidgets('keeps a pressed action readable in the $name theme', (
        tester,
      ) async {
        await tester.pumpLui(buildSubject(), theme: theme);
        final action = find.descendant(
          of: find.byType(LuiInteractive),
          matching: find.byType(Container),
        );
        Color? wash() => tester.widget<Container>(action).color;
        expect(wash(), isNull);

        final press = await tester.press(find.text('Copy'));
        await tester.pump();

        expect(
          contrast(
            theme.colors.text,
            Color.alphaBlend(wash()!, theme.colors.surface),
          ),
          greaterThanOrEqualTo(4.5),
        );
        await press.up();
      });
    }

    testWidgets('washes a hovered action', (tester) async {
      tester.useKeyboardHighlight();
      await tester.pumpLui(buildSubject());
      final action = find.descendant(
        of: find.byType(LuiInteractive),
        matching: find.byType(Container),
      );

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Copy')));
      await tester.pump();

      expect(tester.widget<Container>(action).color, isNotNull);
    });
  });
}
