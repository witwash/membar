import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgetbook.directories.g.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The `lui_ds` gallery: every token and component, in both themes.
@widgetbook.App()
class WidgetbookApp extends StatelessWidget {
  /// Creates the gallery, opened at [initialRoute].
  const WidgetbookApp({this.initialRoute = '/', super.key});

  /// The route the gallery opens at, such as
  /// `/?path=foundations/luicolors/roles` for one use case.
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return Widgetbook(
      initialRoute: initialRoute,
      directories: directories,
      appBuilder: _appBuilder,
      addons: [
        // 1× to 2×, the range the accessibility baselines check. Listed first
        // so it wraps the theme, as the platform's MediaQuery wraps an app.
        TextScaleAddon(min: 1, max: 2, divisions: 4),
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
      ],
    );
  }
}

// Widgetbook's default widgetsAppBuilder gives WidgetsApp a home but no
// pageRouteBuilder, which WidgetsApp asserts against on every use case.
Widget _appBuilder(BuildContext context, Widget child) {
  return WidgetsApp(
    debugShowCheckedModeBanner: false,
    color: LuiColors.dark.background,
    home: child,
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
  );
}
