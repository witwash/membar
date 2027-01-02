/// How the states every component shares are drawn, so that no two components
/// draw them differently.
abstract final class StateStyle {
  /// The opacity of a disabled control.
  static const double disabledOpacity = 0.45;

  /// The opacity of the `text` role washed over a hovered neutral control.
  static const double hoverWash = 0.07;

  /// The opacity of the `text` role washed over a pressed neutral control.
  static const double pressWash = 0.14;
}
