import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// A required field that validates as it is edited.
@widgetbook.UseCase(
  name: 'validation',
  type: LuiTextFormField,
  path: '[Components]',
)
Widget textFormFieldValidation(BuildContext context) {
  return GalleryPage(
    title: 'Text form field validation',
    children: [
      Sample(
        name: 'clear the text to see the error',
        child: LuiTextFormField(
          label: 'Name *',
          semanticLabel: 'Name, required',
          initialValue: 'Negroni',
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) =>
              (value ?? '').trim().isEmpty ? 'Enter a name.' : null,
        ),
      ),
    ],
  );
}

/// Fields that hold text, to select, copy and paste.
@widgetbook.UseCase(
  name: 'editing',
  type: LuiTextFormField,
  path: '[Components]',
)
Widget textFormFieldEditing(BuildContext context) {
  return GalleryPage(
    title: 'Text form field editing',
    children: [
      Sample(
        name: 'one line',
        child: LuiTextFormField(label: 'Name', initialValue: 'Negroni'),
      ),
      Sample(
        name: '3 to 5 lines',
        child: LuiTextFormField(
          label: 'Notes',
          initialValue: 'Equal parts.\nStir, do not shake.',
          minLines: 3,
          maxLines: 5,
        ),
      ),
    ],
  );
}
