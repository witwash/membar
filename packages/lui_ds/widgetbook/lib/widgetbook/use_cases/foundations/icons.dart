import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _sampleWidth = 96.0;
const _iconSize = 24.0;

const _icons = <(String, IconData)>[
  ('arrowDown', LuiIcons.arrowDown),
  ('arrowUp', LuiIcons.arrowUp),
  ('arrowsDownUp', LuiIcons.arrowsDownUp),
  ('bookOpen', LuiIcons.bookOpen),
  ('camera', LuiIcons.camera),
  ('caretUpDown', LuiIcons.caretUpDown),
  ('carrot', LuiIcons.carrot),
  ('check', LuiIcons.check),
  ('image', LuiIcons.image),
  ('pencilSimple', LuiIcons.pencilSimple),
  ('plus', LuiIcons.plus),
  ('stack', LuiIcons.stack),
  ('trash', LuiIcons.trash),
  ('x', LuiIcons.x),
];

/// Every bundled Phosphor icon, in the `text` role.
@widgetbook.UseCase(name: 'icons', type: LuiIcons, path: '[Foundations]')
Widget icons(BuildContext context) {
  final theme = context.luiTheme;
  return FoundationPage(
    title: 'Icons',
    children: [
      Wrap(
        spacing: LuiSpacing.spacing300,
        runSpacing: LuiSpacing.spacing300,
        children: [
          for (final (name, icon) in _icons)
            SizedBox(
              width: _sampleWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: LuiSpacing.spacing100,
                children: [
                  Icon(icon, size: _iconSize, color: theme.colors.text),
                  TokenLabel(name: name),
                ],
              ),
            ),
        ],
      ),
    ],
  );
}
