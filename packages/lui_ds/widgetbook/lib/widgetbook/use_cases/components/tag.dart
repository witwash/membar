import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Every tag variant.
@widgetbook.UseCase(name: 'variants', type: LuiTag, path: '[Components]')
Widget tagVariants(BuildContext context) {
  return GalleryPage(
    title: 'Tag variants',
    children: [
      for (final variant in LuiTagVariant.values)
        Sample(
          name: variant.name,
          child: LuiTag(label: 'Nick & Nora', variant: variant),
        ),
    ],
  );
}
