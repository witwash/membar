import 'package:material_ui/material_ui.dart';
import 'package:membar/libraries/libraries.dart';
import 'package:membar/recipes/recipes.dart';

/// The screen that creates, renames and deletes libraries.
///
/// It reads the same [RecipesBloc] as the recipe screens: deleting a library
/// needs the libraries, the recipes and the catalog together.
class LibrariesPage extends StatelessWidget {
  /// Creates a [LibrariesPage].
  const LibrariesPage({super.key});

  /// The route that pushes this page.
  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const LibrariesPage());
  }

  @override
  Widget build(BuildContext context) => const LibrariesView();
}
