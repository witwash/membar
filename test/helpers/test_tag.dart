/// The tags a test can carry, declared in `dart_test.yaml`.
abstract final class TestTag {
  /// A golden test, which compares a rendering against a stored image.
  static const golden = 'golden';
}
