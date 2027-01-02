import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../helpers/pump_lui.dart';

void main() {
  const visual = Key('visual');
  const small = SizedBox.square(key: visual, dimension: 20);

  group(LuiTapTarget, () {
    testWidgets('reserves 48×48 around a smaller child and centers it', (
      tester,
    ) async {
      await tester.pumpLui(const LuiTapTarget(child: small));

      expect(tester.getSize(find.byType(LuiTapTarget)), const Size(48, 48));
      expect(tester.getSize(find.byKey(visual)), const Size(20, 20));
      expect(
        tester.getCenter(find.byKey(visual)),
        tester.getCenter(find.byType(LuiTapTarget)),
      );
    });

    testWidgets('is the size of a larger child', (tester) async {
      await tester.pumpLui(
        const LuiTapTarget(child: SizedBox(width: 100, height: 60)),
      );

      expect(tester.getSize(find.byType(LuiTapTarget)), const Size(100, 60));
    });

    testWidgets('stretches the child with a parent that stretches it', (
      tester,
    ) async {
      await tester.pumpLui(
        const SizedBox(width: 200, child: LuiTapTarget(child: small)),
      );

      expect(tester.getSize(find.byKey(visual)), const Size(200, 20));
    });

    testWidgets('reports intrinsic sizes of at least 48', (tester) async {
      await tester.pumpLui(const LuiTapTarget(child: small));

      final box = tester.renderObject<RenderBox>(find.byType(LuiTapTarget));
      expect(box.getMinIntrinsicWidth(double.infinity), 48);
      expect(box.getMaxIntrinsicWidth(double.infinity), 48);
      expect(box.getMinIntrinsicHeight(double.infinity), 48);
      expect(box.getMaxIntrinsicHeight(double.infinity), 48);
    });

    testWidgets('dry layout matches layout', (tester) async {
      await tester.pumpLui(const LuiTapTarget(child: Text('Shake')));

      final box = tester.renderObject<RenderBox>(find.byType(LuiTapTarget));
      final text = tester.renderObject<RenderBox>(find.text('Shake'));
      const baseline = TextBaseline.alphabetic;
      final top =
          tester.getTopLeft(find.text('Shake')).dy -
          tester.getTopLeft(find.byType(LuiTapTarget)).dy;

      expect(box.getDryLayout(box.constraints), box.size);
      expect(top, greaterThan(0));
      expect(
        box.getDryBaseline(box.constraints, baseline),
        top + text.getDryBaseline(text.constraints, baseline)!,
      );
    });

    testWidgets('has no baseline when its child has none', (tester) async {
      await tester.pumpLui(const LuiTapTarget(child: small));

      final box = tester.renderObject<RenderBox>(find.byType(LuiTapTarget));
      expect(
        box.getDryBaseline(box.constraints, TextBaseline.alphabetic),
        isNull,
      );
    });
  });
}
