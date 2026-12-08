# local_storage_quiz_stats_api

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]

A `shared_preferences` implementation of `QuizStatsApi`.

Every recipe's `RecipeStats` is stored as one JSON list under a single key,
rewritten in full on every `record`, and published through a
`BehaviorSubject` keyed by recipe id. Writes are serialized, so two grades
recorded back to back cannot drop each other.

The store has no schema version. A missing blob starts empty. A blob that
cannot be read starts empty, and a record inside it that cannot be read is
skipped; either is reported through the injected `onRecoveryError`. The
unreadable blob is copied to a backup key before the next `record` rewrites
it.

Everything above the data layer depends on `quiz_stats_api`, never on this
package. Only the app's flavor entrypoints construct it.

## Development

Run the tests with coverage:

```sh
very_good test --coverage --min-coverage 100
```

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
