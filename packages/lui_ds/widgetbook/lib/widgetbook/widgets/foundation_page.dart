import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';

/// A scrolling page of labelled token samples.
class FoundationPage extends StatelessWidget {
  /// Creates a page that lists [children] under [title].
  const FoundationPage({
    required this.title,
    required this.children,
    super.key,
  });

  /// The page's overline.
  final String title;

  /// The samples, one per token.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = context.luiTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(LuiSpacing.spacing300),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LuiSpacing.spacing300,
        children: [
          Text(
            title.toUpperCase(),
            style: theme.typography.overline.copyWith(
              color: theme.colors.textMuted,
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}
