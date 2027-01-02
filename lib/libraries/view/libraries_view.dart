import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/app/router/routes.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/libraries/libraries.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/ui/ui.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// Every library in stored order, with how many fields it declares and how
/// many recipes it holds, plus the actions that create, rename and delete one.
///
/// It dispatches nothing itself: each sheet it opens reports its own outcome.
class LibrariesView extends StatefulWidget {
  /// Creates a [LibrariesView].
  const LibrariesView({super.key});

  @override
  State<LibrariesView> createState() => _LibrariesViewState();
}

class _LibrariesViewState extends State<LibrariesView> {
  FToasterEntry? _refusalToast;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<RecipesBloc>().state;
    final libraries = state.libraries;

    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.librariesTitle),
        prefixes: [
          LuiIconButton(
            icon: LuiIcons.arrowLeft,
            semanticLabel: l10n.backLabel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
        suffixes: [
          LuiIconButton(
            icon: LuiIcons.plus,
            semanticLabel: l10n.librariesAddLabel,
            onPressed: _edit,
          ),
        ],
      ),
      child: FTileGroup.builder(
        count: libraries.length,
        tileBuilder: (context, index) {
          final library = libraries[index];
          return FTile(
            title: Text(library.name),
            subtitle: Text(
              [
                l10n.librariesFieldCount(library.fields.length),
                l10n.librariesRecipeCount(state.recipeCountIn(library.id)),
              ].join(' · '),
            ),
            suffix: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TileIconButton(
                  icon: LuiIcons.pencilSimple,
                  semanticLabel: l10n.librariesRenameLabel(library.name),
                  onPressed: () => _edit(library),
                ),
                TileIconButton(
                  icon: LuiIcons.trash,
                  semanticLabel: l10n.librariesDeleteLabel(library.name),
                  onPressed: () => _delete(library),
                ),
              ],
            ),
            onPress: () => _openFields(library),
          );
        },
      ),
    );
  }

  void _openFields(Library library) {
    _refusalToast?.dismiss();
    LibraryFieldsRoute(libraryId: library.id).go(context);
  }

  void _edit([Library? library]) {
    _refusalToast?.dismiss();
    unawaited(LibraryEditorSheet.show(context, library: library));
  }

  /// Refuses the only library here rather than in the sheet: a deletion needs
  /// a successor to become the active library, and with one library there is
  /// none to offer.
  void _delete(Library library) {
    _refusalToast?.dismiss();
    if (context.read<RecipesBloc>().state.libraries.length == 1) {
      final l10n = context.l10n;
      _refusalToast = showRefusalToast(
        context,
        title: l10n.librariesLastLibraryRefusalTitle(library.name),
        description: l10n.librariesLastLibraryRefusalDescription,
      );
      return;
    }

    unawaited(LibraryDeleteSheet.show(context, library: library));
  }
}
