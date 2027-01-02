import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The ring around a score, empty to full, and on its own.
@widgetbook.UseCase(name: 'values', type: LuiProgressRing, path: '[Components]')
Widget progressRingValues(BuildContext context) {
  final theme = context.luiTheme;
  return GalleryPage(
    title: 'Progress ring values',
    children: [
      for (final right in [0, 8, 10])
        Sample(
          name: '$right of 10',
          child: LuiProgressRing(
            value: right / 10,
            semanticLabel: 'Score, $right of 10',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${right * 10}%',
                  style: theme.typography.title2.copyWith(
                    color: theme.colors.text,
                  ),
                ),
                Text(
                  '$right of 10',
                  style: theme.typography.micro.copyWith(
                    color: theme.colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      const Sample(
        name: 'no child',
        child: LuiProgressRing(value: 0.6, semanticLabel: 'Score'),
      ),
    ],
  );
}
