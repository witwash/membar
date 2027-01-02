import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/foundation/focus_ring.dart';
import 'package:lui_ds/src/foundation/interactive.dart';
import 'package:lui_ds/src/foundation/state_style.dart';
import 'package:lui_ds/src/theme/theme.dart';
import 'package:lui_ds/src/tokens/radii.dart';

/// A button that shows only an icon: 36dp drawn, in a 48dp hit area.
class LuiIconButton extends StatelessWidget {
  /// Creates a button that shows [icon] and reads as [semanticLabel].
  const LuiIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.statesController,
    super.key,
  });

  /// The icon.
  final IconData icon;

  /// What a screen reader calls the button, since it has no text.
  final String semanticLabel;

  /// Called on a tap, Enter or Space. Null disables the button.
  final VoidCallback? onPressed;

  /// See [LuiInteractive.statesController].
  final WidgetStatesController? statesController;

  static const double _dimension = 36;
  static const double _iconSize = 20;

  @override
  Widget build(BuildContext context) {
    final colors = context.luiTheme.colors;
    return LuiInteractive(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      statesController: statesController,
      builder: (context, states) => Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Opacity(
          opacity: states.contains(WidgetState.disabled)
              ? StateStyle.disabledOpacity
              : 1,
          child: LuiFocusRing(
            visible: states.contains(WidgetState.focused),
            borderRadius: LuiRadii.radius100,
            child: Container(
              width: _dimension,
              height: _dimension,
              decoration: BoxDecoration(
                color: states.contains(WidgetState.pressed)
                    ? colors.text.withValues(alpha: StateStyle.pressWash)
                    : states.contains(WidgetState.hovered)
                    ? colors.text.withValues(alpha: StateStyle.hoverWash)
                    : null,
                borderRadius: BorderRadius.circular(LuiRadii.radius100),
              ),
              child: Icon(icon, size: _iconSize, color: colors.textSecondary),
            ),
          ),
        ),
      ),
    );
  }
}
