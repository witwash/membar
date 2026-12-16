import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/app/app.dart';

import '../../helpers/helpers.dart';

void main() {
  group('membarTheme', () {
    test('pairs the dark lui_ds theme with forui neutral dark', () {
      final theme = membarTheme(Brightness.dark);

      expect(theme.lui, equals(const LuiThemeData.dark()));
      expect(theme.forui, equals(FTheme.neutral.dark.touch));
    });

    test('pairs the light lui_ds theme with forui neutral light', () {
      final theme = membarTheme(Brightness.light);

      expect(theme.lui, equals(const LuiThemeData.light()));
      expect(theme.forui, equals(FTheme.neutral.light.touch));
    });
  });

  group('membarMaterialTheme', () {
    for (final brightness in Brightness.values) {
      test('approximates the forui theme at ${brightness.name}', () {
        expect(
          membarMaterialTheme(brightness).colorScheme.brightness,
          equals(brightness),
        );
      });
    }
  });

  group(MembarThemeScope, () {
    Future<BuildContext> pumpScope(
      WidgetTester tester,
      Brightness brightness,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      late BuildContext context;
      await tester.pumpApp(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      );
      return context;
    }

    testWidgets('provides both themes for the platform brightness', (
      tester,
    ) async {
      final context = await pumpScope(tester, Brightness.dark);

      expect(context.luiTheme, equals(const LuiThemeData.dark()));
      expect(FTheme.of(context).colors, equals(FColors.neutralDark));
    });

    testWidgets("leaves forui's default text style in charge", (tester) async {
      final context = await pumpScope(tester, Brightness.light);

      expect(
        DefaultTextStyle.of(context).style.color,
        allOf(
          equals(FColors.neutralLight.foreground),
          isNot(equals(LuiColors.light.text)),
        ),
      );
    });
  });
}
