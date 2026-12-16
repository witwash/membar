import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';

/// The `lui_ds` and forui themes the app renders with at [brightness].
///
/// `App` and the test `pumpApp` both build their themes here, so a test never
/// renders under a theme the app does not ship. Both halves follow the same
/// brightness while screens migrate from forui to `lui_ds` one family at a
/// time.
(LuiThemeData, FThemeData) membarTheme(Brightness brightness) =>
    switch (brightness) {
      Brightness.dark => (const LuiThemeData.dark(), FTheme.neutral.dark.touch),
      Brightness.light => (
        const LuiThemeData.light(),
        FTheme.neutral.light.touch,
      ),
    };
