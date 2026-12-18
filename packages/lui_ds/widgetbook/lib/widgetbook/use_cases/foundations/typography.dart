import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _sample = 'Negroni, stirred over ice';

// The flag marks a style whose widget uppercases its string, since a
// TextStyle cannot change case.
final _styles = <(String, TextStyle Function(LuiTypography), bool)>[
  ('display', (t) => t.display, false),
  ('title1', (t) => t.title1, false),
  ('title2', (t) => t.title2, false),
  ('title3', (t) => t.title3, false),
  ('headline', (t) => t.headline, false),
  ('bodyStrong', (t) => t.bodyStrong, false),
  ('bodyLarge', (t) => t.bodyLarge, false),
  ('body', (t) => t.body, false),
  ('caption', (t) => t.caption, false),
  ('micro', (t) => t.micro, false),
  ('overline', (t) => t.overline, true),
];

/// Every text style, with its size, leading, weight and tracking.
@widgetbook.UseCase(name: 'scale', type: LuiTypography, path: '[Foundations]')
Widget typeScale(BuildContext context) {
  final theme = context.luiTheme;
  return FoundationPage(
    title: 'Type scale · Inter',
    children: [
      for (final (name, style, uppercase) in _styles)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: LuiSpacing.spacing100,
          children: [
            TokenLabel(name: name, value: _describe(style(theme.typography))),
            Text(
              uppercase ? _sample.toUpperCase() : _sample,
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
