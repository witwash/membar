import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../../helpers/pump_lui.dart';

void main() {
  group(LuiCard, () {
    const child = SizedBox.square(dimension: 100, key: ValueKey('child'));

    BoxDecoration decoration(WidgetTester tester) =>
        tester.widget<Container>(find.byType(Container)).decoration!
            as BoxDecoration;

    testWidgets('pads its child', (tester) async {
      await tester.pumpLui(const LuiCard(child: child));

      expect(
        tester.getSize(find.byType(LuiCard)),
        equals(const Size.square(132)),
      );
    });

    testWidgets('lets its child reach the edge with zero padding', (
      tester,
    ) async {
      await tester.pumpLui(
        const LuiCard(padding: EdgeInsets.zero, child: child),
      );

      expect(
        tester.getRect(find.byKey(const ValueKey('child'))),
        equals(tester.getRect(find.byType(LuiCard))),
      );
    });

    for (final MapEntry(key: themeName, value: theme) in luiThemes.entries) {
      testWidgets('is an opaque surface with a hairline in $themeName', (
        tester,
      ) async {
        await tester.pumpLui(const LuiCard(child: child), theme: theme);
        expect(decoration(tester).color, equals(theme.colors.surface));
        expect(decoration(tester).boxShadow, equals(theme.shadows.sm));

        await tester.pumpLui(
          const LuiCard(sunken: true, child: child),
          theme: theme,
        );
        expect(decoration(tester).color, equals(theme.colors.surfaceSunken));
      });
    }
  });
}
