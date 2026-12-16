import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/app/app.dart';

void main() {
  group('membarTheme', () {
    test('pairs the dark lui_ds theme with forui neutral dark', () {
      final (lui, forui) = membarTheme(Brightness.dark);

      expect(lui, const LuiThemeData.dark());
      expect(forui, FTheme.neutral.dark.touch);
    });

    test('pairs the light lui_ds theme with forui neutral light', () {
      final (lui, forui) = membarTheme(Brightness.light);

      expect(lui, const LuiThemeData.light());
      expect(forui, FTheme.neutral.light.touch);
    });
  });
}
