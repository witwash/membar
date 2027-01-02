import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/src/components/text_field/selection_handles.dart';

import '../../../helpers/contrast.dart';
import '../../../helpers/pump_lui.dart';

void main() {
  group(SelectionHandles, () {
    final controls = SelectionHandles();
    const lineHeight = 20.0;

    Widget buildSubject(TextSelectionHandleType type, {VoidCallback? onTap}) =>
        Builder(
          builder: (context) =>
              controls.buildHandle(context, type, lineHeight, onTap),
        );

    BorderRadius corners(WidgetTester tester) {
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(GestureDetector),
          matching: find.byType(DecoratedBox),
        ),
      );
      return (box.decoration as BoxDecoration).borderRadius! as BorderRadius;
    }

    test('sizes and anchors a handle by its pointed corner', () {
      const dimension = SelectionHandles.dimension;

      expect(
        controls.getHandleSize(lineHeight),
        equals(const Size.square(dimension)),
      );
      expect(
        controls.getHandleAnchor(TextSelectionHandleType.left, lineHeight),
        equals(const Offset(dimension, 0)),
      );
      expect(
        controls.getHandleAnchor(TextSelectionHandleType.right, lineHeight),
        equals(Offset.zero),
      );
      expect(
        controls
            .getHandleAnchor(TextSelectionHandleType.collapsed, lineHeight)
            .dx,
        equals(dimension / 2),
      );
    });

    testWidgets('points the start handle right and the end handle left', (
      tester,
    ) async {
      await tester.pumpLui(buildSubject(TextSelectionHandleType.left));
      expect(corners(tester).topRight, equals(Radius.zero));
      expect(corners(tester).topLeft, isNot(Radius.zero));

      await tester.pumpLui(buildSubject(TextSelectionHandleType.right));
      expect(corners(tester).topLeft, equals(Radius.zero));
      expect(corners(tester).topRight, isNot(Radius.zero));
    });

    testWidgets('reports a tap on the caret handle', (tester) async {
      var taps = 0;
      await tester.pumpLui(
        buildSubject(TextSelectionHandleType.collapsed, onTap: () => taps++),
      );

      await tester.tap(find.byType(GestureDetector));

      expect(taps, equals(1));
    });

    for (final MapEntry(key: name, value: theme) in luiThemes.entries) {
      testWidgets('stands out from a field in the $name theme', (tester) async {
        await tester.pumpLui(
          buildSubject(TextSelectionHandleType.right),
          theme: theme,
        );

        final box = tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byType(GestureDetector),
            matching: find.byType(DecoratedBox),
          ),
        );
        expect(
          contrast(
            (box.decoration as BoxDecoration).color!,
            theme.colors.surface,
          ),
          greaterThanOrEqualTo(3),
        );
      });
    }
  });
}
