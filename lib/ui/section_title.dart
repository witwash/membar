import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// The heading above one section of a screen.
///
/// The recipe editor and details screen mirror each other section for
/// section, and the quiz and stats screens follow them, which they cannot do
/// if each styles its own headings.
class SectionTitle extends StatelessWidget {
  /// Creates a [SectionTitle] reading [title].
  const SectionTitle(this.title, {super.key});

  /// What the section is called.
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Text(
      title,
      style: theme.typography.body.lg.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
