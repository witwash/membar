import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/app/router/routes.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/quiz/quiz.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';

/// Opens the [QuizDeckSheet], completing once it closes.
///
/// `App` provides [bloc] above the navigator, so the sheet's route could read
/// it directly; it is still re-provided here until the overlays move off
/// routes.
Future<void> showQuizDeckSheet(
  BuildContext context, {
  required RecipesBloc bloc,
}) {
  return showFSheet<void>(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: null,
    builder: (_) =>
        BlocProvider.value(value: bloc, child: const QuizDeckSheet()),
  );
}

/// Chooses which recipes of the active library a quiz covers: one
/// [QuizDeckMode], optionally narrowed to one tag, with the count each mode
/// would cover.
///
/// It always opens on [QuizDeckMode.all] with no tag. The choice is too
/// short-lived to outlive the sheet, so it is kept in widget state.
class QuizDeckSheet extends StatefulWidget {
  /// Creates a [QuizDeckSheet].
  const QuizDeckSheet({super.key});

  @override
  State<QuizDeckSheet> createState() => _QuizDeckSheetState();
}

class _QuizDeckSheetState extends State<QuizDeckSheet> {
  QuizDeckMode _mode = QuizDeckMode.all;
  String? _tag;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.luiTheme;
    final recipesState = context.watch<RecipesBloc>().state;
    final stats = context.watch<QuizStatsBloc>().state.stats;
    final libraryRecipes = recipesState.libraryRecipes;
    final tags = recipesState.libraryTags;
    final decks = [
      for (final mode in QuizDeckMode.values)
        quizDeck(
          libraryRecipes: libraryRecipes,
          stats: stats,
          mode: mode,
          tag: _tag,
        ),
    ];
    final deck = decks[_mode.index];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.background,
        border: Border(top: BorderSide(color: theme.colors.border)),
      ),
      child: SingleChildScrollView(
        padding: LuiInsets.sheetContent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: LuiSpacing.spacing200,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.quizDeckTitle,
                style: theme.typography.title3.copyWith(
                  color: theme.colors.text,
                ),
              ),
            ),
            FSelectTileGroup<QuizDeckMode>(
              control: FMultiValueControl.managedRadio(
                initial: _mode,
                onChange: (modes) => setState(() => _mode = modes.single),
              ),
              children: [
                for (final mode in QuizDeckMode.values)
                  FSelectTile<QuizDeckMode>(
                    value: mode,
                    title: Text(_modeLabel(l10n, mode)),
                    details: Text(
                      l10n.quizDeckModeCount(decks[mode.index].length),
                    ),
                  ),
              ],
            ),
            if (tags.isNotEmpty)
              // Clearing goes through the clear button rather than a
              // null-valued item: items are keyed by label, so a tag spelled
              // like that item would replace it.
              FSelect<String>(
                label: Text(l10n.quizDeckTagLabel),
                hint: l10n.quizDeckAnyTag,
                clearable: true,
                items: {for (final tag in tags) tag: tag},
                control: FSelectControl.lifted(
                  value: _tag,
                  onChange: (tag) => setState(() => _tag = tag),
                ),
              ),
            FButton(
              onPress: deck.isEmpty
                  ? null
                  : () => _closeAndGo(
                      QuizRoute(ids: [for (final recipe in deck) recipe.id]),
                    ),
              child: Text(l10n.quizDeckStartLabel),
            ),
            FButton(
              variant: FButtonVariant.ghost,
              onPress: () => _closeAndGo(const QuizStatsRoute()),
              child: Text(l10n.quizDeckViewStatsLabel),
            ),
          ],
        ),
      ),
    );
  }

  // The sheet's context is gone once it pops, so the router is captured
  // first.
  void _closeAndGo(GoRouteData route) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go(route.location);
  }

  static String _modeLabel(AppLocalizations l10n, QuizDeckMode mode) =>
      switch (mode) {
        QuizDeckMode.all => l10n.quizDeckModeAll,
        QuizDeckMode.problematic => l10n.quizDeckModeProblematic,
        QuizDeckMode.newest => l10n.quizDeckModeNewest,
        QuizDeckMode.neverQuizzed => l10n.quizDeckModeNeverQuizzed,
      };
}
