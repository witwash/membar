import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _states = <String, Set<WidgetState>>{
  'rest': {},
  'hovered': {WidgetState.hovered},
  'focused': {WidgetState.focused},
  'error': {WidgetState.error},
  'error, focused': {WidgetState.error, WidgetState.focused},
  'disabled': {WidgetState.disabled},
};

/// Every variant in every state.
@widgetbook.UseCase(name: 'states', type: LuiTextField, path: '[Components]')
Widget textFieldStates(BuildContext context) {
  return GalleryPage(
    title: 'Text field states',
    children: [
      for (final variant in LuiTextFieldVariant.values)
        for (final MapEntry(key: name, value: states) in _states.entries)
          Sample(
            name: '${variant.name}, $name',
            child: ForcedStates(
              states: states,
              builder: (controller) => LuiTextField(
                label: variant == LuiTextFieldVariant.standard ? 'Name' : null,
                hint: switch (variant) {
                  LuiTextFieldVariant.standard => 'Negroni',
                  LuiTextFieldVariant.search => 'Search recipes',
                  LuiTextFieldVariant.title => 'Drink name',
                  LuiTextFieldVariant.number => '45',
                },
                errorText: states.contains(WidgetState.error)
                    ? 'This field is required.'
                    : null,
                variant: variant,
                enabled: !states.contains(WidgetState.disabled),
                statesController: controller,
              ),
            ),
          ),
    ],
  );
}
