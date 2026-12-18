import 'package:material_ui/material_ui.dart';
import 'package:membar/libraries/libraries.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// The screen that adds, edits and deletes the fields one library declares.
class LibraryFieldsPage extends StatelessWidget {
  /// Creates a [LibraryFieldsPage] for the library carrying [libraryId].
  const LibraryFieldsPage({required this.libraryId, super.key});

  /// The route that pushes this page for the library carrying [libraryId].
  static Route<void> route({required String libraryId}) {
    return MaterialPageRoute<void>(
      builder: (_) => LibraryFieldsPage(libraryId: libraryId),
    );
  }

  /// The id of the library whose fields are edited. An id rather than the
  /// library itself, because this screen is what changes it.
  final String libraryId;

  @override
  Widget build(BuildContext context) {
    return RecipesLookup<Library>(
      resolve: (state) => state.libraryById(libraryId),
      builder: (_, _) => LibraryFieldsView(libraryId: libraryId),
    );
  }
}
