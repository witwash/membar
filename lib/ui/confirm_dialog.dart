import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:material_ui/material_ui.dart';

/// Asks the user to confirm something destructive, resolving to true when they
/// confirm and false when they cancel or dismiss the dialog.
///
/// Every place that asks — leaving a dirty editor, deleting a recipe or an
/// ingredient — gets the same layout and the same button order from here, so
/// none of them can drift into looking like a different kind of question.
Future<bool> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String description,
  required String confirmLabel,
  required String cancelLabel,
}) async {
  final confirmed = await showFDialog<bool>(
    context: context,
    builder: (dialogContext, _, animation) => FDialog(
      animation: animation,
      builder: (context, style) => Padding(
        padding: LuiInsets.dialogContent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: LuiSpacing.spacing200,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: LuiSpacing.spacing100,
              children: [
                Text(title, style: style.titleTextStyle),
                Text(description, style: style.bodyTextStyle),
              ],
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: LuiSpacing.spacing100,
              children: [
                LuiButton(
                  label: confirmLabel,
                  variant: LuiButtonVariant.destructive,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                ),
                LuiButton(
                  label: cancelLabel,
                  variant: LuiButtonVariant.secondary,
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return confirmed ?? false;
}
