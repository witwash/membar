import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/src/components/text_field/selection_magnifier.dart';

import '../../../helpers/pump_lui.dart';

void main() {
  group(SelectionMagnifier, () {
    late ValueNotifier<MagnifierInfo> info;

    setUp(() => info = ValueNotifier(MagnifierInfo.empty));
    tearDown(() => info.dispose());

    /// A caret at [caret] on a line from x = 100 to x = 300.
    MagnifierInfo at(Offset caret, {double? finger}) => MagnifierInfo(
      globalGesturePosition: Offset(finger ?? caret.dx, caret.dy + 30),
      caretRect: Rect.fromLTWH(caret.dx, caret.dy, 2, 20),
      fieldBounds: const Rect.fromLTRB(80, 0, 400, 600),
      currentLineBoundaries: Rect.fromLTRB(100, caret.dy, 300, caret.dy + 20),
    );

    Future<void> pumpSubject(WidgetTester tester) => tester.pumpLui(
      SizedBox.expand(
        child: Stack(children: [SelectionMagnifier(info: info)]),
      ),
    );

    final loupe = find.byType(RawMagnifier);

    /// The point on the screen the loupe magnifies.
    Offset focus(WidgetTester tester) =>
        tester.getCenter(loupe) +
        tester.widget<RawMagnifier>(loupe).focalPointOffset;

    testWidgets('sits above the caret and magnifies its line', (tester) async {
      info.value = at(const Offset(200, 300));
      await pumpSubject(tester);

      expect(tester.getRect(loupe).bottom, lessThan(300));
      expect(tester.getCenter(loupe).dx, equals(200));
      expect(focus(tester), equals(const Offset(200, 310)));
      expect(
        tester.widget<RawMagnifier>(loupe).magnificationScale,
        greaterThan(1),
      );
    });

    testWidgets('follows the finger along the line, but not past its ends', (
      tester,
    ) async {
      info.value = at(const Offset(200, 300));
      await pumpSubject(tester);

      info.value = at(const Offset(200, 300), finger: 250);
      await tester.pump();
      expect(focus(tester).dx, equals(250));

      info.value = at(const Offset(200, 300), finger: 500);
      await tester.pump();
      expect(focus(tester).dx, equals(300));
    });

    testWidgets('stays on the screen and keeps its aim', (tester) async {
      info.value = const MagnifierInfo(
        globalGesturePosition: Offset(5, 10),
        caretRect: Rect.fromLTWH(5, 4, 2, 20),
        fieldBounds: Rect.zero,
        currentLineBoundaries: Rect.fromLTRB(0, 4, 300, 24),
      );
      await pumpSubject(tester);

      expect(tester.getTopLeft(loupe), equals(Offset.zero));
      expect(focus(tester), equals(const Offset(5, 14)));
    });
  });
}
