import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _sampleWidth = 160.0;
const _sampleHeight = 96.0;

final _elevations = <(String, String, List<BoxShadow> Function(LuiShadows))>[
  ('sm', 'Cards and inputs at rest', (s) => s.sm),
  ('md', 'Menus, popovers and hovered cards', (s) => s.md),
  ('lg', 'Dialogs and sheets', (s) => s.lg),
];

/// Every elevation on a surface-colored card.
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
          for (final (name, use, shadow) in _elevations)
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
                  TokenLabel(name: name, value: use),
                ],
              ),
            ),
        ],
      ),
    ],
  );
}
