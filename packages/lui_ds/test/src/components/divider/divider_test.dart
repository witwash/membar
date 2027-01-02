import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../../helpers/pump_lui.dart';

void main() {
  group(LuiDivider, () {
    const boundaryKey = ValueKey('boundary');

    Widget buildSubject(double width) => RepaintBoundary(
      key: boundaryKey,
      child: SizedBox(width: width, child: const LuiDivider()),
    );

    /// The opacity of each pixel along the line.
    Future<List<int>> alphas(WidgetTester tester) async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(boundaryKey),
      );
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData(
          format: ui.ImageByteFormat.rawStraightRgba,
        );
        image.dispose();
        return data!;
      });
      return [
        for (var i = 3; i < bytes!.lengthInBytes; i += 4) bytes.getUint8(i),
      ];
    }

    testWidgets('is a 1dp line as wide as its parent', (tester) async {
      await tester.pumpLui(buildSubject(300));

      expect(
        tester.getSize(find.byType(LuiDivider)),
        equals(const Size(300, 1)),
      );
    });

    testWidgets('is solid in the middle and fades out at both ends', (
      tester,
    ) async {
      await tester.pumpLui(buildSubject(300));
      final line = await alphas(tester);
      final solid = (LuiColors.dark.divider.a * 255).round();

      expect(line.first, lessThan(4));
      expect(line.last, lessThan(4));
      expect(line[16], inExclusiveRange(line.first, solid));
      expect(line.sublist(34, 266), everyElement(closeTo(solid, 1)));
    });

    testWidgets('meets in the middle when shorter than its fades', (
      tester,
    ) async {
      await tester.pumpLui(buildSubject(40));
      final line = await alphas(tester);

      expect(line.first, lessThan(4));
      expect(line[20], greaterThan(line[10]));
      expect(line.last, lessThan(4));
    });

    testWidgets('repaints in a new theme', (tester) async {
      await tester.pumpLui(buildSubject(300));
      final dark = await alphas(tester);

      await tester.pumpLui(
        buildSubject(300),
        theme: const LuiThemeData.light(),
      );

      expect(await alphas(tester), isNot(equals(dark)));
    });
  });
}
