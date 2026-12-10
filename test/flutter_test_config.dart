import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

/// Turns leak tracking on for the suite, then ignores it by default.
///
/// A test opts in with `experimentalLeakTesting:
/// LeakTesting.settings.withTrackedAll()`. Tracking every test instead would
/// report objects this app does not own, and the one thing worth proving here
/// is that the editor disposes a removed row's controllers.
///
/// Golden tests compare only Alchemist's CI goldens, which render text as
/// blocks and so match on every machine. Platform goldens would differ by
/// host font rendering.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  LeakTesting.enable();
  LeakTesting.settings = LeakTesting.settings.withIgnoredAll();
  await AlchemistConfig.runWithConfig(
    config: const AlchemistConfig(
      platformGoldensConfig: PlatformGoldensConfig(enabled: false),
    ),
    run: testMain,
  );
}
