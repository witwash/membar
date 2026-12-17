import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

void main() {
  group(LuiRadii, () {
    test('names each radius for its percentage of 8dp', () {
      expect([
        LuiRadii.radius50,
        LuiRadii.radius75,
        LuiRadii.radius100,
        LuiRadii.radius150,
        LuiRadii.radius175,
      ], equals([4, 6, 8, 12, 14]));
    });

    test('radiusFull is 9999, past any side the design rounds', () {
      expect(LuiRadii.radiusFull, equals(9999));
    });
  });
}
