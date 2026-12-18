import 'package:flutter/widgets.dart';
import 'package:membar/recipes/recipes.dart';

/// The app's home route: the recipe list of the active library.
///
/// It reads the one [RecipesBloc] that `App` provides above the navigator.
class RecipesPage extends StatelessWidget {
  /// Creates a [RecipesPage].
  const RecipesPage({super.key});

  @override
  Widget build(BuildContext context) => const RecipesView();
}
