import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../../helpers/contrast.dart';
import '../../../helpers/pump_lui.dart';

void main() {
  group(LuiIconButton, () {
    Widget buildSubject({
      VoidCallback? onPressed,
      bool enabled = true,
      WidgetStatesController? statesController,
    }) => LuiIconButton(
      icon: LuiIcons.trash,
      semanticLabel: 'Delete Negroni',
      onPressed: enabled ? onPressed ?? () {} : null,
      statesController: statesController,
    );

    final subject = find.byType(LuiIconButton);
    final visual = find.descendant(
      of: subject,
      matching: find.byType(Container),
    );

    Color? fill(WidgetTester tester) =>
        (tester.widget<Container>(visual).decoration! as BoxDecoration).color;

    testWidgets('draws 36dp in a 48dp hit area', (tester) async {
      var presses = 0;
      await tester.pumpLui(buildSubject(onPressed: () => presses++));

      expect(tester.getSize(visual), equals(const Size(36, 36)));
      expect(tester.getSize(subject), equals(const Size(48, 48)));
      await tester.tapAt(tester.getTopLeft(subject) + const Offset(1, 1));
      expect(presses, equals(1));
    });

    testWidgets('stays 36dp in a parent that stretches it', (tester) async {
      await tester.pumpLui(SizedBox(width: 200, child: buildSubject()));

      expect(tester.getSize(visual), equals(const Size(36, 36)));
    });

    testWidgets('activates from the keyboard with a focus ring', (
      tester,
    ) async {
      tester.useKeyboardHighlight();
      var presses = 0;
      await tester.pumpLui(buildSubject(onPressed: () => presses++));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(presses, equals(1));
      expect(
        tester.widget<LuiFocusRing>(find.byType(LuiFocusRing)).visible,
        isTrue,
      );
    });

    testWidgets('is washed when hovered, and more when pressed', (
      tester,
    ) async {
      final controller = WidgetStatesController();
      addTearDown(controller.dispose);
      await tester.pumpLui(buildSubject(statesController: controller));
      expect(fill(tester), isNull);

      controller.update(WidgetState.hovered, true);
      await tester.pump();
      final hovered = fill(tester)!;

      controller.update(WidgetState.pressed, true);
      await tester.pump();

      expect(fill(tester)!.a, greaterThan(hovered.a));
    });

    testWidgets('reads as a button with its label', (tester) async {
      await tester.pumpLui(buildSubject());

      expect(
        tester.getSemantics(find.byType(LuiInteractive)),
        isSemantics(
          label: 'Delete Negroni',
          isButton: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
    });

    for (final MapEntry(key: themeName, value: theme) in luiThemes.entries) {
      group('in $themeName', () {
        testWidgets('meets the tap target and label guidelines', (
          tester,
        ) async {
          await tester.pumpLui(buildSubject(), theme: theme);

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        });

        for (final state in [null, WidgetState.hovered, WidgetState.pressed]) {
          testWidgets('has a 3:1 icon when ${state?.name ?? 'at rest'}', (
            tester,
          ) async {
            final controller = WidgetStatesController({?state});
            addTearDown(controller.dispose);
            await tester.pumpLui(
              buildSubject(statesController: controller),
              theme: theme,
            );

            final icon = tester.widget<Icon>(find.byType(Icon)).color!;
            final wash = fill(tester);
            for (final ground in [
              theme.colors.background,
              theme.colors.surface,
              theme.colors.surfaceSunken,
            ]) {
              final behind = wash == null
                  ? ground
                  : Color.alphaBlend(wash, ground);
              expect(contrast(icon, behind), greaterThanOrEqualTo(3));
            }
          });
        }
      });
    }

    testWidgets('is dimmed and reads as disabled when onPressed is null', (
      tester,
    ) async {
      await tester.pumpLui(buildSubject(enabled: false));

      expect(
        tester.widget<Opacity>(find.byType(Opacity)).opacity,
        equals(0.45),
      );
      expect(
        tester.getSemantics(find.byType(LuiInteractive)),
        isSemantics(
          label: 'Delete Negroni',
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
    });
  });
}
