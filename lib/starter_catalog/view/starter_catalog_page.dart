import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/starter_catalog/starter_catalog.dart';
import 'package:recipes_repository/recipes_repository.dart';
import 'package:starter_recipes_repository/starter_recipes_repository.dart';

/// The bundled starter recipes of the library carrying [libraryId], offered
/// for import into it.
///
/// The set offered is the library's own template, so a library created
/// without one counts as missing.
class StarterCatalogPage extends StatelessWidget {
  /// Creates a [StarterCatalogPage] importing into the library carrying
  /// [libraryId].
  const StarterCatalogPage({required this.libraryId, super.key});

  /// The route that pushes the starter recipes of the library carrying
  /// [libraryId].
  static Route<void> route({required String libraryId}) {
    return MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'starter-catalog'),
      builder: (_) => StarterCatalogPage(libraryId: libraryId),
    );
  }

  /// The id of the library the picked recipes are imported into.
  final String libraryId;

  @override
  Widget build(BuildContext context) {
    return RecipesLookup<({Library library, LibraryTemplate template})>(
      resolve: (state) {
        if (state.libraryById(libraryId) case final library?) {
          if (library.template case final template?) {
            return (library: library, template: template);
          }
        }
        return null;
      },
      builder: (_, resolved) => BlocProvider(
        create: (context) => StarterCatalogBloc(
          starterRecipesRepository: context.read<StarterRecipesRepository>(),
          template: resolved.template,
        )..add(const StarterCatalogRequested()),
        child: StarterCatalogView(
          library: resolved.library,
          template: resolved.template,
        ),
      ),
    );
  }
}
