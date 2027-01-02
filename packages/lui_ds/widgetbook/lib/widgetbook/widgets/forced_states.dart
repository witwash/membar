import 'package:flutter/widgets.dart';

/// Holds a component in [states], so the gallery can show a hover, press or
/// focus that nothing is causing.
class ForcedStates extends StatefulWidget {
  /// Creates a holder that passes its controller to [builder].
  const ForcedStates({required this.states, required this.builder, super.key});

  /// The states the component starts in.
  final Set<WidgetState> states;

  /// Builds the component around the controller.
  final Widget Function(WidgetStatesController controller) builder;

  @override
  State<ForcedStates> createState() => _ForcedStatesState();
}

class _ForcedStatesState extends State<ForcedStates> {
  late final _controller = WidgetStatesController({...widget.states});

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}
