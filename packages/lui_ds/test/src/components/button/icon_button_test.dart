import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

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

      expect(tester.getSize(visual), const Size(36, 36));
      expect(tester.getSize(subject), const Size(48, 48));
      await tester.tapAt(tester.getTopLeft(subject) + const Offset(1, 1));
      expect(presses, 1);
    });

    testWidgets('stays 36dp in a parent that stretches it', (tester) async {
      await tester.pumpLui(SizedBox(width: 200, child: buildSubject()));

      expect(tester.getSize(visual), const Size(36, 36));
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

      expect(presses, 1);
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
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });

    testWidgets('a disabled button is dimmed and reads as disabled', (
      tester,
    ) async {
      await tester.pumpLui(buildSubject(enabled: false));

      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.45);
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
