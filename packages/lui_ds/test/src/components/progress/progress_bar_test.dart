import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../../helpers/contrast.dart';
import '../../../helpers/pump_lui.dart';

void main() {
  group(LuiProgressBar, () {
    Widget buildSubject({
      double value = 0.4,
      LuiProgressTone tone = LuiProgressTone.accent,
      TextDirection textDirection = TextDirection.ltr,
    }) => Directionality(
      textDirection: textDirection,
      child: SizedBox(
        width: 200,
        child: LuiProgressBar(
          value: value,
          semanticLabel: 'Summer menu',
          tone: tone,
        ),
      ),
    );

    final bar = find.byType(LuiProgressBar);
    final fill = find.descendant(
      of: find.byType(FractionallySizedBox),
      matching: find.byType(DecoratedBox),
    );

    Color fillColor(WidgetTester tester) =>
        (tester.widget<DecoratedBox>(fill).decoration as BoxDecoration).color!;

    testWidgets('announces its label and its value as a percentage', (
      tester,
    ) async {
      await tester.pumpLui(buildSubject(value: 0.424));

      expect(
        tester.getSemantics(find.bySemanticsLabel('Summer menu')),
        isSemantics(
          label: 'Summer menu',
          value: '42%',
          minValue: '0',
          maxValue: '100',
          role: SemanticsRole.progressBar,
        ),
      );
    });

    for (final (value, width) in [(0.0, 0.0), (0.4, 80.0), (1.0, 200.0)]) {
      testWidgets('fills $width of 200dp at $value', (tester) async {
        await tester.pumpLui(buildSubject(value: value));

        expect(tester.getSize(bar), equals(const Size(200, 5)));
        expect(tester.getSize(fill), equals(Size(width, 5)));
      });
    }

    testWidgets('fills from the reading start', (tester) async {
      await tester.pumpLui(buildSubject());
      expect(tester.getTopLeft(fill), equals(tester.getTopLeft(bar)));

      await tester.pumpLui(buildSubject(textDirection: TextDirection.rtl));
      expect(tester.getTopRight(fill), equals(tester.getTopRight(bar)));
    });

    test('rejects a value outside 0 to 1', () {
      expect(() => buildSubject(value: -0.1), throwsAssertionError);
      expect(() => buildSubject(value: 1.1), throwsAssertionError);
    });

    for (final MapEntry(key: themeName, value: theme) in luiThemes.entries) {
      for (final tone in LuiProgressTone.values) {
        testWidgets('${tone.name} stands out from the track in $themeName', (
          tester,
        ) async {
          await tester.pumpLui(buildSubject(tone: tone), theme: theme);

          final container = tester.widget<Container>(
            find.descendant(of: bar, matching: find.byType(Container)),
          );
          final track = (container.decoration! as BoxDecoration).color!;
          expect(
            fillColor(tester),
            equals(switch (tone) {
              LuiProgressTone.accent => theme.colors.accentMark,
              LuiProgressTone.success => theme.colors.success,
            }),
          );
          expect(contrast(fillColor(tester), track), greaterThanOrEqualTo(3));
        });
      }
    }
  });
}
