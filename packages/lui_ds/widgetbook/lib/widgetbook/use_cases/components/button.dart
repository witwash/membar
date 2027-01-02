import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

void _onPressed() {}

/// Every variant in every state.
@widgetbook.UseCase(name: 'states', type: LuiButton, path: '[Components]')
Widget buttonStates(BuildContext context) {
  return FoundationPage(
    title: 'Button states',
    children: [
      for (final variant in LuiButtonVariant.values)
        Sample(
          name: variant.name,
          child: Wrap(
            spacing: LuiSpacing.spacing200,
            runSpacing: LuiSpacing.spacing200,
            children: [
              for (final MapEntry(key: name, value: states)
                  in componentStates.entries)
                ForcedStates(
                  states: states,
                  builder: (controller) => LuiButton(
                    label: name,
                    variant: variant,
                    onPressed: states.contains(WidgetState.disabled)
                        ? null
                        : _onPressed,
                    statesController: controller,
                  ),
                ),
              LuiButton(
                label: 'loading',
                variant: variant,
                busyLabel: 'loading',
                onPressed: _onPressed,
              ),
            ],
          ),
        ),
    ],
  );
}

/// The leading icon and block options, in every variant.
@widgetbook.UseCase(name: 'options', type: LuiButton, path: '[Components]')
Widget buttonOptions(BuildContext context) {
  return FoundationPage(
    title: 'Button options',
    children: [
      for (final variant in LuiButtonVariant.values) ...[
        Sample(
          name: '${variant.name}, icon',
          child: LuiButton(
            label: 'Add a spec',
            icon: LuiIcons.plus,
            variant: variant,
            onPressed: _onPressed,
          ),
        ),
        Sample(
          name: '${variant.name}, icon, block',
          child: LuiButton(
            label: 'Add a spec',
            icon: LuiIcons.plus,
            variant: variant,
            block: true,
            onPressed: _onPressed,
          ),
        ),
      ],
    ],
  );
}
