import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../../helpers/pump_lui.dart';

void main() {
  group(LuiSpinner, () {
    testWidgets('announces its busy label', (tester) async {
      await tester.pumpLui(const LuiSpinner(busyLabel: 'Loading'));

      expect(
        tester.getSemantics(find.bySemanticsLabel('Loading')),
        isSemantics(
          label: 'Loading',
          role: SemanticsRole.loadingSpinner,
          isLiveRegion: true,
        ),
      );
    });

    testWidgets('draws the accent mark of the theme', (tester) async {
      await tester.pumpLui(
        const LuiSpinner(busyLabel: 'Loading'),
        theme: const LuiThemeData.light(),
      );

      expect(
        find.byType(LuiSpinner),
        paints..arc(color: LuiColors.light.accentMark),
      );
    });

    testWidgets('stands still when animations are off', (tester) async {
      await tester.pumpLui(
        const LuiSpinner(busyLabel: 'Loading'),
        disableAnimations: true,
      );

      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
