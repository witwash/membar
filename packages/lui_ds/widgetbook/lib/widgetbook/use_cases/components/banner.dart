import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Every banner tone, with a message and without.
@widgetbook.UseCase(name: 'tones', type: LuiBanner, path: '[Components]')
Widget bannerTones(BuildContext context) {
  return const GalleryPage(
    title: 'Banner tones',
    children: [
      Sample(
        name: 'neutral',
        child: LuiBanner.neutral(
          title: 'Close — here is the real one',
          icon: LuiIcons.bookOpen,
          message: '30 ml gin · 30 ml Campari · 30 ml sweet vermouth',
        ),
      ),
      Sample(
        name: 'success',
        child: LuiBanner.success(
          title: 'Spot on.',
          message: 'Stir · Rocks · Orange peel',
        ),
      ),
      Sample(
        name: 'danger',
        child: LuiBanner.danger(
          title: 'The recipe could not be saved.',
          message: 'Your changes are still here.',
        ),
      ),
      Sample(
        name: 'danger, no message',
        child: LuiBanner.danger(title: 'The recipe could not be saved.'),
      ),
    ],
  );
}
