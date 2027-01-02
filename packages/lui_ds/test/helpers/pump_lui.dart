import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

/// Both themes by name, for tests that must hold in each.
const luiThemes = {'dark': LuiThemeData.dark(), 'light': LuiThemeData.light()};

extension PumpLui on WidgetTester {
  /// Pumps [widget] centered on the theme's background, under a [WidgetsApp]
  /// for its keyboard shortcuts, a [LuiTheme] and an [Overlay] for what floats
  /// above it.
  Future<void> pumpLui(
    Widget widget, {
    LuiThemeData theme = const LuiThemeData.dark(),
    double textScale = 1,
    bool disableAnimations = false,
    bool reduceMotion = false,
    bool systemContextMenu = false,
  }) {
    return pumpWidget(
      WidgetsApp(
        color: theme.colors.background,
        builder: (context, _) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: disableAnimations,
            reduceMotion: reduceMotion,
            supportsShowingSystemContextMenu: systemContextMenu,
          ),
          child: LuiTheme(
            data: theme,
            child: ColoredBox(
              color: theme.colors.background,
              // Holds the focus that Tab moves on from, as a route does.
              child: FocusScope(
                autofocus: true,
                child: Overlay.wrap(child: Center(child: widget)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Puts the app in keyboard highlight mode for this test.
  void useKeyboardHighlight() =>
      _useHighlight(FocusHighlightStrategy.alwaysTraditional);

  /// Puts the app in touch highlight mode for this test.
  void useTouchHighlight() => _useHighlight(FocusHighlightStrategy.alwaysTouch);

  void _useHighlight(FocusHighlightStrategy strategy) {
    final previous = FocusManager.instance.highlightStrategy;
    FocusManager.instance.highlightStrategy = strategy;
    addTearDown(() => FocusManager.instance.highlightStrategy = previous);
  }
}
