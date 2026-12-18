import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:membar/l10n/l10n.dart';
import 'package:membar/recipes/recipes.dart';
import 'package:membar/ui/ui.dart';

/// Resolves what a page was opened on from [RecipesBloc] state, by id.
///
/// Until the bloc has loaded it shows a progress indicator, so a page opened
/// before the first snapshot waits rather than leaves. After that, [resolve]
/// runs, and the first value it returns is kept for the life of the page: a
/// later state, such as a save or a delete in flight, never swaps or pulls out
/// what the page was built on. A screen that should follow the live data reads
/// it from the bloc itself.
///
/// When [resolve] returns null, the page pops and a toast says the item no
/// longer exists.
class RecipesLookup<T extends Object> extends StatefulWidget {
  /// Creates a [RecipesLookup] that builds [builder] on what [resolve] finds.
  const RecipesLookup({
    required this.resolve,
    required this.builder,
    super.key,
  });

  /// Finds the page's data in a loaded state, or returns null when an id
  /// resolves to nothing.
  final T? Function(RecipesState state) resolve;

  /// Builds the page on the resolved value.
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<RecipesLookup<T>> createState() => _RecipesLookupState<T>();
}

class _RecipesLookupState<T extends Object> extends State<RecipesLookup<T>> {
  T? _value;
  var _missed = false;

  @override
  Widget build(BuildContext context) {
    if (_value case final value?) return widget.builder(context, value);

    final state = context.watch<RecipesBloc>().state;
    if (state.status case RecipesStatus.initial || RecipesStatus.loading) {
      return const _Waiting();
    }
    if (widget.resolve(state) case final value?) {
      _value = value;
      return widget.builder(context, value);
    }
    if (!_missed) {
      _missed = true;
      // Popping during build would unmount this route mid-frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => _leave());
    }
    return const _Waiting();
  }

  void _leave() {
    if (!mounted) return;
    // The toaster sits above the navigator, so the toast outlives the pop.
    showRefusalToast(context, title: context.l10n.pageItemMissingToast);
    Navigator.of(context).maybePop();
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) {
    return const FScaffold(child: Center(child: FProgress()));
  }
}
