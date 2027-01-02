import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The divider at full width, and shorter than its two fades.
@widgetbook.UseCase(name: 'widths', type: LuiDivider, path: '[Components]')
Widget dividerWidths(BuildContext context) {
  return const GalleryPage(
    title: 'Divider widths',
    children: [
      Sample(name: 'full width', child: LuiDivider()),
      Sample(
        name: '48dp',
        child: SizedBox(width: 48, child: LuiDivider()),
      ),
    ],
  );
}
