import 'package:flutter/widgets.dart';

/// Every state a pressable component is drawn in, by the name the gallery
/// labels it with.
const componentStates = <String, Set<WidgetState>>{
  'rest': {},
  'hovered': {WidgetState.hovered},
  'pressed': {WidgetState.pressed},
  'focused': {WidgetState.focused},
  'disabled': {WidgetState.disabled},
};
