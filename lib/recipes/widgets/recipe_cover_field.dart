import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/ui/ui.dart';

/// The recipe editor's cover photo control: a preview, the buttons that add,
/// change or remove it, and the reason the last pick failed.
///
/// It reads [RecipeCoverCubit] for the photo and [RecipesBloc] to resolve a
/// stored file name and to know whether a save is in flight.
class RecipeCoverField extends StatefulWidget {
  /// Creates a [RecipeCoverField].
  const RecipeCoverField({super.key});

  @override
  State<RecipeCoverField> createState() => _RecipeCoverFieldState();
}

class _RecipeCoverFieldState extends State<RecipeCoverField> {
  static const _previewSize = 120.0;

  // Remove takes its own button out of the tree, so focus moves to the one
  // that adds a photo instead of being lost.
  final _pickFocus = FocusNode();

  @override
  void dispose() {
    _pickFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cover = context.watch<RecipeCoverCubit>().state;
    final keptPath = context.select<RecipesBloc, String?>(
      (bloc) => bloc.state.imagePath(cover.keptFileName),
    );
    final saving = context.select<RecipesBloc, bool>(
      (bloc) => bloc.state.isSavingRecipe,
    );
    final picking = cover.status == RecipeCoverStatus.picking;
    final enabled = !picking && !saving;

    return BlocListener<RecipeCoverCubit, RecipeCoverState>(
      // The preview's label stays "Cover photo", so a new photo would
      // otherwise appear without a screen reader saying anything.
      listenWhen: (previous, current) =>
          current.pickedPath != null &&
          current.pickedPath != previous.pickedPath,
      listener: (context, _) => unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          context.l10n.recipeEditorPhotoAdded,
          Directionality.of(context),
        ),
      ),
      child: Column(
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
          // A Wrap, so the two buttons stack at large text sizes instead of
          // overflowing the screen.
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.spacing100,
            runSpacing: AppSpacing.spacing100,
            children: [
              FButton(
                variant: FButtonVariant.outline,
                mainAxisSize: MainAxisSize.min,
                focusNode: _pickFocus,
                prefix: const Icon(LuiIcons.camera),
                onPress: enabled ? _pick : null,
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
                  prefix: const Icon(LuiIcons.trash),
                  onPress: enabled ? _remove : null,
                  child: Text(l10n.recipeEditorPhotoRemove),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pick() async {
    final cubit = context.read<RecipeCoverCubit>();
    final source = await showPhotoSourceSheet(context);
    if (source == null) return;
    await cubit.pick(source);
  }

  void _remove() {
    context.read<RecipeCoverCubit>().remove();
    _pickFocus.requestFocus();
  }
}
