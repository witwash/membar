import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../../helpers/contrast.dart';
import '../../../helpers/pump_lui.dart';

void main() {
  group(LuiTag, () {
    BoxDecoration decoration(WidgetTester tester) =>
        tester
                .widget<Container>(
                  find.descendant(
                    of: find.byType(LuiTag),
                    matching: find.byType(Container),
                  ),
                )
                .decoration!
            as BoxDecoration;

    testWidgets('reads its label once, as plain text', (tester) async {
      await tester.pumpLui(const LuiTag(label: 'Rocks'));

      expect(
        tester.getSemantics(find.bySemanticsLabel('Rocks')),
        isSemantics(label: 'Rocks', isButton: false, hasTapAction: false),
      );
    });

    testWidgets('is the same size in every variant', (tester) async {
      final sizes = <Size>{};
      for (final variant in LuiTagVariant.values) {
        await tester.pumpLui(LuiTag(label: 'Rocks', variant: variant));
        sizes.add(tester.getSize(find.byType(LuiTag)));
      }

      expect(sizes, hasLength(1));
    });

    testWidgets('wraps a label too long for the screen', (tester) async {
      Future<double> heightOf(String label) async {
        await tester.pumpLui(
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 200),
              child: LuiTag(label: label),
            ),
          ),
          textScale: 2,
        );
        return tester.getSize(find.byType(LuiTag)).height;
      }

      final oneLine = await heightOf('Gin');

      expect(await heightOf('Stone fruit ' * 5), greaterThan(oneLine));
    });

    for (final MapEntry(key: themeName, value: theme) in luiThemes.entries) {
      final colors = theme.colors;
      for (final (variant, :foreground, :fill, :outlined) in [
        (
          LuiTagVariant.neutral,
          foreground: colors.textSecondary,
          fill: colors.track,
          outlined: false,
        ),
        (
          LuiTagVariant.accent,
          foreground: colors.accentText,
          fill: colors.accentTint,
          outlined: false,
        ),
        (
          LuiTagVariant.outline,
          foreground: colors.accentText,
          fill: null,
          outlined: true,
        ),
      ]) {
        testWidgets('${variant.name} is drawn in its own colors in '
            '$themeName', (tester) async {
          await tester.pumpLui(
            LuiTag(label: 'Rocks', variant: variant),
            theme: theme,
          );

          expect(
            tester.widget<Text>(find.text('Rocks')).style!.color,
            equals(foreground),
          );
          expect(decoration(tester).color, equals(fill));
          expect(
            (decoration(tester).border as Border?)?.top.color,
            equals(outlined ? colors.accentBorder : null),
          );
        });
      }

      for (final variant in LuiTagVariant.values) {
        testWidgets('${variant.name} is readable on every surface in '
            '$themeName', (tester) async {
          await tester.pumpLui(
            LuiTag(label: 'Rocks', variant: variant),
            theme: theme,
          );

          final text = tester.widget<Text>(find.text('Rocks')).style!.color!;
          final fill = decoration(tester).color;
          for (final ground in [
            theme.colors.background,
            theme.colors.surface,
            theme.colors.surfaceSunken,
          ]) {
            final behind = fill == null
                ? ground
                : Color.alphaBlend(fill, ground);
            expect(contrast(text, behind), greaterThanOrEqualTo(4.5));
          }
        });
      }
    }
  });
}
