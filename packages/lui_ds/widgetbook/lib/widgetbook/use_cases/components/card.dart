import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The card on the screen and sunken below it.
@widgetbook.UseCase(name: 'surfaces', type: LuiCard, path: '[Components]')
Widget cardSurfaces(BuildContext context) {
  final theme = context.luiTheme;
  return GalleryPage(
    title: 'Card surfaces',
    children: [
      for (final sunken in [false, true])
        Sample(
          name: sunken ? 'sunken' : 'default',
          child: LuiCard(
            sunken: sunken,
            child: Text(
              'Summer menu · 10 specs',
              style: theme.typography.headline.copyWith(
                color: theme.colors.text,
              ),
            ),
          ),
        ),
    ],
  );
}
