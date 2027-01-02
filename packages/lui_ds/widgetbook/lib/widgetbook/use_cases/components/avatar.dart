import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The avatar with one and two initials.
@widgetbook.UseCase(name: 'initials', type: LuiAvatar, path: '[Components]')
Widget avatarInitials(BuildContext context) {
  return const GalleryPage(
    title: 'Avatar initials',
    children: [
      Sample(
        name: 'one',
        child: LuiAvatar(initials: 'M', semanticLabel: 'Mara'),
      ),
      Sample(
        name: 'two',
        child: LuiAvatar(initials: 'MK', semanticLabel: 'Mara K.'),
      ),
    ],
  );
}
