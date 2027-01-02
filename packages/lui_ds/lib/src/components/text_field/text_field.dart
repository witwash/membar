import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/components/text_field/selection_handles.dart';
import 'package:lui_ds/src/components/text_field/selection_magnifier.dart';
import 'package:lui_ds/src/components/text_field/selection_menu.dart';
import 'package:lui_ds/src/foundation/state_style.dart';
import 'package:lui_ds/src/foundation/tap_target.dart';
import 'package:lui_ds/src/icons/icons.dart';
import 'package:lui_ds/src/theme/theme.dart';
import 'package:lui_ds/src/theme/theme_data.dart';
import 'package:lui_ds/src/tokens/colors.dart';
import 'package:lui_ds/src/tokens/radii.dart';
import 'package:lui_ds/src/tokens/spacing.dart';

/// What a [LuiTextField] is for, which decides how it is drawn.
enum LuiTextFieldVariant {
  /// A box for any text.
  standard,

  /// A box with a leading search icon.
  search,

  /// A screen's title, edited in place: larger text with no box.
  title,

  /// A box for a short amount: centered text and a decimal keyboard.
  number,
}

/// A text field, with an optional label above it and an error below.
///
/// It fills the width it is given, which must be bounded. Inside a `Form`, use
/// `LuiTextFormField`, which validates.
///
/// While focused it has a 2dp accent border, whether a tap or the keyboard
/// focused it: unlike a button's ring, it marks where typed text goes.
class LuiTextField extends StatefulWidget {
  /// Creates a text field named by [semanticLabel], [label] or [hint], of
  /// which at least one is required.
  const LuiTextField({
    this.label,
    this.semanticLabel,
    this.hint,
    this.errorText,
    this.variant = LuiTextFieldVariant.standard,
    this.controller,
    this.focusNode,
    this.statesController,
    this.enabled = true,
    this.autofocus = false,
    this.keyboardType,
    this.autofillHints,
    this.minLines,
    this.maxLines = 1,
    this.onChanged,
    this.onSubmitted,
    super.key,
  }) : assert(
         label != null || semanticLabel != null || hint != null,
         'A screen reader needs a label, a semanticLabel or a hint to name '
         'the field by.',
       );

  /// The text above the field.
  final String? label;

  /// What a screen reader reads instead of [label], such as "Name, required"
  /// for "Name *".
  final String? semanticLabel;

  /// The text in the field while it is empty. It names a field that has no
  /// label, such as a search field, even once there is text in it.
  final String? hint;

  /// What is wrong with the text, shown below the field. A screen reader
  /// announces it when it appears or changes.
  final String? errorText;

  /// What the field is for.
  final LuiTextFieldVariant variant;

  /// Holds the text, for a caller that needs to read or set it. The caller
  /// disposes it.
  final TextEditingController? controller;

  /// Holds the keyboard focus, for a caller that needs to move it here. The
  /// caller disposes it.
  final FocusNode? focusNode;

  /// Holds the states, for a caller that needs to read or set them, such as
  /// the gallery.
  final WidgetStatesController? statesController;

  /// Whether the text can be edited.
  final bool enabled;

  /// Whether the field takes the focus when it first appears.
  final bool autofocus;

  /// The on-screen keyboard to show. Defaults to one that suits [variant],
  /// [autofillHints] and [maxLines].
  final TextInputType? keyboardType;

  /// What the platform can fill the field with. See [AutofillHints].
  final Iterable<String>? autofillHints;

  /// The fewest lines the field is tall. Defaults to [maxLines].
  final int? minLines;

  /// The most lines the field grows to before it scrolls. Above 1, Enter
  /// starts a new line.
  final int? maxLines;

  /// Called with the text whenever the user edits it.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user submits it from the keyboard.
  final ValueChanged<String>? onSubmitted;

  @override
  State<LuiTextField> createState() => _LuiTextFieldState();
}

class _LuiTextFieldState extends State<LuiTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  static final _selectionHandles = SelectionHandles();
  static const double _iconSize = 18;

  late final _gestures = TextSelectionGestureDetectorBuilder(delegate: this);

  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  WidgetStatesController? _ownStates;
  bool _showSelectionHandles = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  WidgetStatesController get _states =>
      widget.statesController ?? (_ownStates ??= WidgetStatesController());

  @override
  final editableTextKey = GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  bool get selectionEnabled => widget.enabled;

  @override
  void initState() {
    super.initState();
    _syncStates();
  }

  @override
  void didUpdateWidget(LuiTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncStates();
  }

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    _ownStates?.dispose();
    super.dispose();
  }

  void _syncStates() {
    _focusNode.canRequestFocus = widget.enabled;
    _states
      ..update(WidgetState.disabled, !widget.enabled)
      ..update(WidgetState.error, widget.errorText != null);
  }

  void _handleSelectionChanged(
    TextSelection selection,
    SelectionChangedCause? cause,
  ) {
    final showHandles =
        _gestures.shouldShowSelectionToolbar &&
        _gestures.shouldShowSelectionHandles &&
        cause != SelectionChangedCause.keyboard &&
        (cause == SelectionChangedCause.longPress ||
            _controller.text.isNotEmpty);
    if (showHandles != _showSelectionHandles) {
      setState(() => _showSelectionHandles = showHandles);
    }
    if (cause == SelectionChangedCause.longPress) {
      editableTextKey.currentState?.bringIntoView(selection.extent);
    }
  }

  void _handleSelectionHandleTapped() {
    if (_controller.selection.isCollapsed) {
      editableTextKey.currentState!.toggleToolbar();
    }
  }

  // A screen reader's tap has no position, so a field that was never focused
  // gets its caret at the end.
  void _handleSemanticsTap() {
    if (!_controller.selection.isValid) {
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
    }
    editableTextKey.currentState!.requestKeyboard();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.luiTheme;
    final caption = theme.typography.caption;
    final name = widget.semanticLabel ?? widget.label;
    final errorText = widget.errorText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LuiSpacing.spacing50,
      children: [
        Semantics(
          container: true,
          enabled: widget.enabled,
          label: name ?? widget.hint,
          // Repeats the error, for a user who comes back to the field after
          // it was announced.
          hint: errorText ?? (name == null ? null : widget.hint),
          validationResult: errorText == null
              ? SemanticsValidationResult.valid
              : SemanticsValidationResult.invalid,
          onTap: widget.enabled ? _handleSemanticsTap : null,
          onFocus: widget.enabled ? _handleSemanticsTap : null,
          child: ListenableBuilder(
            listenable: _states,
            builder: (context, _) => Opacity(
              opacity: _states.value.contains(WidgetState.disabled)
                  ? StateStyle.disabledOpacity
                  : 1,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LuiSpacing.spacing50,
                children: [
                  if (widget.label case final label?)
                    ExcludeSemantics(
                      child: Text(
                        label,
                        style: caption.copyWith(
                          color: theme.colors.textSecondary,
                        ),
                      ),
                    ),
                  _buildField(theme),
                ],
              ),
            ),
          ),
        ),
        if (errorText != null)
          Semantics(
            container: true,
            liveRegion: true,
            child: Text(
              errorText,
              style: caption.copyWith(color: theme.colors.dangerText),
            ),
          ),
      ],
    );
  }

  Widget _buildField(LuiThemeData theme) {
    final colors = theme.colors;
    final variant = widget.variant;
    final boxed = variant != LuiTextFieldVariant.title;

    return MouseRegion(
      cursor: widget.enabled ? SystemMouseCursors.text : MouseCursor.defer,
      onEnter: (_) => _states.update(WidgetState.hovered, true),
      onExit: (_) => _states.update(WidgetState.hovered, false),
      // A tap on the box's padding is a tap on the field, not outside it.
      child: TextFieldTapRegion(
        child: IgnorePointer(
          ignoring: !widget.enabled,
          child: _gestures.buildGestureDetector(
            behavior: HitTestBehavior.translucent,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: boxed ? colors.surface : null,
                borderRadius: boxed
                    ? BorderRadius.circular(LuiRadii.radius100)
                    : null,
                border: _border(colors, boxed: boxed),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: LuiTapTarget.minDimension,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: boxed ? LuiSpacing.spacing150 : 0,
                    vertical: LuiSpacing.spacing100,
                  ),
                  child: Row(
                    spacing: LuiSpacing.spacing100,
                    children: [
                      if (variant == LuiTextFieldVariant.search)
                        Icon(
                          LuiIcons.magnifyingGlass,
                          size: _iconSize,
                          color: colors.textMuted,
                          applyTextScaling: true,
                        ),
                      Expanded(child: _buildEditable(theme)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditable(LuiThemeData theme) {
    final colors = theme.colors;
    final variant = widget.variant;
    final style = variant == LuiTextFieldVariant.title
        ? theme.typography.headline
        : theme.typography.bodyLarge;
    final textAlign = variant == LuiTextFieldVariant.number
        ? TextAlign.center
        : TextAlign.start;
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
    final highlight = colors.accent.withValues(alpha: 0.3);

    return Stack(
      children: [
        if (widget.hint case final hint?)
          Positioned.fill(
            child: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, value, child) =>
                  value.text.isEmpty ? child! : const SizedBox.shrink(),
              child: ExcludeSemantics(
                child: Text(
                  hint,
                  maxLines: widget.maxLines,
                  overflow: TextOverflow.ellipsis,
                  textAlign: textAlign,
                  style: style.copyWith(color: colors.textMuted),
                ),
              ),
            ),
          ),
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onFocusChange: (focused) =>
              _states.update(WidgetState.focused, focused),
          child: RepaintBoundary(
            child: EditableText(
              key: editableTextKey,
              controller: _controller,
              focusNode: _focusNode,
              readOnly: !widget.enabled,
              autofocus: widget.autofocus,
              style: style.copyWith(color: colors.text),
              textAlign: textAlign,
              minLines: widget.minLines,
              maxLines: widget.maxLines,
              keyboardType:
                  widget.keyboardType ??
                  (variant == LuiTextFieldVariant.number
                      ? const TextInputType.numberWithOptions(decimal: true)
                      : null),
              keyboardAppearance: theme.keyboardAppearance,
              autofillHints: widget.autofillHints,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              cursorColor: colors.accentMark,
              cursorRadius: const Radius.circular(1),
              cursorOpacityAnimates: isIOS,
              // Where the caret was, while iOS floats it over the text.
              backgroundCursorColor: colors.textSubtle,
              selectionColor: _states.value.contains(WidgetState.focused)
                  ? highlight
                  : null,
              // The word iOS is about to autocorrect.
              autocorrectionTextRectColor: isIOS ? highlight : null,
              selectionControls: _selectionHandles,
              showSelectionHandles: _showSelectionHandles,
              onSelectionChanged: _handleSelectionChanged,
              onSelectionHandleTapped: _handleSelectionHandleTapped,
              contextMenuBuilder: SelectionMenu.forEditable,
              magnifierConfiguration: SelectionMagnifier.configuration,
              rendererIgnoresPointer: true,
              mouseCursor: MouseCursor.defer,
            ),
          ),
        ),
      ],
    );
  }

  Border _border(LuiColors colors, {required bool boxed}) {
    final states = _states.value;
    final focused = states.contains(WidgetState.focused);
    final color = states.contains(WidgetState.error)
        ? colors.danger
        : focused
        ? colors.accentBorder
        : states.contains(WidgetState.hovered) &&
              !states.contains(WidgetState.disabled)
        ? colors.inputBorderStrong
        : boxed
        ? colors.inputBorder
        : null;
    if (color == null) return const Border();

    final side = BorderSide(color: color, width: focused ? 2 : 1);
    return boxed ? Border.fromBorderSide(side) : Border(bottom: side);
  }
}
