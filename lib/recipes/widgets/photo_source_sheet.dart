import 'package:cover_photo_picker/cover_photo_picker.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/l10n/l10n.dart';

/// Asks where a cover photo comes from: the camera or the photo library.
///
/// Resolves to the chosen source, or null when the sheet was dismissed.
Future<CoverPhotoSource?> showPhotoSourceSheet(BuildContext context) {
  return showFSheet<CoverPhotoSource>(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: null,
    builder: (_) => const _PhotoSourceSheet(),
  );
}

class _PhotoSourceSheet extends StatelessWidget {
  const _PhotoSourceSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.luiTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.background,
        border: Border(top: BorderSide(color: theme.colors.border)),
      ),
      child: SingleChildScrollView(
        padding: LuiInsets.sheetContent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: LuiSpacing.spacing200,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.recipePhotoSourceTitle,
                style: theme.typography.title3.copyWith(
                  color: theme.colors.text,
                ),
              ),
            ),
            FItemGroup(
              children: [
                FItem(
                  prefix: const Icon(LuiIcons.camera),
                  title: Text(l10n.recipePhotoSourceCamera),
                  onPress: () =>
                      Navigator.of(context).pop(CoverPhotoSource.camera),
                ),
                FItem(
                  prefix: const Icon(LuiIcons.image),
                  title: Text(l10n.recipePhotoSourceGallery),
                  onPress: () =>
                      Navigator.of(context).pop(CoverPhotoSource.gallery),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
