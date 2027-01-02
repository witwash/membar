import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The spinner, which stands still when animations are off.
@widgetbook.UseCase(name: 'default', type: LuiSpinner, path: '[Components]')
Widget spinnerDefault(BuildContext context) {
  return const GalleryPage(
    title: 'Spinner',
    children: [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: LuiSpinner(busyLabel: 'Loading'),
      ),
    ],
  );
}
