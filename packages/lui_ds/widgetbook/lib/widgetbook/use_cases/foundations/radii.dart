import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _sampleSize = 72.0;

const _radii = <(String, double)>[
  ('radius50', LuiRadii.radius50),
  ('radius75', LuiRadii.radius75),
  ('radius100', LuiRadii.radius100),
  ('radius150', LuiRadii.radius150),
  ('radius175', LuiRadii.radius175),
  ('radiusFull', LuiRadii.radiusFull),
];

/// Every corner radius on a surface-colored sample.
@widgetbook.UseCase(name: 'radii', type: LuiRadii, path: '[Foundations]')
Widget cornerRadii(BuildContext context) {
  final theme = context.luiTheme;
  return FoundationPage(
    title: 'Radii',
    children: [
      Wrap(
        spacing: LuiSpacing.spacing300,
        runSpacing: LuiSpacing.spacing300,
        children: [
          for (final (name, radius) in _radii)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: LuiSpacing.spacing100,
              children: [
                Container(
                  width: _sampleSize,
                  height: _sampleSize,
                  decoration: BoxDecoration(
                    color: theme.colors.surface,
                    borderRadius: BorderRadius.circular(radius),
                    boxShadow: theme.shadows.sm,
                  ),
                ),
                TokenLabel(
                  name: name,
                  value: name == 'radiusFull'
                      ? 'pill'
                      : '${formatNumber(radius)}dp',
                ),
              ],
            ),
        ],
      ),
    ],
  );
}
