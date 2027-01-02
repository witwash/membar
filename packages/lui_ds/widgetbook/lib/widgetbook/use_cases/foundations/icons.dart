import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _sampleWidth = 96.0;
const _iconSize = 24.0;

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
          for (final MapEntry(key: name, value: icon)
              in LuiIcons.byName.entries)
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
