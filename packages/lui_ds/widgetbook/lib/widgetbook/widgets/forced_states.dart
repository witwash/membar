import 'package:flutter/widgets.dart';

/// Holds a component in [states], so the gallery can show a hover, press or
/// focus that nothing is causing.
///
/// A real mouse or keyboard can add other states, but never clears these.
class ForcedStates extends StatefulWidget {
  /// Creates a holder that passes its controller to [builder].
  const ForcedStates({required this.states, required this.builder, super.key});

  /// The states the component always has.
  final Set<WidgetState> states;

  /// Builds the component around the controller.
  final Widget Function(WidgetStatesController controller) builder;

  @override
  State<ForcedStates> createState() => _ForcedStatesState();
}

class _ForcedStatesState extends State<ForcedStates> {
  late final _controller = _ForcedStatesController(widget.states);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}

class _ForcedStatesController extends WidgetStatesController {
  _ForcedStatesController(this._forced) : super({..._forced});

  final Set<WidgetState> _forced;

  @override
  void update(WidgetState state, bool add) {
    if (!add && _forced.contains(state)) return;
    super.update(state, add);
  }
}
