import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/ui/ui.dart';

/// The recipe editor's cover photo control: a preview, the buttons that add,
/// change or remove it, and the reason the last pick failed.
///
/// It reads [RecipeCoverCubit] for the photo and [RecipesBloc] to resolve a
/// stored file name and to know whether a save is in flight.
class RecipeCoverField extends StatelessWidget {
  /// Creates a [RecipeCoverField].
  const RecipeCoverField({super.key});

  static const _previewSize = 120.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cover = context.watch<RecipeCoverCubit>().state;
    final keptPath = context.select<RecipesBloc, String?>(
      (bloc) => bloc.state.imagePath(cover.keptFileName),
    );
    final saving = context.select<RecipesBloc, bool>(
      (bloc) =>
          bloc.state.mutation == RecipesMutation.recipeSaved &&
          bloc.state.mutationStatus == RecipesMutationStatus.loading,
    );
    final picking = cover.status == RecipeCoverStatus.picking;
    final enabled = !picking && !saving;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.spacing150,
      children: [
        Center(
          child: picking
              ? const SizedBox.square(
                  dimension: _previewSize,
                  child: Center(child: FProgress()),
                )
              : RecipeImage(
                  path: cover.pickedPath ?? keptPath,
                  semanticLabel: l10n.recipeEditorPhotoPreviewLabel,
                  size: _previewSize,
                ),
        ),
        switch (cover.failure) {
          RecipeCoverFailure.none => const SizedBox.shrink(),
          RecipeCoverFailure.accessDenied => FailureBanner(
            l10n.recipeEditorPhotoAccessDenied,
          ),
          RecipeCoverFailure.other => FailureBanner(
            l10n.recipeEditorPhotoFailure,
          ),
        },
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSpacing.spacing100,
          children: [
            FButton(
              variant: FButtonVariant.outline,
              mainAxisSize: MainAxisSize.min,
              prefix: const Icon(FLucideIcons.camera),
              onPress: enabled ? () => _pick(context) : null,
              child: Text(
                cover.hasPhoto
                    ? l10n.recipeEditorPhotoChange
                    : l10n.recipeEditorPhotoAdd,
              ),
            ),
            if (cover.hasPhoto)
              FButton(
                variant: FButtonVariant.outline,
                mainAxisSize: MainAxisSize.min,
                prefix: const Icon(FLucideIcons.trash2),
                onPress: enabled
                    ? context.read<RecipeCoverCubit>().remove
                    : null,
                child: Text(l10n.recipeEditorPhotoRemove),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _pick(BuildContext context) async {
    final cubit = context.read<RecipeCoverCubit>();
    final source = await showPhotoSourceSheet(context);
    if (source == null) return;
    await cubit.pick(source);
  }
}
