import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/components/text_field/text_field.dart';

/// A [LuiTextField] that a [Form] validates.
///
/// The validator's message shows below the field. [LuiTextField] documents
/// the options both share.
class LuiTextFormField extends FormField<String> {
  /// Creates a validated text field, starting from [controller]'s text or
  /// from [initialValue], but not both.
  LuiTextFormField({
    String? label,
    String? semanticLabel,
    String? hint,
    LuiTextFieldVariant variant = LuiTextFieldVariant.standard,
    this.controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    TextInputType? keyboardType,
    Iterable<String>? autofillHints,
    int? minLines,
    int? maxLines = 1,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    super.validator,
    super.autovalidateMode,
    super.enabled,
    super.key,
  }) : assert(
         controller == null || initialValue == null,
         'The controller already holds the initial text.',
       ),
       super(
         initialValue: controller?.text ?? initialValue ?? '',
         builder: (field) => LuiTextField(
           label: label,
           semanticLabel: semanticLabel,
           hint: hint,
           errorText: field.errorText,
           variant: variant,
           controller: (field as _LuiTextFormFieldState)._controller,
           focusNode: focusNode,
           enabled: enabled,
           autofocus: autofocus,
           keyboardType: keyboardType,
           autofillHints: autofillHints,
           minLines: minLines,
           maxLines: maxLines,
           onChanged: onChanged,
           onSubmitted: onSubmitted,
         ),
       );

  /// Holds the text, for a caller that needs to read or set it. Setting it
  /// counts as an edit, so it validates as typing does. The caller disposes
  /// it.
  final TextEditingController? controller;

  @override
  FormFieldState<String> createState() => _LuiTextFormFieldState();
}

class _LuiTextFormFieldState extends FormFieldState<String> {
  TextEditingController? _ownController;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownController ??= TextEditingController(text: widget.initialValue));

  @override
  LuiTextFormField get widget => super.widget as LuiTextFormField;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleTextChanged);
  }

  @override
  void didUpdateWidget(LuiTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller == oldWidget.controller) return;

    (oldWidget.controller ?? _ownController)?.removeListener(
      _handleTextChanged,
    );
    _controller.addListener(_handleTextChanged);
    setValue(_controller.text);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    _ownController?.dispose();
    super.dispose();
  }

  // Also runs for a selection change, which is not an edit.
  void _handleTextChanged() {
    if (_controller.text != value) didChange(_controller.text);
  }

  @override
  void didChange(String? value) {
    super.didChange(value);
    if (_controller.text != value) _controller.text = value ?? '';
  }

  @override
  void reset() {
    _controller.text = widget.initialValue ?? '';
    super.reset();
  }

  // LuiTextField marks its own node invalid. A second annotation here would
  // join the field and its error into one node, and hide the live region.
  @override
  Widget wrapWithSemantics(Widget child) => child;
}
