import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _swatchSize = 48.0;

final _roles = <(String, Color Function(LuiColors))>[
  ('background', (c) => c.background),
  ('surface', (c) => c.surface),
  ('surfaceSunken', (c) => c.surfaceSunken),
  ('track', (c) => c.track),
  ('border', (c) => c.border),
  ('borderStrong', (c) => c.borderStrong),
  ('inputBorder', (c) => c.inputBorder),
  ('inputBorderStrong', (c) => c.inputBorderStrong),
  ('divider', (c) => c.divider),
  ('text', (c) => c.text),
  ('textSecondary', (c) => c.textSecondary),
  ('textMuted', (c) => c.textMuted),
  ('textSubtle', (c) => c.textSubtle),
  ('accent', (c) => c.accent),
  ('accentText', (c) => c.accentText),
  ('accentBorder', (c) => c.accentBorder),
  ('focusRing', (c) => c.focusRing),
  ('accentIcon', (c) => c.accentIcon),
  ('accentMark', (c) => c.accentMark),
  ('accentTint', (c) => c.accentTint),
  ('success', (c) => c.success),
  ('successText', (c) => c.successText),
  ('successStrong', (c) => c.successStrong),
  ('successTint', (c) => c.successTint),
  ('danger', (c) => c.danger),
  ('dangerText', (c) => c.dangerText),
  ('dangerTint', (c) => c.dangerTint),
];

/// Every color role, dark beside light, each on its own theme's background
/// so a translucent role reads as it will in the app.
@widgetbook.UseCase(name: 'roles', type: LuiColors, path: '[Foundations]')
Widget colorRoles(BuildContext context) {
  return GalleryPage(
    title: 'Color roles',
    children: [
      for (final (name, role) in _roles)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: LuiSpacing.spacing100,
          children: [
            TokenLabel(name: name),
            Row(
              spacing: LuiSpacing.spacing200,
              children: [
                Expanded(
                  child: _Swatch(
                    themeName: 'Dark',
                    color: role(LuiColors.dark),
                    background: LuiColors.dark.background,
                  ),
                ),
                Expanded(
                  child: _Swatch(
                    themeName: 'Light',
                    color: role(LuiColors.light),
                    background: LuiColors.light.background,
                  ),
                ),
              ],
            ),
          ],
        ),
    ],
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.themeName,
    required this.color,
    required this.background,
  });

  final String themeName;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final theme = context.luiTheme;
    return Row(
      spacing: LuiSpacing.spacing150,
      children: [
        Container(
          width: _swatchSize,
          height: _swatchSize,
          padding: const EdgeInsets.all(LuiSpacing.spacing100),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(LuiRadii.radius100),
            boxShadow: theme.shadows.sm,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(LuiRadii.radius50),
            ),
          ),
        ),
        Expanded(
          child: Text(
            '$themeName ${formatColor(color)}',
            style: theme.typography.caption.copyWith(
              color: theme.colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
