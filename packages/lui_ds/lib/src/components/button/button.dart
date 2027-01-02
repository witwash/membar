import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/components/button/button_spinner.dart';
import 'package:lui_ds/src/foundation/focus_ring.dart';
import 'package:lui_ds/src/foundation/interactive.dart';
import 'package:lui_ds/src/foundation/state_style.dart';
import 'package:lui_ds/src/theme/theme.dart';
import 'package:lui_ds/src/tokens/colors.dart';
import 'package:lui_ds/src/tokens/radii.dart';
import 'package:lui_ds/src/tokens/spacing.dart';

/// How much a [LuiButton] stands out, and whether it warns.
enum LuiButtonVariant {
  /// The main action on a screen: an accent outline, never a fill.
  primary,

  /// An action next to the primary one: a neutral outline.
  secondary,

  /// A quiet inline action: no outline.
  ghost,

  /// An action that deletes something: a danger outline.
  destructive,
}

/// A text button, with an optional leading icon.
///
/// It is as wide as its content unless [block] is set or its parent stretches
/// it. Every variant keeps a 48dp hit area; only the ghost variant's visual is
/// shorter than that.
class LuiButton extends StatelessWidget {
  /// Creates a button that reads [label].
  const LuiButton({
    required this.label,
    required this.onPressed,
    this.variant = LuiButtonVariant.primary,
    this.icon,
    this.block = false,
    this.busyLabel,
    this.focusNode,
    this.statesController,
    super.key,
  });

  /// The button's text.
  final String label;

  /// Called on a tap, Enter or Space. Null disables the button.
  final VoidCallback? onPressed;

  /// The button's emphasis.
  final LuiButtonVariant variant;

  /// An icon before [label].
  final IconData? icon;

  /// Whether the button fills the width it is given, which must be bounded.
  final bool block;

  /// Puts the button in its loading state while non-null: a spinner and this
  /// text replace [icon] and [label], and presses are ignored.
  ///
  /// There is no separate loading flag, so a loading button always says what
  /// it is waiting for:
  ///
  /// ```dart
  /// busyLabel: saving ? l10n.savingLabel : null,
  /// ```
  final String? busyLabel;

  /// See [LuiInteractive.focusNode].
  final FocusNode? focusNode;

  /// See [LuiInteractive.statesController].
  final WidgetStatesController? statesController;

  static const double _minHeight = 48;
  static const double _ghostMinHeight = 36;
  static const double _iconSize = 18;

  @override
  Widget build(BuildContext context) {
    final theme = context.luiTheme;
    final style = _ButtonStyle.of(variant, theme.colors);
    final ghost = variant == LuiButtonVariant.ghost;
    final busyLabel = this.busyLabel;

    return LuiInteractive(
      onPressed: onPressed,
      busy: busyLabel != null,
      focusNode: focusNode,
      statesController: statesController,
      builder: (context, states) => Opacity(
        opacity: states.contains(WidgetState.disabled)
            ? StateStyle.disabledOpacity
            : 1,
        child: LuiFocusRing(
          visible: states.contains(WidgetState.focused),
          borderRadius: LuiRadii.radius100,
          child: Container(
            width: block ? double.infinity : null,
            constraints: BoxConstraints(
              minHeight: ghost ? _ghostMinHeight : _minHeight,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: ghost ? LuiSpacing.spacing50 : LuiSpacing.spacing175,
              vertical: LuiSpacing.spacing75,
            ),
            decoration: BoxDecoration(
              color: style.fill(states),
              borderRadius: BorderRadius.circular(LuiRadii.radius100),
              border: switch (style.border) {
                final color? => Border.all(color: color),
                null => null,
              },
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: LuiSpacing.spacing75,
              children: [
                if (busyLabel != null)
                  ButtonSpinner(
                    color: style.foreground,
                    dimension: MediaQuery.textScalerOf(context)
                        .scale(_iconSize),
                  )
                else if (icon != null)
                  Icon(
                    icon,
                    size: _iconSize,
                    color: style.foreground,
                    applyTextScaling: true,
                  ),
                Flexible(
                  child: Text(
                    busyLabel ?? label,
                    textAlign: TextAlign.center,
                    style: theme.typography.bodyLarge.copyWith(
                      color: style.foreground,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// The hover and press washes are Nocturne's `.btn` percentages. Nocturne has no
// destructive button; its washes are fainter because 12% already drops the
// label below 4.5:1 on the light `surfaceSunken`.
class _ButtonStyle {
  const _ButtonStyle({
    required this.foreground,
    required this.hovered,
    required this.pressed,
    this.border,
  });

  factory _ButtonStyle.of(LuiButtonVariant variant, LuiColors colors) {
    return switch (variant) {
      LuiButtonVariant.primary => _ButtonStyle(
        foreground: colors.accentText,
        border: colors.accentBorder,
        hovered: colors.accent.withValues(alpha: 0.12),
        pressed: colors.accent.withValues(alpha: 0.22),
      ),
      LuiButtonVariant.secondary => _ButtonStyle(
        foreground: colors.text,
        border: colors.border,
        hovered: colors.text.withValues(alpha: StateStyle.hoverWash),
        pressed: colors.text.withValues(alpha: StateStyle.pressWash),
      ),
      LuiButtonVariant.ghost => _ButtonStyle(
        foreground: colors.accentText,
        hovered: colors.accent.withValues(alpha: 0.10),
        pressed: colors.accent.withValues(alpha: 0.18),
      ),
      LuiButtonVariant.destructive => _ButtonStyle(
        foreground: colors.dangerText,
        border: colors.danger,
        hovered: colors.danger.withValues(alpha: 0.05),
        pressed: colors.danger.withValues(alpha: 0.10),
      ),
    };
  }

  final Color foreground;
  final Color? border;
  final Color hovered;
  final Color pressed;

  Color? fill(Set<WidgetState> states) {
    if (states.contains(WidgetState.pressed)) return pressed;
    if (states.contains(WidgetState.hovered)) return hovered;
    return null;
  }
}
