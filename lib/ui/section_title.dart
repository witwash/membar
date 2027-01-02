import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';

/// The overline label above one section of a screen.
///
/// The recipe editor and details screen mirror each other section for
/// section, and the quiz and stats screens follow them, which they cannot do
/// if each styles its own headings.
class SectionTitle extends StatelessWidget {
  /// Creates a [SectionTitle] reading [title].
  const SectionTitle(this.title, {super.key});

  /// What the section is called, in its usual case.
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = context.luiTheme;

    return Semantics(
      header: true,
      child: Text(
        title.toUpperCase(),
        // A screen reader may spell an all-caps word out letter by letter.
        semanticsLabel: title,
        style: theme.typography.overline.copyWith(
          color: theme.colors.textMuted,
        ),
      ),
    );
  }
}
