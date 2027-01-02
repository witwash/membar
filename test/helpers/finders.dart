import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:membar/ui/ui.dart';

import 'l10n.dart';

/// Finds [text] rendered inside a toast.
Finder inToast(String text) =>
    find.descendant(of: find.byType(FToast), matching: find.text(text));

/// Finds the buttons a screen reader announces as [label], or every button
/// when [label] is null.
///
/// It reads the semantics tree, so it does not depend on which widget draws
/// the button.
Finder findButton([String? label]) => find.byElementPredicate((element) {
  if (element is! RenderObjectElement) return false;
  final node = element.renderObject.debugSemantics;
  return node != null &&
      node.flagsCollection.isButton &&
      (label == null || node.label == label);
}, description: label == null ? 'button' : 'button labelled "$label"');

/// Finds the editable text of the field a screen reader announces as [label],
/// or of every text field when [label] is null.
///
/// It reads the semantics tree, so it does not depend on which widget draws
/// the field.
Finder findTextField([String? label]) => find.descendant(
  of: find.byElementPredicate((element) {
    if (element is! RenderObjectElement) return false;
    final node = element.renderObject.debugSemantics;
    return node != null &&
        node.flagsCollection.isTextField &&
        (label == null || node.label == label);
  }, description: label == null ? 'text field' : 'text field "$label"'),
  matching: find.byType(EditableText),
  matchRoot: true,
);

extension TextFieldSemantics on WidgetTester {
  /// The text in the field announced as [label].
  String textIn(String label) =>
      widget<EditableText>(findTextField(label)).controller.text;
}

extension ButtonSemantics on WidgetTester {
  /// Whether the button announced as [label] is announced as enabled.
  bool isButtonEnabled(String label) {
    final enabled = getSemantics(findButton(label)).flagsCollection.isEnabled;
    expect(
      enabled,
      isNot(Tristate.none),
      reason: '"$label" announces neither enabled nor disabled',
    );
    return enabled == Tristate.isTrue;
  }
}

/// Finds the [SectionTitle] for [title], which it renders in upper case.
Finder sectionTitle(String title) => find.byWidgetPredicate(
  (widget) => widget is SectionTitle && widget.title == title,
  description: 'section title "$title"',
);

extension LoadingSemantics on WidgetTester {
  /// Finds what a screen reader announces while something loads, whatever
  /// widget draws the progress.
  Finder findLoading() => find.bySemanticsLabel(l10n.loadingLabel);
}
