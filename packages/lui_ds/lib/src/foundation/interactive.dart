import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/foundation/tap_target.dart';

/// Builds a control's visual for its current [states].
typedef LuiInteractiveBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// The behavior every pressable `lui_ds` component shares: tap, keyboard
/// activation, hover, focus, button semantics and a 48×48 hit area.
///
/// It draws nothing itself. [builder] gets these states to style:
///
/// - [WidgetState.hovered] while a mouse is over it
/// - [WidgetState.pressed] while a pointer is down on it
/// - [WidgetState.focused] while it has focus in keyboard highlight mode, so
///   a tap never shows a focus ring
/// - [WidgetState.disabled] while [onPressed] is null and it is not [busy]
///
/// A mouse click moves the focus here, so Enter then repeats the click rather
/// than activating whatever had the focus before. A touch leaves the focus
/// alone, since taking it from a text field would close the on-screen keyboard.
class LuiInteractive extends StatefulWidget {
  /// Creates an interactive area around what [builder] returns.
  const LuiInteractive({
    required this.onPressed,
    required this.builder,
    this.busy = false,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    super.key,
  });

  /// Called on a tap, Enter or Space. Null disables the control.
  final VoidCallback? onPressed;

  /// Builds the visual.
  final LuiInteractiveBuilder builder;

  /// Whether the control is waiting on the action it started.
  ///
  /// It then ignores activation, but unlike a disabled control it keeps the
  /// keyboard focus, and a screen reader announces its label when it changes.
  final bool busy;

  /// What a screen reader reads instead of the text inside [builder]'s
  /// visual.
  final String? semanticLabel;

  /// Holds the keyboard focus, for a caller that needs to move it here. The
  /// caller disposes it.
  final FocusNode? focusNode;

  /// Holds the states, for a caller that needs to read or set them, such as
  /// the gallery.
  final WidgetStatesController? statesController;

  @override
  State<LuiInteractive> createState() => _LuiInteractiveState();
}

class _LuiInteractiveState extends State<LuiInteractive> {
  FocusNode? _ownFocusNode;
  WidgetStatesController? _ownController;
  bool _takingFocusFromClick = false;

  WidgetStatesController get _states =>
      widget.statesController ?? (_ownController ??= WidgetStatesController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  bool get _enabled => widget.onPressed != null && !widget.busy;

  // Web maps Enter to ButtonActivateIntent, every other platform to
  // ActivateIntent.
  late final Map<Type, Action<Intent>> _actions = {
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (_) => _activate(),
    ),
    ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
      onInvoke: (_) => _activate(),
    ),
  };

  @override
  void initState() {
    super.initState();
    _syncStates();
  }

  @override
  void didUpdateWidget(LuiInteractive oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncStates();
  }

  @override
  void dispose() {
    _ownFocusNode?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  void _syncStates() {
    _states.update(
      WidgetState.disabled,
      widget.onPressed == null && !widget.busy,
    );
    // The gesture detector drops its callbacks mid-press when the control
    // stops being enabled, so nothing else would clear this.
    if (!_enabled) _states.update(WidgetState.pressed, false);
  }

  void _activate() {
    if (_enabled) widget.onPressed!();
  }

  void _handleTapUp(TapUpDetails details) {
    _setPressed(false);
    if (details.kind != PointerDeviceKind.mouse) return;

    // A mouse leaves the app in keyboard highlight mode, so the focus change
    // would show a ring on every click. The focus manager applies the request
    // in a microtask queued before this one, or drops it if onPressed moves
    // the focus elsewhere.
    _takingFocusFromClick = true;
    _focusNode.requestFocus();
    scheduleMicrotask(() => _takingFocusFromClick = false);
  }

  void _setPressed(bool pressed) =>
      _states.update(WidgetState.pressed, pressed);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      enabled: _enabled,
      liveRegion: widget.busy,
      label: widget.semanticLabel,
      onTap: _enabled ? _activate : null,
      child: FocusableActionDetector(
        focusNode: _focusNode,
        enabled: _enabled || widget.busy,
        actions: _actions,
        mouseCursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowHoverHighlight: (show) =>
            _states.update(WidgetState.hovered, show),
        onShowFocusHighlight: (show) =>
            _states.update(WidgetState.focused, show && !_takingFocusFromClick),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: _enabled ? (_) => _setPressed(true) : null,
          onTapUp: _enabled ? _handleTapUp : null,
          onTapCancel: _enabled ? () => _setPressed(false) : null,
          onTap: _enabled ? _activate : null,
          child: LuiTapTarget(
            child: ExcludeSemantics(
              excluding: widget.semanticLabel != null,
              child: ListenableBuilder(
                listenable: _states,
                builder: (context, _) => widget.builder(context, _states.value),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
