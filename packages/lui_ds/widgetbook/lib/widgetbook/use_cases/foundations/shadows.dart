import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _sampleWidth = 160.0;
const _sampleHeight = 96.0;

final _elevations = <(String, List<BoxShadow> Function(LuiShadows))>[
  ('sm', (s) => s.sm),
  ('md', (s) => s.md),
  ('lg', (s) => s.lg),
];

/// Every elevation on a surface-colored card, with the ring and ambient
/// shadow it is made of.
@widgetbook.UseCase(name: 'elevations', type: LuiShadows, path: '[Foundations]')
Widget elevations(BuildContext context) {
  final theme = context.luiTheme;
  return FoundationPage(
    title: 'Shadows',
    children: [
      Wrap(
        // Room for lg's 40dp blur, which falls 16dp below its card.
        spacing: LuiSpacing.spacing400,
        runSpacing: LuiSpacing.spacing400 + LuiSpacing.spacing200,
        children: [
          for (final (name, shadow) in _elevations)
            SizedBox(
              width: _sampleWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: LuiSpacing.spacing150,
                children: [
                  Container(
                    height: _sampleHeight,
                    decoration: BoxDecoration(
                      color: theme.colors.surface,
                      borderRadius: BorderRadius.circular(LuiRadii.radius175),
                      boxShadow: shadow(theme.shadows),
                    ),
                  ),
                  TokenLabel(
                    name: name,
                    value: shadow(theme.shadows).map(_describe).join('\n'),
                  ),
                ],
              ),
            ),
        ],
      ),
    ],
  );
}

String _describe(BoxShadow shadow) {
  final color = formatColor(shadow.color);
  return shadow.blurRadius == 0
      ? '${formatNumber(shadow.spreadRadius)}dp ring $color'
      : 'y ${formatNumber(shadow.offset.dy)} · blur '
            '${formatNumber(shadow.blurRadius)} $color';
}
