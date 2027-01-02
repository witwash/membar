import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/token_label.dart';

/// A component sample under its [name].
class Sample extends StatelessWidget {
  /// Creates a sample of [child].
  const Sample({required this.name, required this.child, super.key});

  /// The variant or state shown.
  final String name;

  /// The component.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: LuiSpacing.spacing100,
      children: [
        TokenLabel(name: name),
        child,
      ],
    );
  }
}
