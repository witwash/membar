import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:membar/ingredients/ingredients.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/quiz/quiz.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/starter_catalog/starter_catalog.dart';
import 'package:membar/ui/ui.dart';
import 'package:quiz_stats_repository/quiz_stats_repository.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// The recipe list of the active library, with the library switcher in the
/// header and a search field and tag filter above the list.
class RecipesView extends StatelessWidget {
  /// Creates a [RecipesView].
  const RecipesView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<RecipesBloc>().state;
    final library = state.activeLibrary;

    return FScaffold(
      header: FHeader(
        title: library == null
            ? Text(l10n.recipesTitle)
            : LibrarySwitcher(
                libraries: state.libraries,
                activeLibrary: library,
              ),
        suffixes: [
          if (library != null) ...[
            FHeaderAction(
              icon: const Icon(FLucideIcons.carrot),
              semanticsLabel: l10n.ingredientsOpenLabel,
              onPress: () => Navigator.of(context).push(
                IngredientsPage.route(bloc: context.read<RecipesBloc>()),
              ),
            ),
            if (library.template case final template?)
              FHeaderAction(
                icon: const Icon(FLucideIcons.bookOpen),
                semanticsLabel: l10n.starterCatalogOpenLabel,
                onPress: () => _openStarterCatalog(context, library, template),
              ),
            FHeaderAction(
              icon: const Icon(FLucideIcons.plus),
              semanticsLabel: l10n.recipeAddLabel,
              onPress: () => RecipeEditorPage.open(context, library),
            ),
          ],
        ],
      ),
      child: switch ((state.status, library)) {
        (RecipesStatus.failure, _) => Center(
          child: Text(l10n.recipesLoadFailure),
        ),
        // Keying the subtree on the library is what resets forui's managed
        // search control and the scroll position when the library changes.
        (RecipesStatus.success, final Library library) => _RecipeList(
          key: ValueKey(library.id),
          state: state,
          library: library,
        ),
        _ => const Center(child: FProgress()),
      },
    );
  }
}

class _RecipeList extends StatelessWidget {
  const _RecipeList({required this.state, required this.library, super.key});

  final RecipesState state;
  final Library library;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final libraryRecipes = state.libraryRecipes;
    final tags = state.libraryTags;
    final visible = state.visibleRecipes;
    final switchFailed =
        state.mutation == RecipesMutation.librarySelected &&
        state.mutationStatus == RecipesMutationStatus.failure;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A switch that did not take effect leaves the user looking at the
        // library they were already in; without this they would have nothing
        // to tell them why.
        if (switchFailed) FailureBanner(l10n.recipesLibrarySwitchFailure),
        FTextField(
          hint: l10n.recipesSearchHint,
          control: FTextFieldControl.managed(
            onChange: (value) => context.read<RecipesBloc>().add(
              RecipesSearchTermChanged(value.text),
            ),
          ),
        ),
        if (tags.isNotEmpty) ...[
          const SizedBox(height: 12),
          _TagFilter(tags: tags, activeTags: state.activeTags),
        ],
        const SizedBox(height: 12),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: visible.isEmpty
                    ? _EmptyState(
                        title: libraryRecipes.isEmpty
                            ? l10n.recipesEmptyLibraryTitle(library.name)
                            : l10n.recipesNoResultsTitle,
                        description: libraryRecipes.isEmpty
                            ? l10n.recipesEmptyLibraryDescription
                            : l10n.recipesNoResultsDescription,
                        // A blank screen needs a stronger affordance than
                        // the header's `+`; a screen filtered down to
                        // nothing does not, and offering one there would
                        // misread as "nothing exists".
                        onAdd: libraryRecipes.isEmpty
                            ? () => RecipeEditorPage.open(context, library)
                            : null,
                        onBrowse: switch ((
                          libraryRecipes.isEmpty,
                          library.template,
                        )) {
                          (true, final template?) => () => _openStarterCatalog(
                            context,
                            library,
                            template,
                          ),
                          _ => null,
                        },
                      )
                    : FTileGroup.builder(
                        count: visible.length,
                        tileBuilder: (context, index) {
                          return _RecipeListTile(
                            recipe: visible[index],
                            library: library,
                          );
                        },
                      ),
              ),
              // The picker draws its decks from the whole library, so the
              // button stays while a search or tag filter hides recipes.
              if (libraryRecipes.isNotEmpty)
                const PositionedDirectional(
                  end: 0,
                  bottom: AppSpacing.spacing200,
                  child: _QuizButton(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A [RecipeTile] that selects only its own recipe's problematic flag, so a
/// graded card rebuilds the tiles it changes rather than the whole list.
class _RecipeListTile extends StatelessWidget {
  const _RecipeListTile({required this.recipe, required this.library});

  final Recipe recipe;
  final Library library;

  @override
  Widget build(BuildContext context) {
    final problematic = context.select<QuizStatsBloc, bool>(
      (bloc) => bloc.state.statsFor(recipe.id)?.isProblematic ?? false,
    );
    final imagePath = context.select<RecipesBloc, String?>(
      (bloc) => bloc.state.imagePath(recipe.imageFileName),
    );
    return RecipeTile(
      recipe: recipe,
      imagePath: imagePath,
      problematic: problematic,
      onPress: () => Navigator.of(context).push(
        RecipeDetailsPage.route(
          bloc: context.read<RecipesBloc>(),
          recipe: recipe,
          library: library,
        ),
      ),
    );
  }
}

class _QuizButton extends StatelessWidget {
  const _QuizButton();

  @override
  Widget build(BuildContext context) {
    return FButton(
      mainAxisSize: MainAxisSize.min,
      prefix: const Icon(FLucideIcons.layers),
      onPress: () => showQuizDeckSheet(
        context,
        bloc: context.read<RecipesBloc>(),
      ),
      child: Text(context.l10n.quizStartLabel),
    );
  }
}

class _TagFilter extends StatelessWidget {
  const _TagFilter({required this.tags, required this.activeTags});

  final List<String> tags;
  final Set<String> activeTags;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.theme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.recipesTagFilterLabel,
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tag in tags)
              FTappable(
                semanticsLabel: tag,
                selected: activeTags.contains(tag),
                onPress: () => context.read<RecipesBloc>().add(
                  RecipesTagFilterToggled(tag),
                ),
                child: FBadge(
                  variant: activeTags.contains(tag)
                      ? FBadgeVariant.primary
                      : FBadgeVariant.outline,
                  child: Text(tag),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.description,
    this.onAdd,
    this.onBrowse,
  });

  final String title;
  final String description;
  final VoidCallback? onAdd;
  final VoidCallback? onBrowse;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: theme.typography.body.lg),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          if (onAdd case final onAdd?) ...[
            const SizedBox(height: 16),
            FButton(
              mainAxisSize: MainAxisSize.min,
              prefix: const Icon(FLucideIcons.plus),
              onPress: onAdd,
              child: Text(context.l10n.recipeAddLabel),
            ),
          ],
          if (onBrowse case final onBrowse?) ...[
            const SizedBox(height: AppSpacing.spacing100),
            FButton(
              variant: FButtonVariant.outline,
              mainAxisSize: MainAxisSize.min,
              prefix: const Icon(FLucideIcons.bookOpen),
              onPress: onBrowse,
              child: Text(context.l10n.recipesBrowseStarterLabel),
            ),
          ],
        ],
      ),
    );
  }
}

void _openStarterCatalog(
  BuildContext context,
  Library library,
  LibraryTemplate template,
) {
  Navigator.of(context).push(
    StarterCatalogPage.route(
      bloc: context.read<RecipesBloc>(),
      library: library,
      template: template,
    ),
  );
}
