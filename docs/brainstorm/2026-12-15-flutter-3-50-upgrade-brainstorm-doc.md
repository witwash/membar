---
date: 2026-12-15
topic: flutter-3-50-upgrade
---

# Flutter 3.50 Upgrade and Modern Dart Syntax

## What We're Building

Move the app and all 10 packages from Flutter 3.47.5 / Dart 3.13.4 to Flutter
3.50.3 / Dart 3.14.3, the toolchain now installed locally. Then rewrite the
code to use the newer Dart syntax it does not use yet. Users see no change. The
goal is a codebase on the current toolchain and lint set, written in one
consistent modern style.

Dart 3.14 adds no new language features (dart.dev language evolution page). The
syntax we want to adopt is already available on Dart 3.13: primary
constructors, dot shorthand (`.center` instead of `MainAxisAlignment.center`)
and null-aware collection elements (`?x`). The code uses none of them today.
The bump still matters for two reasons: Flutter 3.50 forces build changes, and
very_good_analysis 11.1.0 requires Dart 3.14. Its new lints push the code
toward primary constructors and keep the style from drifting back.

The work ships as two PRs:

1. **Toolchain.** Raise the `environment` constraints in all 11 pubspecs, the
   CI `flutter_version` in `.github/workflows/main.yaml`, and the Android
   Gradle versions. Upgrade very_good_analysis from 10.3.0 to 11.1.0,
   regenerate l10n and run `dart fix --apply`. The analyzer, formatter and
   tests must pass on 3.50.3.
2. **Syntax.** Convert to primary constructors everywhere the new lints flag
   it, JSON models and `Recipe` included. Sweep the code for dot shorthand and
   null-aware elements.

## Why This Approach

We considered three options:

- **A. Lint-driven, two PRs.** Chosen.
- **B. One sweep PR.** Rejected. It would mix the build-breaking Android and
  l10n changes with a large cosmetic diff, which makes any regression hard to
  trace.
- **C. Toolchain and lint-forced changes only.** Rejected. It under-delivers on
  adopting the new syntax and leaves the code in a mixed style.

Splitting the work keeps PR 1 mechanical and easy to review. Its risk is the
build (Android, l10n, analyzer), not behavior. PR 2 is pure refactoring that
the new lints back.

What the codebase survey showed:

- **Already modern.** Sealed classes, switch expressions, `if-case` patterns,
  `final class` modifiers and `_` wildcards are used consistently.
- **Material/Cupertino split.** The migration to `material_ui` is already done.
  No file imports `flutter/material.dart`, so
  `dart fix --code=migrate_design_widgets` has nothing to do.
- **Analyzer.** `flutter analyze` is clean on 3.47.
- **No exposure to 3.50 removals.** `ignoringSemantics`, `Future.sync` and
  `Future.value` are not used.

## Key Decisions

- **Version target: Flutter 3.50.3 / Dart 3.14.3.** Flutter skipped 3.48 and
  3.49 as stable releases. 3.50.0 and 3.50.1 have a gen-l10n bug that silently
  falls back to English and Gradle plugin regressions, so CI pins `3.50.x` and
  the constraint lower bound is at least 3.50.2.
- **Android toolchain is part of PR 1.** Flutter 3.50 requires AGP ≥ 9.1.1,
  Gradle ≥ 9.3.1 and KGP ≥ 2.4.10, and rejects AGP 10+. The project has AGP
  8.12.0 and KGP 2.2.10 in `android/settings.gradle.kts`, and Gradle 9.0.0 in
  `gradle-wrapper.properties`, so the Android build fails until these are
  raised.
- **Regenerate l10n on 3.50.3.** `lib/l10n/gen/app_localizations.dart:88-89`
  lists `GlobalMaterialLocalizations.delegate` and
  `GlobalCupertinoLocalizations.delegate`, which 3.50 deprecates. The fixed
  gen-l10n in 3.50.2+ should emit the new form.
- **very_good_analysis 10.3.0 → 11.1.0 in every package.** This crosses two
  majors. It adds `use_declaring_parameters`,
  `unnecessary_type_name_in_constructor`,
  `unnecessary_primary_constructor_body`, `initialize_in_field_declaration`,
  `future_sync_value`, `unnecessary_this_alias` and
  `migrate_design_widgets`, and it turns on automatic trailing commas.
  PR 1 fixes whatever `dart fix` can. Violations that need hand conversion to
  primary constructors are deferred to PR 2: PR 1 adds a temporary entry to
  `analysis_options.yaml` that PR 2 removes.
- **Primary constructors go everywhere the lints flag, including JSON
  models.** Before converting, confirm that json_serializable 6.14 generates
  correct code for a primary-constructor model. Any class where codegen or
  `Recipe`'s field normalization does not fit keeps its classic constructor,
  with a lint `ignore` that states the reason.
- **Dot shorthand and null-aware elements in PR 2.** The survey found about 76
  enum-argument sites (`MainAxisAlignment.x` and similar) and about 30
  `== Enum.x` comparisons. Null-aware elements apply where collections are
  built with `if (x != null) x`.
- **No behavior change.** Both PRs are refactors. The existing tests, including
  alchemist goldens, must pass without updating expectations. The exception is
  any golden diff that the Flutter engine change causes, as opposed to our
  code. That gets called out in the PR.
- **`dart migrate` is optional.** It steps the SDK lower bound up one minor at a
  time and runs `dart fix` along the way. Use it if it handles the workspace
  cleanly. Otherwise edit the constraints by hand.

## Open Questions

- Does json_serializable 6.14 (or a newer 6.x) support primary-constructor
  models, and does it need a version bump to do so?
- Can `Recipe`'s initializer-list normalization be expressed with a primary
  constructor, or does `Recipe` keep its classic constructor?
- Is there a lint (in very_good_analysis 11.1 or the SDK) that enforces dot
  shorthand? If not, enforcement relies on review.
- Do alchemist goldens change on 3.50? Impeller SDF rendering now covers
  borders, rounded corners and gradients.
- Should other blocked dependencies move in PR 1 (`pub get` reports 56 packages
  with newer versions, e.g. `talker`), or only what 3.50 requires? `forui`
  stays pinned at 0.27.4: the pubspec says a forui bump is its own PR.
- Does `bloc_lint` / `bloc_tools` need a bump to run under Dart 3.14?
- Does any iOS project setting need updating for 3.50? The breaking-changes
  list for iOS was empty, but the Xcode project was just touched in
  `6e1bb5e`.
