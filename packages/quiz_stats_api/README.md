# quiz_stats_api

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]

The interface and models for a quiz stats API.

This package defines *what* a quiz stats data source must do, not *how*. It
holds the models (`CardOutcome`, `RecentAnswer`, `RecipeStats`) and the
abstract `QuizStatsApi` a data source implements. Each recipe has one bounded
`RecipeStats` record: its last `RecipeStats.kRecentWindow` answers plus its
lifetime attempts and misses. It depends on no storage mechanism.

## Development

The models use `json_serializable`, so regenerate the `*.g.dart` part files
after changing one:

```sh
dart run build_runner build --delete-conflicting-outputs
```

The generated files are committed: the app's `flutter analyze` walks into
`packages/`, so a fresh checkout without them fails on missing parts.

Run the tests with coverage:

```sh
very_good test --coverage --min-coverage 100
```

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
