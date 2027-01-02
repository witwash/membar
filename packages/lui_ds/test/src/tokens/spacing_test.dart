import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

void main() {
  group(LuiSpacing, () {
    test('names each step for its percentage of the 8dp base', () {
      expect(LuiSpacing.base, equals(8));
      expect([
        LuiSpacing.spacing25,
        LuiSpacing.spacing50,
        LuiSpacing.spacing75,
        LuiSpacing.spacing100,
        LuiSpacing.spacing150,
        LuiSpacing.spacing175,
        LuiSpacing.spacing200,
        LuiSpacing.spacing225,
        LuiSpacing.spacing300,
        LuiSpacing.spacing400,
      ], equals([2, 4, 6, 8, 12, 14, 16, 18, 24, 32]));
    });
  });

  group(LuiInsets, () {
    test('pads dialogs and sheets alike', () {
      expect(LuiInsets.dialogContent, equals(const EdgeInsets.all(24)));
      expect(LuiInsets.sheetContent, equals(LuiInsets.dialogContent));
    });
  });
}
