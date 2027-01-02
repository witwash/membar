import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../../helpers/contrast.dart';
import '../../../helpers/nonlinear_text_scaler.dart';
import '../../../helpers/pump_lui.dart';

void main() {
  group(LuiAvatar, () {
    const subject = LuiAvatar(initials: 'MK', semanticLabel: 'Mara K.');

    testWidgets('shows the initials but reads the name', (tester) async {
      await tester.pumpLui(subject);

      expect(find.text('MK'), findsOneWidget);
      expect(find.bySemanticsLabel('Mara K.'), findsOneWidget);
      expect(find.bySemanticsLabel('MK'), findsNothing);
    });

    testWidgets('grows with the text scale', (tester) async {
      await tester.pumpLui(subject);
      expect(
        tester.getSize(find.byType(LuiAvatar)),
        equals(const Size.square(46)),
      );

      await tester.pumpLui(subject, textScale: 2);
      expect(
        tester.getSize(find.byType(LuiAvatar)),
        equals(const Size.square(92)),
      );
    });

    testWidgets('grows as much as small text when scaling is not linear', (
      tester,
    ) async {
      await tester.pumpLui(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const NonlinearTextScaler()),
            child: subject,
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(LuiAvatar)),
        equals(const Size.square(92)),
      );
    });

    for (final MapEntry(key: themeName, value: theme) in luiThemes.entries) {
      testWidgets('has readable initials in $themeName', (tester) async {
        await tester.pumpLui(subject, theme: theme);

        final text = tester.widget<Text>(find.text('MK')).style!.color!;
        expect(contrast(text, theme.colors.track), greaterThanOrEqualTo(4.5));
      });
    }
  });
}
