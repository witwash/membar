import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/theme/theme_data.dart';

/// Provides [data] to every `lui_ds` component below it, and sets the
/// [DefaultTextStyle] that `WidgetsApp`, unlike `MaterialApp`, does not.
class LuiTheme extends StatelessWidget {
  /// Creates a theme that applies [data] to [child].
  const LuiTheme({required this.data, required this.child, super.key});

  /// The theme the subtree renders with.
  final LuiThemeData data;

  /// The subtree.
  final Widget child;

  /// The [LuiThemeData] of the closest [LuiTheme] above [context].
  ///
  /// Throws when there is none: a component rendered without a theme is a
  /// wiring mistake, and silently falling back would hide it.
  static LuiThemeData of(BuildContext context) {
    final inherited = context
        .dependOnInheritedWidgetOfExactType<_InheritedLuiTheme>();
    if (inherited == null) {
      throw FlutterError.fromParts([
        ErrorSummary('LuiTheme.of() called with no LuiTheme above it.'),
        ErrorHint(
          'Wrap the app, or the widget under test, in a LuiTheme. '
          'The context used was: $context',
        ),
      ]);
    }
    return inherited.theme.data;
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedLuiTheme(
      theme: this,
      child: DefaultTextStyle(
        style: data.typography.body.copyWith(color: data.colors.text),
        child: child,
      ),
    );
  }
}

// An InheritedTheme, so an overlay or route built elsewhere can carry the
// theme across with InheritedTheme.capture.
class _InheritedLuiTheme extends InheritedTheme {
  const _InheritedLuiTheme({required this.theme, required super.child});

  final LuiTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) {
    return LuiTheme(data: theme.data, child: child);
  }

  @override
  bool updateShouldNotify(_InheritedLuiTheme oldWidget) {
    return theme.data != oldWidget.theme.data;
  }
}

/// Reads the theme as `context.luiTheme`.
extension LuiThemeContext on BuildContext {
  /// The [LuiThemeData] of the closest [LuiTheme]; see [LuiTheme.of].
  LuiThemeData get luiTheme => LuiTheme.of(this);
}
