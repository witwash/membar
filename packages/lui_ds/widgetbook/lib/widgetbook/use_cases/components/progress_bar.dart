import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Both tones, empty to full.
@widgetbook.UseCase(name: 'values', type: LuiProgressBar, path: '[Components]')
Widget progressBarValues(BuildContext context) {
  return GalleryPage(
    title: 'Progress bar values',
    children: [
      for (final tone in LuiProgressTone.values)
        for (final value in [0.0, 0.4, 1.0])
          Sample(
            name: '${tone.name}, $value',
            child: LuiProgressBar(
              value: value,
              semanticLabel: 'Summer menu',
              tone: tone,
            ),
          ),
    ],
  );
}
