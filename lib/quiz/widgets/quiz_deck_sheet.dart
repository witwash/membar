import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/quiz/quiz.dart';
import 'package:membar/quiz_stats/quiz_stats.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/ui/ui.dart';

/// Opens the [QuizDeckSheet], completing once it closes.
///
/// The sheet's route sits above the providers, so [bloc] and [statsBloc] are
/// re-provided here.
Future<void> showQuizDeckSheet(
  BuildContext context, {
  required RecipesBloc bloc,
  required QuizStatsBloc statsBloc,
}) {
  return showFSheet<void>(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: null,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: bloc),
        BlocProvider.value(value: statsBloc),
      ],
      child: const QuizDeckSheet(),
    ),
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
    final theme = context.theme;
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
        padding: AppInsets.sheetContent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.spacing200,
          children: [
            Text(l10n.quizDeckTitle, style: theme.typography.display.xs),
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
                  : () {
                      // The sheet's context is gone once it pops, so the
                      // navigator and the bloc are captured first.
                      final navigator = Navigator.of(context);
                      final bloc = context.read<RecipesBloc>();
                      navigator
                        ..pop()
                        ..push(QuizPage.route(bloc: bloc, recipes: deck));
                    },
              child: Text(l10n.quizDeckStartLabel),
            ),
            FButton(
              variant: FButtonVariant.ghost,
              onPress: () {
                final navigator = Navigator.of(context);
                final route = QuizStatsPage.route(
                  bloc: context.read<RecipesBloc>(),
                  statsBloc: context.read<QuizStatsBloc>(),
                );
                navigator
                  ..pop()
                  ..push(route);
              },
              child: Text(l10n.quizDeckViewStatsLabel),
            ),
          ],
        ),
      ),
    );
  }

  static String _modeLabel(AppLocalizations l10n, QuizDeckMode mode) =>
      switch (mode) {
        QuizDeckMode.all => l10n.quizDeckModeAll,
        QuizDeckMode.problematic => l10n.quizDeckModeProblematic,
        QuizDeckMode.newest => l10n.quizDeckModeNewest,
        QuizDeckMode.neverQuizzed => l10n.quizDeckModeNeverQuizzed,
      };
}
