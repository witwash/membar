/// The tags a test can carry, declared in `dart_test.yaml`.
abstract final class TestTag {
  /// A golden test, which compares a rendering against a stored image.
  static const golden = 'golden';

  /// An accessibility baseline: what a control family must expose to screen
  /// readers, the keyboard and large text, whatever widgets draw it.
  static const a11y = 'a11y';
}
