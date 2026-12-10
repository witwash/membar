# recipe_image_store

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]

Keeps recipe cover photo files in a directory handed to it.

It copies a picked file in under a fresh name and deletes files by name. The
directory is constructor-injected, so the package stays pure Dart: the app
resolves it with `path_provider`, and tests use a temporary directory.

## Development

Run the tests with coverage:

```sh
very_good test --coverage --min-coverage 100
```

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
