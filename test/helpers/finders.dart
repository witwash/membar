import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:membar/ui/ui.dart';

/// Finds [text] rendered inside a toast.
Finder inToast(String text) =>
    find.descendant(of: find.byType(FToast), matching: find.text(text));

/// Finds the [SectionTitle] for [title], which it renders in upper case.
Finder sectionTitle(String title) => find.byWidgetPredicate(
  (widget) => widget is SectionTitle && widget.title == title,
  description: 'section title "$title"',
);
