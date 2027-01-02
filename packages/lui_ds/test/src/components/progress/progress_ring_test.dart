import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../../helpers/nonlinear_text_scaler.dart';
import '../../../helpers/pump_lui.dart';

void main() {
  group(LuiProgressRing, () {
    Widget buildSubject({double value = 0.8}) => LuiProgressRing(
      value: value,
      semanticLabel: 'Score, 8 of 10',
      child: const Text('80%'),
    );

    final ring = find.byType(LuiProgressRing);

    testWidgets('announces its label and value, and not its child', (
      tester,
    ) async {
      await tester.pumpLui(buildSubject());

      expect(
        tester.getSemantics(find.bySemanticsLabel('Score, 8 of 10')),
        isSemantics(
          label: 'Score, 8 of 10',
          value: '80%',
          role: SemanticsRole.progressBar,
        ),
      );
      expect(find.bySemanticsLabel('80%'), findsNothing);
    });

    testWidgets('fills clockwise from the top over the track', (tester) async {
      await tester.pumpLui(buildSubject(value: 0.25));

      expect(
        ring,
        paints
          ..circle(color: LuiColors.dark.track)
          ..arc(
            color: LuiColors.dark.accentMark,
            startAngle: -math.pi / 2,
            sweepAngle: math.pi / 2,
          ),
      );
    });

    testWidgets('repaints when the value or the theme changes', (tester) async {
      await tester.pumpLui(buildSubject(value: 0.25));

      await tester.pumpLui(buildSubject(value: 0.5));
      expect(
        ring,
        paints
          ..circle()
          ..arc(sweepAngle: math.pi),
      );

      await tester.pumpLui(
        buildSubject(value: 0.5),
        theme: const LuiThemeData.light(),
      );
      expect(
        ring,
        paints
          ..circle(color: LuiColors.light.track)
          ..arc(color: LuiColors.light.accentMark),
      );
    });

    testWidgets('grows with the text scale', (tester) async {
      await tester.pumpLui(buildSubject());
      expect(tester.getSize(ring), equals(const Size.square(104)));

      await tester.pumpLui(buildSubject(), textScale: 2);
      expect(tester.getSize(ring), equals(const Size.square(208)));
    });

    testWidgets('grows as much as small text when scaling is not linear', (
      tester,
    ) async {
      await tester.pumpLui(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const NonlinearTextScaler()),
            child: buildSubject(),
          ),
        ),
      );

      expect(tester.getSize(ring), equals(const Size.square(208)));
    });

    test('rejects a value outside 0 to 1', () {
      expect(() => buildSubject(value: -0.1), throwsAssertionError);
      expect(() => buildSubject(value: 1.1), throwsAssertionError);
    });
  });
}
