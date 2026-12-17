import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgetbook.directories.g.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The `lui_ds` gallery: every token and component, in both themes.
@widgetbook.App()
class WidgetbookApp extends StatelessWidget {
  /// Creates the gallery.
  const WidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook(
      directories: directories,
      addons: [
        // Dark first: the design is dark throughout.
        ThemeAddon<LuiThemeData>(
          themes: const [
            WidgetbookTheme(name: 'Dark', data: LuiThemeData.dark()),
            WidgetbookTheme(name: 'Light', data: LuiThemeData.light()),
          ],
          themeBuilder: (context, theme, child) => LuiTheme(
            data: theme,
            child: ColoredBox(
              color: theme.colors.background,
              child: SizedBox.expand(child: child),
            ),
          ),
        ),
        // 1× to 2×, the range the accessibility baselines check.
        TextScaleAddon(min: 1, max: 2, divisions: 4),
      ],
    );
  }
}
