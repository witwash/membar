import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _sample = 'Negroni, stirred over ice';

final _styles = <(String, TextStyle Function(LuiTypography))>[
  ('display', (t) => t.display),
  ('title1', (t) => t.title1),
  ('title2', (t) => t.title2),
  ('title3', (t) => t.title3),
  ('headline', (t) => t.headline),
  ('bodyStrong', (t) => t.bodyStrong),
  ('bodyLarge', (t) => t.bodyLarge),
  ('body', (t) => t.body),
  ('caption', (t) => t.caption),
  ('micro', (t) => t.micro),
  ('overline', (t) => t.overline),
];

/// Every text style, with its size, leading, weight and tracking.
@widgetbook.UseCase(name: 'scale', type: LuiTypography, path: '[Foundations]')
Widget typeScale(BuildContext context) {
  final theme = context.luiTheme;
  return FoundationPage(
    title: 'Type scale · Inter',
    children: [
      for (final (name, style) in _styles)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: LuiSpacing.spacing100,
          children: [
            TokenLabel(name: name, value: _describe(style(theme.typography))),
            Text(
              // TextStyle cannot change case; the overline's widget does.
              name == 'overline' ? _sample.toUpperCase() : _sample,
              style: style(theme.typography).copyWith(color: theme.colors.text),
            ),
          ],
        ),
    ],
  );
}

String _describe(TextStyle style) {
  final size = style.fontSize!;
  final tracking = (style.letterSpacing ?? 0) / size;
  return [
    '${formatNumber(size)} / ${formatNumber(style.height!)}',
    '${style.fontWeight!.value}',
    '${tracking.toStringAsFixed(3)}em',
  ].join(' · ');
}
