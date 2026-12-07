import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/quiz/quiz.dart';
import 'package:membar/ui/ui.dart';
import 'package:recipes_repository/recipes_repository.dart';

/// The quiz screen: the card on top of the deck and the buttons grading it,
/// or the summary once the pass is finished.
class QuizView extends StatelessWidget {
  /// Creates a [QuizView].
  const QuizView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<QuizBloc>().state;

    return PopScope(
      // Leaving freely while nothing is at stake keeps the iOS edge swipe
      // working; only a pass with grades in it asks first.
      canPop: state.isFinished || !state.hasGradedInPass,
      onPopInvokedWithResult: (didPop, _) =>
          unawaited(_onPopInvoked(context, didPop: didPop)),
      child: FScaffold(
        header: FHeader.nested(
          title: Text(l10n.quizTitle),
          prefixes: [
            FHeaderAction.back(onPress: () => Navigator.of(context).maybePop()),
          ],
        ),
        // The scaffold pads the sides but not the bottom, so without this
        // the buttons would sit on the home indicator.
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: AppSpacing.spacing200),
          child: switch (state.currentRecipe) {
            final recipe? => _Pass(state: state, recipe: recipe),
            null => const QuizSummary(),
          },
        ),
      ),
    );
  }

  Future<void> _onPopInvoked(
    BuildContext context, {
    required bool didPop,
  }) async {
    if (didPop) return;
    final l10n = context.l10n;
    final leave = await showConfirmDialog(
      context: context,
      title: l10n.quizLeaveTitle,
      // Only first-pass grades are recorded, so a retry pass must not claim
      // its answers are saved.
      description: context.read<QuizBloc>().state.passStart == 0
          ? l10n.quizLeaveDescription
          : l10n.quizLeaveRetryDescription,
      confirmLabel: l10n.quizLeaveConfirm,
      cancelLabel: l10n.quizKeepGoingLabel,
    );
    if (leave && context.mounted) Navigator.of(context).pop();
  }
}

class _Pass extends StatefulWidget {
  const _Pass({required this.state, required this.recipe});

  final QuizState state;
  final Recipe recipe;

  @override
  State<_Pass> createState() => _PassState();
}

class _PassState extends State<_Pass> {
  // A new key per card, across passes too, so the next card never inherits
  // the last one's drag, fly-off or focus.
  var _card = GlobalKey<QuizCardState>();

  @override
  void didUpdateWidget(_Pass oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.state;
    final current = widget.state;
    if (old.passStart != current.passStart || old.index != current.index) {
      _card = GlobalKey<QuizCardState>();
    }
  }

  void _grade({required bool remembered}) =>
      _card.currentState?.grade(remembered: remembered);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = widget.state;
    final flipped = state.flipped;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.spacing200,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.quizProgressLabel(state.index + 1, state.deck.length),
            textAlign: TextAlign.center,
          ),
        ),
        Expanded(
          child: QuizCard(
            key: _card,
            recipe: widget.recipe,
            flipped: flipped,
          ),
        ),
        Row(
          spacing: AppSpacing.spacing100,
          children: [
            Expanded(
              child: FButton(
                variant: FButtonVariant.outline,
                prefix: const Icon(FLucideIcons.x),
                onPress: flipped ? () => _grade(remembered: false) : null,
                child: Text(l10n.quizForgotLabel),
              ),
            ),
            Expanded(
              child: FButton(
                prefix: const Icon(FLucideIcons.check),
                onPress: flipped ? () => _grade(remembered: true) : null,
                child: Text(l10n.quizRememberedLabel),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
