import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/ui/ui.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// A single recipe, rendered read-only: its core fields plus one row per schema
/// field its library declares, in schema order.
///
/// The library is the one `RecipeDetailsPage` resolved when the screen opened,
/// so the schema on screen cannot change while the screen is open.
class RecipeDetailsView extends StatefulWidget {
  /// Creates a [RecipeDetailsView] for [recipe], described by [library]'s
  /// schema.
  const RecipeDetailsView({
    required this.recipe,
    required this.library,
    super.key,
  });

  /// The recipe this screen was opened on.
  final Recipe recipe;

  /// The library whose schema describes [recipe]'s field values.
  final Library library;

  @override
  State<RecipeDetailsView> createState() => _RecipeDetailsViewState();
}

class _RecipeDetailsViewState extends State<RecipeDetailsView> {
  var _deleteFailed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The resolved recipe is only the starting point: an edit saved from the
    // editor lands in the bloc, and this screen is what the editor pops back
    // to. Falling back to it covers the frame in which it has been deleted.
    final state = context.watch<RecipesBloc>().state;
    final recipe = state.recipes.firstWhere(
      (it) => it.id == widget.recipe.id,
      orElse: () => widget.recipe,
    );

    final schemaFields = <(FieldDefinition, String)>[
      for (final field in widget.library.fields)
        if (schemaFieldText(context, field, recipe) case final value?)
          (field, value),
    ];

    return RecipesMutationListener(
      mutation: RecipesMutation.recipeDeleted,
      onSuccess: (_) => Navigator.of(context).pop(),
      onFailure: () => setState(() => _deleteFailed = true),
      child: FScaffold(
        header: FHeader.nested(
          title: Text(recipe.name),
          prefixes: [
            FHeaderAction.back(onPress: () => Navigator.of(context).pop()),
          ],
          suffixes: [
            FHeaderAction(
              icon: const Icon(FLucideIcons.pencil),
              semanticsLabel: l10n.recipeEditLabel,
              onPress: () => RecipeEditorPage.open(
                context,
                libraryId: widget.library.id,
                recipeId: recipe.id,
              ),
            ),
            FHeaderAction(
              icon: const Icon(FLucideIcons.trash2),
              semanticsLabel: l10n.recipeDeleteLabel,
              onPress: () => unawaited(_delete(recipe)),
            ),
          ],
        ),
        child: ListView(
          children: [
            if (_deleteFailed) FailureBanner(l10n.recipeDeleteFailure),
            Center(
              child: RecipeImage(
                path: state.imagePath(recipe.imageFileName),
                semanticLabel: l10n.recipePhotoLabel(recipe.name),
                size: 120,
              ),
            ),
            if (schemaFields.isNotEmpty)
              _Section(
                title: l10n.recipeDetailsSectionTitle,
                children: [
                  for (final (field, value) in schemaFields)
                    _LabelledValue(
                      label: field.label,
                      child: SchemaFieldValue(field: field, value: value),
                    ),
                ],
              ),
            if (recipe.ingredients.isNotEmpty)
              _Section(
                title: l10n.recipeIngredientsSectionTitle,
                children: [
                  for (final ingredient in recipe.ingredients)
                    if (ingredientLine(state, ingredient) case final line?)
                      Text(line),
                ],
              ),
            if (recipe.steps.isNotEmpty)
              _Section(
                title: l10n.recipeStepsSectionTitle,
                children: [
                  for (final (index, step) in recipe.steps.indexed)
                    Text('${index + 1}. $step'),
                ],
              ),
            if (recipe.tags.isNotEmpty)
              _Section(
                title: l10n.recipeTagsSectionTitle,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in recipe.tags) FBadge(child: Text(tag)),
                    ],
                  ),
                ],
              ),
            if (recipe.notes.isNotEmpty)
              _Section(
                title: l10n.recipeNotesSectionTitle,
                children: [Text(recipe.notes)],
              ),
            RecipeStatsSection(recipeId: recipe.id),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(Recipe recipe) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.recipeDeleteDialogTitle(recipe.name),
      description: l10n.recipeDeleteDialogDescription,
      confirmLabel: l10n.recipeDeleteDialogConfirm,
      cancelLabel: l10n.recipeDeleteDialogCancel,
    );
    if (!confirmed || !mounted) return;

    setState(() => _deleteFailed = false);
    context.read<RecipesBloc>().add(RecipesRecipeDeleted(recipe.id));
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [SectionTitle(title), ...children],
      ),
    );
  }
}

class _LabelledValue extends StatelessWidget {
  const _LabelledValue({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          label,
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        child,
      ],
    );
  }
}
