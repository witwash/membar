import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:material_ui/material_ui.dart';

/// The `lui_ds` and forui themes the app renders with at [brightness].
///
/// Both halves follow the same brightness while screens migrate from forui to
/// `lui_ds` one family at a time.
({LuiThemeData lui, FThemeData forui}) membarTheme(Brightness brightness) =>
    switch (brightness) {
      Brightness.dark => (
        lui: const LuiThemeData.dark(),
        forui: FTheme.neutral.dark.touch,
      ),
      Brightness.light => (
        lui: const LuiThemeData.light(),
        forui: FTheme.neutral.light.touch,
      ),
    };

/// The Material approximation of the forui theme at [brightness], for
/// `MaterialApp.theme` and `darkTheme`.
ThemeData membarMaterialTheme(Brightness brightness) =>
    membarTheme(brightness).forui.toApproximateMaterialTheme();

/// The theme scope `App` and the test `pumpApp` both put under their
/// `MaterialApp`, so a test never renders under a tree the app does not ship.
///
/// It follows the platform brightness. [LuiTheme] sits outside [FTheme] on
/// purpose: forui's `DefaultTextStyle` stays in charge of today's screens, so
/// `lui_ds` components set their own color role until forui is removed.
class MembarThemeScope extends StatelessWidget {
  /// Creates the theme scope around [child], usually the app's navigator.
  const MembarThemeScope({required this.child, super.key});

  /// The subtree the themes apply to.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = membarTheme(MediaQuery.platformBrightnessOf(context));
    return LuiTheme(
      data: theme.lui,
      child: FTheme(
        data: theme.forui,
        child: FToaster(child: FTooltipGroup(child: child)),
      ),
    );
  }
}
