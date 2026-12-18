import 'package:material_ui/material_ui.dart';
import 'package:membar/ingredients/ingredients.dart';
import 'package:membar/recipes/recipes.dart';

/// The screen that curates the ingredients catalog.
///
/// It reads the same [RecipesBloc] as the recipe screens: deciding whether an
/// entry can be deleted needs the recipes and the catalog together.
class IngredientsPage extends StatelessWidget {
  /// Creates an [IngredientsPage].
  const IngredientsPage({super.key});

  /// The route that pushes this page.
  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const IngredientsPage());
  }

  @override
  Widget build(BuildContext context) => const IngredientsView();
}
