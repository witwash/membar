import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:membar/l10n/l10n.dart';

extension TesterL10n on WidgetTester {
  /// The strings the pumped app renders, for finders that should not repeat
  /// its copy.
  AppLocalizations get l10n =>
      AppLocalizations.of(element(find.byType(Navigator).first));
}
