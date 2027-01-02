import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

void _onPressed() {}

/// The icon button in every state.
@widgetbook.UseCase(name: 'states', type: LuiIconButton, path: '[Components]')
Widget iconButtonStates(BuildContext context) {
  return FoundationPage(
    title: 'Icon button states',
    children: [
      Wrap(
        spacing: LuiSpacing.spacing300,
        runSpacing: LuiSpacing.spacing300,
        children: [
          for (final MapEntry(key: name, value: states)
              in componentStates.entries)
            Sample(
              name: name,
              child: ForcedStates(
                states: states,
                builder: (controller) => LuiIconButton(
                  icon: LuiIcons.pencilSimple,
                  semanticLabel: 'Edit, $name',
                  onPressed: states.contains(WidgetState.disabled)
                      ? null
                      : _onPressed,
                  statesController: controller,
                ),
              ),
            ),
        ],
      ),
    ],
  );
}
