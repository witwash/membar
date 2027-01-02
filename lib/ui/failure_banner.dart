import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';

/// An inline message reporting that a save or a delete did not go through.
///
/// It is rendered in place rather than as a toast so the user stays on the
/// screen that failed, with the form they were working on untouched. Being a
/// live region, it is announced when it appears rather than only painted.
class FailureBanner extends StatelessWidget {
  /// Creates a [FailureBanner] reporting [message].
  const FailureBanner(this.message, {super.key});

  /// What went wrong, in the user's language.
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: LuiSpacing.spacing150),
      child: LuiBanner.danger(title: message),
    );
  }
}
