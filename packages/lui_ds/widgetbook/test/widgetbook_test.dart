import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgetbook.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgetbook.directories.g.dart';
import 'package:widgetbook/widgetbook.dart';

// The generated nodes have no root until Widgetbook adopts them, so their own
// `path` getter cannot be used here; this rebuilds the same slug.
Iterable<String> _useCasePaths(Iterable<WidgetbookNode> nodes, [String? at]) {
  return nodes.expand((node) {
    final slug = node.name.toLowerCase().replaceAll(' ', '-');
    final path = at == null ? slug : '$at/$slug';
    return node is WidgetbookUseCase
        ? [path]
        : _useCasePaths(node.children ?? const [], path);
  });
}

void main() {
  const themes = {'Dark': LuiThemeData.dark(), 'Light': LuiThemeData.light()};

  group('WidgetbookApp', () {
    test('has use cases to open', () {
      expect(_useCasePaths(directories), isNotEmpty);
    });

    for (final path in _useCasePaths(directories)) {
      for (final MapEntry(key: themeName, value: theme) in themes.entries) {
        for (final scale in [1, 2]) {
          testWidgets('opens $path in $themeName at ${scale}x', (tester) async {
            tester.view.physicalSize = const Size(1400, 900);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            // A loading button's spinner would otherwise never settle.
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(disableAnimations: true);
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );

            await tester.pumpWidget(
              WidgetbookApp(
                initialRoute:
                    '/?path=$path'
                    '&theme={name:$themeName}'
                    '&text-scale={factor:$scale}',
              ),
            );
            await tester.pumpAndSettle();

            final useCase = find.byType(LuiTheme);
            expect(useCase, findsOneWidget);
            expect(tester.widget<LuiTheme>(useCase).data, theme);
            expect(
              MediaQuery.textScalerOf(tester.element(useCase)),
              TextScaler.linear(scale.toDouble()),
            );
          });
        }
      }
    }
  });
}
