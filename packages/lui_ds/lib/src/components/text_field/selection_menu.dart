import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/components/text_field/selection_handles.dart';
import 'package:lui_ds/src/foundation/interactive.dart';
import 'package:lui_ds/src/foundation/state_style.dart';
import 'package:lui_ds/src/foundation/tap_target.dart';
import 'package:lui_ds/src/theme/theme.dart';
import 'package:lui_ds/src/tokens/radii.dart';
import 'package:lui_ds/src/tokens/spacing.dart';

/// The row of text actions, such as Copy and Paste, next to a selection.
///
/// It sits above the selection, or below when there is no room, and scrolls
/// sideways when its actions are wider than the screen. Flutter words the
/// actions, through [WidgetsLocalizations].
class SelectionMenu extends StatelessWidget {
  /// Creates a menu of [items] at [anchors].
  const SelectionMenu({required this.anchors, required this.items, super.key});

  /// Where the selection is, in global coordinates.
  final TextSelectionToolbarAnchors anchors;

  /// The actions. One with no label to show is left out.
  final List<ContextMenuButtonItem> items;

  static const double _gap = LuiSpacing.spacing100;

  /// An [EditableText.contextMenuBuilder] that shows the system's own menu
  /// where the platform has one, and this one elsewhere.
  ///
  /// iOS asks the user to allow every paste that does not come from its menu.
  static Widget forEditable(BuildContext context, EditableTextState state) {
    return SystemContextMenu.isSupportedByField(state)
        ? SystemContextMenu.editableText(editableTextState: state)
        : SelectionMenu(
            anchors: state.contextMenuAnchors,
            items: state.contextMenuButtonItems,
          );
  }

  static String? _labelOf(BuildContext context, ContextMenuButtonItem item) {
    final l10n = WidgetsLocalizations.of(context);
    return item.label ??
        switch (item.kind) {
          ContextMenuButtonKind.cut => l10n.cutButtonLabel,
          ContextMenuButtonKind.copy => l10n.copyButtonLabel,
          ContextMenuButtonKind.paste => l10n.pasteButtonLabel,
          ContextMenuButtonKind.selectAll => l10n.selectAllButtonLabel,
          ContextMenuButtonKind.lookUp => l10n.lookUpButtonLabel,
          ContextMenuButtonKind.searchWeb => l10n.searchWebButtonLabel,
          ContextMenuButtonKind.share => l10n.shareButtonLabel,
          _ => null,
        };
  }

  @override
  Widget build(BuildContext context) {
    final actions = [
      for (final item in items)
        if (_labelOf(context, item) case final label?)
          _MenuAction(label: label, onPressed: item.onPressed),
    ];
    if (actions.isEmpty) return const SizedBox.shrink();

    final theme = context.luiTheme;
    final padding = MediaQuery.paddingOf(context) + const EdgeInsets.all(_gap);
    final above = anchors.primaryAnchor;
    final below = anchors.secondaryAnchor ?? above;
    final origin = padding.topLeft;

    return Padding(
      padding: padding,
      child: CustomSingleChildLayout(
        delegate: TextSelectionToolbarLayoutDelegate(
          anchorAbove: above - const Offset(0, _gap) - origin,
          anchorBelow:
              below +
              const Offset(0, SelectionHandles.dimension + _gap) -
              origin,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.surface,
            borderRadius: BorderRadius.circular(LuiRadii.radius100),
            boxShadow: theme.shadows.md,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(LuiRadii.radius100),
            // A mouse click would otherwise move the focus from the field to
            // the action, and the field would drop its selection.
            child: ExcludeFocus(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(mainAxisSize: MainAxisSize.min, children: actions),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuAction extends StatelessWidget {
  const _MenuAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.luiTheme;
    final text = theme.colors.text;

    return LuiInteractive(
      onPressed: onPressed,
      builder: (context, states) => Container(
        constraints: const BoxConstraints(
          minWidth: LuiTapTarget.minDimension,
          minHeight: LuiTapTarget.minDimension,
        ),
        padding: const EdgeInsets.symmetric(horizontal: LuiSpacing.spacing175),
        color: states.contains(WidgetState.pressed)
            ? text.withValues(alpha: StateStyle.pressWash)
            : states.contains(WidgetState.hovered)
            ? text.withValues(alpha: StateStyle.hoverWash)
            : null,
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            style: theme.typography.bodyLarge.copyWith(color: text),
          ),
        ),
      ),
    );
  }
}
