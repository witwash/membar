import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _steps = <(String, double)>[
  ('spacing25', LuiSpacing.spacing25),
  ('spacing50', LuiSpacing.spacing50),
  ('spacing75', LuiSpacing.spacing75),
  ('spacing100', LuiSpacing.spacing100),
  ('spacing150', LuiSpacing.spacing150),
  ('spacing175', LuiSpacing.spacing175),
  ('spacing200', LuiSpacing.spacing200),
  ('spacing225', LuiSpacing.spacing225),
  ('spacing300', LuiSpacing.spacing300),
  ('spacing400', LuiSpacing.spacing400),
];

const _insets = <(String, EdgeInsets)>[
  ('dialogContent', LuiInsets.dialogContent),
  ('sheetContent', LuiInsets.sheetContent),
];

/// Every spacing step, drawn to scale.
@widgetbook.UseCase(name: 'steps', type: LuiSpacing, path: '[Foundations]')
Widget spacingSteps(BuildContext context) {
  final theme = context.luiTheme;
  return FoundationPage(
    title: 'Spacing · base 8',
    children: [
      for (final (name, value) in _steps)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: LuiSpacing.spacing100,
          children: [
            TokenLabel(name: name, value: '${formatNumber(value)}dp'),
            Container(
              width: value,
              height: LuiSpacing.spacing200,
              color: theme.colors.accentMark,
            ),
          ],
        ),
    ],
  );
}

/// Every surface inset, drawn as the gap between a surface and its content.
@widgetbook.UseCase(name: 'insets', type: LuiInsets, path: '[Foundations]')
Widget spacingInsets(BuildContext context) {
  final theme = context.luiTheme;
  return FoundationPage(
    title: 'Insets',
    children: [
      for (final (name, value) in _insets)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: LuiSpacing.spacing100,
          children: [
            TokenLabel(name: name, value: '${formatNumber(value.top)}dp'),
            Container(
              color: theme.colors.accentTint,
              padding: value,
              child: Container(
                width: LuiSpacing.spacing400,
                height: LuiSpacing.spacing400,
                color: theme.colors.accentMark,
              ),
            ),
          ],
        ),
    ],
  );
}
