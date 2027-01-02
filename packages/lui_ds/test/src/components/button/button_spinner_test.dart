import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds/src/components/button/button_spinner.dart';

import '../../../helpers/pump_lui.dart';

void main() {
  group(ButtonSpinner, () {
    Widget buildSubject({Color? color}) =>
        ButtonSpinner(color: color ?? LuiColors.dark.accentText, dimension: 18);

    double turns(WidgetTester tester) => tester
        .widget<RotationTransition>(find.byType(RotationTransition))
        .turns
        .value;

    testWidgets('keeps turning while animations are enabled', (tester) async {
      await tester.pumpLui(buildSubject());
      final before = turns(tester);

      await tester.pump(const Duration(milliseconds: 300));

      expect(turns(tester), isNot(before));
    });

    testWidgets('stops when animations are turned off', (tester) async {
      await tester.pumpLui(buildSubject());
      await tester.pump(const Duration(milliseconds: 300));

      await tester.pumpLui(buildSubject(), disableAnimations: true);

      expect(turns(tester), equals(0));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('turns again when animations are turned back on', (
      tester,
    ) async {
      await tester.pumpLui(buildSubject(), disableAnimations: true);

      await tester.pumpLui(buildSubject());
      await tester.pump(const Duration(milliseconds: 300));

      expect(turns(tester), greaterThan(0));
    });

    testWidgets('stands still under reduced motion', (tester) async {
      await tester.pumpLui(buildSubject(), reduceMotion: true);

      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('repaints in a new color', (tester) async {
      await tester.pumpLui(buildSubject(), disableAnimations: true);
      await tester.pumpLui(
        buildSubject(color: LuiColors.dark.dangerText),
        disableAnimations: true,
      );

      expect(
        find.byType(ButtonSpinner),
        paints..arc(color: LuiColors.dark.dangerText),
      );
    });
  });
}
