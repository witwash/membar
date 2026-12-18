import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';

/// A token's name over its value, as every foundations page labels a sample.
class TokenLabel extends StatelessWidget {
  /// Creates a label for the token [name], with its [value] below when given.
  const TokenLabel({required this.name, this.value, super.key});

  /// The token's name in code, such as `spacing175`.
  final String name;

  /// The token's value, such as `14`.
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = context.luiTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: theme.typography.bodyStrong.copyWith(color: theme.colors.text),
        ),
        if (value case final value?)
          Text(
            value,
            style: theme.typography.caption.copyWith(
              color: theme.colors.textMuted,
            ),
          ),
      ],
    );
  }
}
