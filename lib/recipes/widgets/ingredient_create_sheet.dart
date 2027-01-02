import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/ui/ui.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// Adds an ingredient from inside the recipe editor: a name and a default
/// unit, in the ingredient library the recipe's rows draw from.
///
/// A sheet rather than a pushed page, so the editor underneath keeps its
/// controllers and its dirty check untouched.
class IngredientCreateSheet extends StatefulWidget {
  /// Creates an [IngredientCreateSheet] whose name field starts as [name].
  const IngredientCreateSheet({
    required this.name,
    required this.ingredientLibraryId,
    super.key,
  });

  /// Opens the sheet with its name field prefilled with [name].
  ///
  /// Resolves to the entry the row should use, or null when the sheet was
  /// dismissed. The sheet's route sits above the provider, so the bloc is
  /// re-provided here.
  static Future<CatalogIngredient?> show(
    BuildContext context, {
    required String name,
    required String ingredientLibraryId,
  }) {
    final bloc = context.read<RecipesBloc>();
    return showFSheet<CatalogIngredient>(
      context: context,
      side: FLayout.btt,
      // Sized to its content, which scrolls when the keyboard leaves it less.
      mainAxisMaxRatio: null,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: IngredientCreateSheet(
          name: name,
          ingredientLibraryId: ingredientLibraryId,
        ),
      ),
    );
  }

  /// What the name field starts as: whatever was typed into the row.
  final String name;

  /// The id of the ingredient library the entry is reused from or created in.
  final String ingredientLibraryId;

  @override
  State<IngredientCreateSheet> createState() => _IngredientCreateSheetState();
}

class _IngredientCreateSheetState extends State<IngredientCreateSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.name);
  final _unitController = DefaultUnitController();
  var _saveFailed = false;
  CatalogIngredient? _pending;

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.luiTheme;
    final saving = context.select<RecipesBloc, bool>(
      (bloc) =>
          bloc.state.mutation == RecipesMutation.ingredientSaved &&
          bloc.state.mutationStatus == RecipesMutationStatus.loading,
    );

    return RecipesMutationListener(
      mutation: RecipesMutation.ingredientSaved,
      onSuccess: (_) {
        if (_pending case final entry?) Navigator.of(context).pop(entry);
      },
      onFailure: () => setState(() => _saveFailed = true),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.background,
          border: Border(top: BorderSide(color: theme.colors.border)),
        ),
        child: SingleChildScrollView(
          padding: LuiInsets.sheetContent,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: LuiSpacing.spacing200,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.ingredientCreateTitle,
                    style: theme.typography.title3.copyWith(
                      color: theme.colors.text,
                    ),
                  ),
                ),
                if (_saveFailed)
                  FailureBanner(l10n.ingredientCreateSaveFailure),
                FTextFormField(
                  label: Text(l10n.ingredientCreateNameLabel),
                  control: FTextFieldControl.managed(
                    controller: _nameController,
                  ),
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? l10n.ingredientCreateNameRequiredError
                      : null,
                ),
                ListenableBuilder(
                  listenable: _nameController,
                  builder: (context, _) {
                    final (existing, ingredientLibraryName) = context
                        .select<RecipesBloc, (CatalogIngredient?, String)>(
                          (bloc) => (
                            bloc.state.ingredientNamed(
                              _nameController.text,
                              ingredientLibraryId: widget.ingredientLibraryId,
                            ),
                            bloc.state
                                    .ingredientLibraryById(
                                      widget.ingredientLibraryId,
                                    )
                                    ?.name ??
                                '',
                          ),
                        );
                    // While the typed name matches an entry, the unit shows
                    // that entry's and cannot change, so the user sees what
                    // reuse will give them before saving.
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: LuiSpacing.spacing100,
                      children: [
                        if (existing != null)
                          Text(
                            l10n.ingredientCreateReuseNote(
                              existing.name,
                              ingredientLibraryName,
                            ),
                            style: theme.typography.body.copyWith(
                              color: theme.colors.text,
                            ),
                          ),
                        DefaultUnitField(
                          controller: _unitController,
                          locked: existing != null,
                          lockedUnit: existing?.defaultUnit,
                        ),
                      ],
                    );
                  },
                ),
                LuiButton(
                  label: l10n.ingredientCreateSaveLabel,
                  onPressed: saving ? null : _save,
                ),
                LuiButton(
                  label: l10n.ingredientCreateCancelLabel,
                  variant: LuiButtonVariant.secondary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final bloc = context.read<RecipesBloc>();
    final existing = bloc.state.ingredientNamed(
      _nameController.text,
      ingredientLibraryId: widget.ingredientLibraryId,
    );

    // Reusing an existing entry is the same act as picking it from the list.
    if (existing != null) {
      Navigator.of(context).pop(existing);
      return;
    }

    final entry = CatalogIngredient(
      name: _nameController.text,
      defaultUnit: _unitController.unit,
      ingredientLibraryId: widget.ingredientLibraryId,
    );
    setState(() {
      _saveFailed = false;
      _pending = entry;
    });
    bloc.add(RecipesIngredientSaved(entry));
  }
}
