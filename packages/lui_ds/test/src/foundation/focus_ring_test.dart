import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../helpers/pump_lui.dart';

void main() {
  group(LuiFocusRing, () {
    Widget buildSubject({required bool visible}) => LuiFocusRing(
      visible: visible,
      borderRadius: 8,
      child: const SizedBox.square(dimension: 40),
    );

    testWidgets('paints a 2dp ring 2dp outside the child', (tester) async {
      await tester.pumpLui(buildSubject(visible: true));

      expect(
        find.byType(LuiFocusRing),
        paints..drrect(
          outer: RRect.fromLTRBR(-4, -4, 44, 44, const Radius.circular(12)),
          inner: RRect.fromLTRBR(-2, -2, 42, 42, const Radius.circular(10)),
          color: LuiColors.dark.focusRing,
        ),
      );
    });

    testWidgets('paints nothing while not visible', (tester) async {
      await tester.pumpLui(buildSubject(visible: false));

      expect(find.byType(LuiFocusRing), paintsNothing);
    });

    testWidgets('takes no space', (tester) async {
      await tester.pumpLui(buildSubject(visible: true));

      expect(
        tester.getSize(find.byType(LuiFocusRing)),
        equals(const Size(40, 40)),
      );
    });
  });
}
